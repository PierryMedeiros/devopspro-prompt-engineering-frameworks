# Runbook — High memory usage on Chronos API pods

> **Alerta:** `[CRITICAL] High memory usage on Chronos API pods (>85% for 10min)`
> **SLA do runbook:** primeira ação em 5 min, mitigação em 20 min, encerramento em 30 min.

## 1. Resumo do alerta

A memória residente média dos pods do `chronos-api` (namespace `production`)
ficou acima de 85% por mais de 10 minutos. Isso é **precursor de OOMKill**
em um cluster com 6 réplicas e HPA com teto de 12 — passar disso vira
indisponibilidade visível no gateway.

Causas raiz mais comuns, em ordem de probabilidade:

- **Memory leak** introduzido por deploy recente (últimas 24h).
- **Query custosa no Ledger** forçando buffering em memória do app.
- **Pico de tráfego** acima do que o HPA conseguiu absorver.
- **Dependência lenta** (Reactor) acumulando mensagens em retry e
  estourando estruturas em memória.

---

## 2. Verificações iniciais (timebox: 5 minutos)

```bash
# consumo atual de CPU/memória por pod
kubectl top pods -n production -l app.kubernetes.io/name=chronos-api

# estado dos pods (Restarts, Age, Ready)
kubectl get pods -n production -l app.kubernetes.io/name=chronos-api -o wide

# detalhes do pod com maior uso (substitua <POD_NAME>)
kubectl describe pod -n production <POD_NAME>
```

Abra o Grafana: **`Chronos / API / Memory & Traffic`**, janela últimas 2h.

**Critério de bifurcação:**

| Sintoma observado                                      | Próximo passo |
|---|---|
| **Um pod** acima de 85%, demais < 70%                  | passo **4a** (restart desse pod) |
| **Todos os pods** acima de 85% e há deploy nas últimas 4h | passo **3** + provavelmente **4c** (rollback) |
| **Todos os pods** acima de 85% sem deploy recente      | passo **3** (diagnóstico aprofundado) |

> ⚠️ Se houver `OOMKilled` em `kubectl describe`, **pule direto para o passo 4** — não há tempo de investigar com pod morrendo.

---

## 3. Diagnóstico aprofundado (timebox: 10 minutos)

### 3.1 Houve deploy recente?

```bash
argocd app get chronos-api
argocd app history chronos-api
```

Se a última revisão é de menos de 4 horas atrás, **anote o número da
revisão anterior** — você pode precisar dela no passo 4c.

### 3.2 Logs do pod problemático

```bash
kubectl logs -n production <POD_NAME> --tail=200 \
  | grep -iE 'oom|leak|slow|timeout|connection pool'
```

| Padrão visto                                      | Hipótese principal |
|---|---|
| `connection pool exhausted` ou `pool size`        | dependência (Ledger ou Reactor) saturada |
| `query timeout` / `slow query`                    | query custosa no Ledger |
| `OutOfMemoryError` / `MemoryError`                | memory leak — pular para 4c |
| Nenhum padrão claro, só latência alta             | pico de tráfego — passo 4b |

### 3.3 Saúde das dependências

```bash
# Ledger — conexões ativas via CloudWatch (RDS)
aws cloudwatch get-metric-statistics --namespace AWS/RDS \
  --metric-name DatabaseConnections --statistics Maximum \
  --start-time $(date -u -d '15 minutes ago' +%FT%TZ) \
  --end-time   $(date -u +%FT%TZ) --period 60 \
  --dimensions Name=DBInstanceIdentifier,Value=ledger-prod

# Reactor — consumer lag da fila chronos-transactions
aws sqs get-queue-attributes \
  --queue-url https://sqs.us-east-1.amazonaws.com/<ACCOUNT>/chronos-transactions \
  --attribute-names ApproximateNumberOfMessages \
                    ApproximateNumberOfMessagesNotVisible
```

**Critério:** se `DatabaseConnections > 230` (limite do RDS = 250) ou
`ApproximateNumberOfMessages > 20.000`, a causa raiz **não é o Chronos** —
escale para `@chronos-core` mencionando a dependência saturada.

---

## 4. Mitigações ordenadas

Executar nesta ordem. Se 4a estabilizar, pare. Se não, vá para 4b. E assim por diante.

### 4a. Restart controlado de pod específico

```bash
kubectl delete pod -n production <POD_NAME>
```

Aguarde 60 segundos, recheque com `kubectl top pods`.
**Esperado:** memória do novo pod inicia em ~40–55%, demais pods voltam
a < 70%.

### 4b. Forçar HPA a antecipar scale-up

```bash
# baixa temporariamente o alvo de CPU para 50% (default 70%)
kubectl patch hpa chronos-api -n production --type=json \
  -p='[{"op":"replace","path":"/spec/metrics/0/resource/target/averageUtilization","value":50}]'

# verificar reação
kubectl get hpa chronos-api -n production -w
```

**Esperado:** HPA escala para 8–10 réplicas em ~2 minutos. Reverter
o alvo para 70% após o incidente encerrar.

### 4c. Rollback via Argo CD

> ⚠️ **NÃO faça rollback se já houver hotfix em curso** ou se o time de
> dev sinalizou no canal que está investigando. Confirmar no
> `#oncall-chronos` antes.

```bash
# revisão anterior anotada no passo 3.1
argocd app rollback chronos-api <REVISION_ANTERIOR>
argocd app sync chronos-api
argocd app wait chronos-api --health --timeout 300
```

**Esperado:** todas as réplicas reciclam para a versão anterior, memória
volta ao baseline (40–60%) em 3–5 minutos.

---

## 5. Quando escalar para `@chronos-core`

Escale **imediatamente** se qualquer item abaixo for verdadeiro:

- Mitigações 4a + 4b + 4c não estabilizaram em **15 minutos**.
- Memória continua subindo após **rollback**.
- Mais de 3 pods em **CrashLoopBackOff**.
- Erros 5xx acima de **1%** por **mais de 5 minutos** (Grafana
  `Chronos / API / Errors`).
- **Limite do RDS atingido** (`DatabaseConnections > 240/250`) —
  problema é no Ledger, não no Chronos.

SLA do time sênior:

- **Comercial (08:00–20:00 UTC-3):** resposta em 15 min via `@chronos-core`.
- **Fora do horário:** resposta em 30 min — abrir incidente PagerDuty
  e marcar o on-call do `@chronos-core` no Slack.

---

## 6. Critério de encerramento

Encerre o incidente apenas quando **TODOS** abaixo forem verdadeiros, por
**15 minutos contínuos**:

- Memória média dos pods **< 70%**.
- 5xx no baseline (Grafana: linha vermelha do `error_rate` < 0,5%).
- HPA estável em uma quantidade fixa de réplicas (sem scaling em curso).
- Sem alerta novo do Beacon disparado.

Antes de fechar, posta no `#oncall-chronos`:

```text
[RESOLVED] chronos-api memory alert
- Início: <HH:MM UTC>  Fim: <HH:MM UTC>
- Causa raiz suspeita: <leak / query / pico / dependência>
- Mitigação aplicada: <restart pod | HPA patch | rollback v<X>>
- Próximo passo: <issue aberta em hvt/chronos-api#<N> | nada>
- Gravação: <link>
```

E, se houve suspeita de regressão (passo 4c), abrir issue em
`hvt/chronos-api` com título `[postmortem] high memory after deploy v<X>`
e atribuir ao `@chronos-core`.
