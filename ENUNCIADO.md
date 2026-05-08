# Desafio: Um Dia na Hill Valley Tech

## Descrição

Aplicar os 5 frameworks de prompt engineering do Capítulo 01 (R-T-F, T-A-G, B-A-B, C-A-R-E, R-I-S-E) em 8 cenários de Cloud, DevOps e SRE da empresa fictícia Hill Valley Tech. Em cada cenário você desenha o prompt, executa em um modelo de IA, registra o output e justifica como os componentes do framework aparecem no prompt.

## Contexto

Hill Valley Tech é uma empresa fictícia. Você é engenheiro do time de plataforma e recebe demandas que envolvem cinco sistemas em produção:

- **Chronos** — API gateway / plataforma core.
- **Ledger** — Data warehouse PostgreSQL.
- **Reactor** — Processamento assíncrono via filas.
- **Beacon** — Observabilidade (métricas, logs, alertas).
- **Lift** — Produto em beta, fora do core.

Cada questão é uma demanda que chega à sua mesa.

## Objetivo

Você deve entregar um repositório público no GitHub com 8 questões resolvidas. Cada questão produz **prompt + output + justificativa** seguindo o framework indicado no enunciado da própria questão.

A Questão 08 é diferente: você **escolhe** o framework entre os 5 do capítulo e compara explicitamente com **2 alternativas**, apontando ganhos e perdas.

## Tecnologias e Recursos Obrigatórios

- **Modelos de IA**: pelo menos **2 providers distintos** ao longo das 8 questões, entre OpenAI, Anthropic, Google e Meta (Ollama).
- **Repositório**: GitHub público.
- **Documentação**: Markdown.

## Estrutura Obrigatória do Repositório

```
.
├── README.md
└── questoes/
    ├── 01-dockerfile-lift/
    │   ├── prompt.md
    │   ├── Dockerfile
    │   └── README.md
    ├── 02-backup-ledger/
    │   ├── prompt.md
    │   ├── ledger-backup.sh
    │   └── README.md
    ├── 03-relatorio-custos/
    │   ├── prompt.md
    │   ├── relatorio.md
    │   └── README.md
    ├── 04-sql-transacoes/
    │   ├── prompt.md
    │   ├── query.sql
    │   └── README.md
    ├── 05-deployment-modernizado/
    │   ├── prompt.md
    │   ├── deployment.yaml
    │   ├── secret.yaml
    │   └── README.md
    ├── 06-modulo-terraform-s3/
    │   ├── prompt.md
    │   ├── modulo/
    │   │   ├── main.tf
    │   │   ├── variables.tf
    │   │   ├── outputs.tf
    │   │   └── examples/basic/main.tf
    │   └── README.md
    ├── 07-runbook-memoria/
    │   ├── prompt.md
    │   ├── runbook.md
    │   └── README.md
    └── 08-postmortem-incidente/
        ├── prompt.md
        ├── postmortem.md
        └── README.md
```

## Formato de Entrega de Cada Questão

Cada pasta `questoes/NN-tema/` deve conter exatamente 3 tipos de arquivo:

1. **`prompt.md`** — texto exato do prompt enviado ao modelo, sem prosa em volta.
2. **Artefato(s) gerado(s)** com extensão nativa (`Dockerfile`, `.sh`, `.sql`, `.yaml`, `.tf`, `.md`). Devem ser o output direto do modelo, prontos para uso.
3. **`README.md`** com 4 seções fixas, nesta ordem:
   - **Cenário** — 1 a 2 frases resumindo a demanda da questão.
   - **Modelo** — qual modelo foi executado (ex.: GPT-5, Claude Sonnet 4.5, Gemini 2.5 Pro, Llama 3 via Ollama, etc...) seguido de **1 linha** justificando por que esse modelo foi escolhido para a tarefa.
   - **Arquivos** — lista dos artefatos entregues na pasta.
   - **Justificativa** — em **2 a 4 linhas**, mostrar como cada componente do framework aparece no prompt (ex.: "Role no `[ROLE]` (...), Task no `[TASK]` (...), Format no `[FORMAT]` (...)"). Apenas descrever o framework não conta — é preciso apontar onde no prompt cada componente aparece.

A Questão 08 tem regra adicional para a Justificativa: além de apontar onde os componentes do framework escolhido aparecem, **comparar explicitamente com 2 outros frameworks**, apontando o que se ganha e o que se perde em cada alternativa.

### Template de `prompt.md`

Cada componente do framework deve aparecer nomeado como tag em maiúsculas, em bloco próprio. Exemplo para R-T-F:

```
[ROLE]
<persona e nível de expertise>

[TASK]
<ação concreta com os parâmetros do contexto da questão>

[FORMAT]
<estrutura da saída esperada>
```

Para os outros frameworks, usar as tags correspondentes ao framework indicado na questão (`[CONTEXT]`, `[ACTION]`, `[BEFORE]`, `[AFTER]`, `[BRIDGE]`, `[INPUT]`, `[STEPS]`, `[EXPECTATION]`, `[GOAL]`, `[RESULT]`, `[EXAMPLE]`).

### Template de `README.md` de questão

```markdown
# Questão NN — <Tema>

**Framework:** <NOME-DO-FRAMEWORK>

## Cenário
<1 a 2 frases resumindo a demanda>

## Modelo
**<Modelo>** (<Provider>) — <1 linha de "por quê">

## Arquivos
- [`prompt.md`](./prompt.md)
- [`<artefato>`](./<artefato>)

## Justificativa
<2 a 4 linhas apontando onde cada componente do framework aparece no prompt>
```

Para a Q08, a seção `## Justificativa` é estendida: incluir subseções `### Comparação com <FRAMEWORK>` para 2 alternativas, com o que se ganha e o que se perde em cada uma.

### Justificativa: O Que Conta e O Que Não Conta

A Justificativa precisa mostrar **onde cada componente do framework aparece no seu prompt** — não basta descrever o framework genericamente.

**NÃO conta:**

- "O framework R-T-F define Role, Task e Format. Apliquei isso no prompt."
- "O prompt usa todos os componentes do framework conforme o capítulo."

**CONTA:**

- "Role no `[ROLE]` (DevOps sênior com foco em K8s e segurança), Task no `[TASK]` com a lista numerada de boas práticas obrigatórias, Format no `[FORMAT]` exigindo dois blocos de código sem prosa em volta."

---

## Questões

### Q01 — Dockerfile para o Lift (R-T-F)

**Cenário**

O Lift vai sair das VMs e entrar no cluster Kubernetes da empresa. O código já está pronto. Falta o Dockerfile, com todas as boas práticas modernas.

**Especificações técnicas**

- Estrutura do projeto:
  ```
  lift/
  ├── app.py
  ├── requirements.txt
  ├── lib/
  │   ├── auth.py
  │   └── storage.py
  └── tests/
      └── test_app.py
  ```
- Conteúdo de `requirements.txt`:
  ```
  Flask==3.0.0
  gunicorn==21.2.0
  requests==2.31.0
  python-dotenv==1.0.0
  psycopg2-binary==2.9.9
  ```
- Porta exposta: 8080.
- Comando de produção: `gunicorn --bind 0.0.0.0:8080 --workers 4 app:app`.
- Variáveis de ambiente em runtime: `DATABASE_URL` e `API_KEY`. Não devem aparecer no Dockerfile.
- Boas práticas obrigatórias no Dockerfile gerado: multi-stage, imagem base com tag versionada (sem `:latest`), usuário não-root, layer caching otimizado, `HEALTHCHECK`, `EXPOSE 8080`, `CMD` em exec form.

**Tarefa**

Aplicar o framework **R-T-F** (Role, Task, Format) e escrever o prompt que produza esse Dockerfile.

**Entregar em `questoes/01-dockerfile-lift/`**

- `prompt.md`
- `Dockerfile`
- `README.md`

---

### Q02 — Script de Backup do Ledger (R-T-F)

**Cenário**

Lorraine (SRE) descobriu que o Ledger (PostgreSQL rodando em uma EC2 antiga) nunca teve rotina automatizada de backup. É uma dependência aberta no radar do plantão, e ela quer fechar com cron diária.

**Especificações técnicas**

- Host PostgreSQL: `ledger-db.internal.hvt.io`, porta 5432.
- Database: `ledger_prod`. Usuário: `backup_user`.
- Senha em `PGPASSWORD`, populada pelo AWS Secrets Manager via IAM role da instância. Não hardcodear.
- Região AWS: `us-east-1`. SO: Ubuntu 22.04 LTS.
- Diretório local: `/var/backups/ledger` (80 GB livres). Tamanho médio do dump compactado: ~12 GB.
- Bucket destino: `s3://hvt-ledger-backups/`.
- Requisitos do script: `pg_dump` + `gzip` + `aws s3 cp`; retenção de 30 dias no S3 (remover objetos mais antigos); log em `/var/log/ledger-backup.log` com timestamp em cada linha; exit code 0 em sucesso e diferente de 0 em qualquer falha; `set -euo pipefail` no topo.

**Tarefa**

Aplicar o framework **R-T-F** e escrever o prompt que produza esse script bash.

**Entregar em `questoes/02-backup-ledger/`**

- `prompt.md`
- `ledger-backup.sh`
- `README.md`

---

### Q03 — Relatório de Redução de Custos Cloud (T-A-G)

**Cenário**

Goldie (CEO) definiu meta do trimestre: 15% de redução do custo cloud até o fim do período, sem degradar SLA. Doc Brown (CTO) pegou o breakdown AWS do último mês e repassou para o time.

**Especificações técnicas**

CSV de entrada (deve ser embutido no prompt):

```csv
servico,categoria,custo_mensal_usd,uso_medio_pct,observacao
EC2 reservada,compute,4200,72,contrato de 1 ano
EC2 on-demand,compute,8200,45,workloads variaveis
EKS,compute,6700,58,3 clusters
RDS PostgreSQL,databases,8200,62,multi-AZ
ElastiCache Redis,databases,2100,40,cluster de producao
S3 Standard,storage,3100,,5 buckets principais
EBS gp3,storage,1600,68,volumes de producao
CloudWatch Logs,observability,2800,,retencao de 90 dias
CloudWatch Metrics,observability,900,,
Data Transfer Out,network,1900,,trafego entre regioes
NAT Gateway,network,1200,,3 gateways ativos
Lambda,compute,900,30,~12M invocacoes/mes
```

O relatório que volta para Goldie deve trazer: oportunidades priorizadas por impacto; quanto cada uma representa em **percentual da conta total**; **esforço de implementação** (Baixo, Médio, Alto); **riscos** ou **pré-requisitos** envolvidos em cada uma.

**Tarefa**

Aplicar o framework **T-A-G** (Task, Action, Goal) e escrever o prompt que produza esse relatório alinhado à meta de 15%.

**Entregar em `questoes/03-relatorio-custos/`**

- `prompt.md`
- `relatorio.md`
- `README.md`

---

### Q04 — Query SQL de Transações do Ledger (T-A-G)

**Cenário**

Jennifer (PM) está fechando uma apresentação para a diretoria sobre crescimento de transações nos últimos 6 meses por categoria. Ela não escreve SQL e mandou a demanda para sua fila.

**Especificações técnicas**

Schema das tabelas (deve ser embutido no prompt):

```sql
CREATE TABLE transactions (
  id              BIGSERIAL PRIMARY KEY,
  customer_id     BIGINT NOT NULL REFERENCES customers(id),
  category        VARCHAR(32) NOT NULL,
  amount_cents    BIGINT NOT NULL,
  status          VARCHAR(16) NOT NULL,
  payment_method  VARCHAR(16),
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  completed_at    TIMESTAMPTZ
);

CREATE INDEX idx_transactions_created_at ON transactions(created_at);
CREATE INDEX idx_transactions_status     ON transactions(status);
CREATE INDEX idx_transactions_category   ON transactions(category);

CREATE TABLE customers (
  id          BIGSERIAL PRIMARY KEY,
  segment     VARCHAR(16) NOT NULL,
  country     CHAR(2) NOT NULL,
  signup_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

- Categorias em produção: `subscription`, `one_time`, `refund`, `credit_adjustment`.
- Filtrar somente `status = 'completed'`.
- Janela: últimos 6 meses corridos a partir de **2026-04-24** (data fixa, não usar `NOW()`).
- Agrupamento por mês no formato `YYYY-MM` e por categoria.
- Métricas por linha: quantidade de transações e volume total em **reais com 2 casas decimais** (campo `amount_cents` está em centavos).
- Ordenação final: mês crescente, depois categoria crescente.

**Tarefa**

Aplicar o framework **T-A-G** e escrever o prompt que produza essa query SQL.

**Entregar em `questoes/04-sql-transacoes/`**

- `prompt.md`
- `query.sql`
- `README.md`

---

### Q05 — Modernizar Deployment Legado (B-A-B)

**Cenário**

Numa revisão de produção, Doc Brown (CTO) puxou o manifest do Chronos e caiu num deployment escrito três anos atrás e nunca atualizado. Modernizar caiu na sua mesa.

**Especificações técnicas**

Manifest legado (deve ser embutido no Before do prompt):

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: chronos-api
  namespace: production
spec:
  replicas: 1
  selector:
    matchLabels:
      app: chronos-api
  template:
    metadata:
      labels:
        app: chronos-api
    spec:
      containers:
      - name: api
        image: chronos-api:latest
        ports:
        - containerPort: 8080
        env:
        - name: DB_PASSWORD
          value: "P@ssw0rd2023!"
        - name: JWT_SECRET
          value: "hvt-jwt-prod-secret"
```

A versão moderna deve ter: alta disponibilidade (replicas ≥ 3); imagem versionada (sem `:latest`); secrets fora do manifest (referência via `secretKeyRef` para um Secret separado); `resources.requests` e `resources.limits`; `livenessProbe` e `readinessProbe`; `securityContext` com `runAsNonRoot: true`; demais práticas padrão de produção.

**Tarefa**

Aplicar o framework **B-A-B** (Before, After, Bridge) e escrever o prompt que, recebendo esse manifest, produza a versão modernizada.

**Entregar em `questoes/05-deployment-modernizado/`**

- `prompt.md`
- `deployment.yaml` — Deployment modernizado.
- `secret.yaml` — Secret separado, com placeholders `<BASE64_DB_PASSWORD>` e `<BASE64_JWT_SECRET>` (não inventar valores reais).
- `README.md`

---

### Q06 — Módulo Terraform S3 no Padrão Interno (C-A-R-E)

**Cenário**

Strickland (Segurança e Compliance) publicou o padrão interno de IaC. Doc Brown (CTO) pediu um módulo Terraform reutilizável para criar buckets S3 aderentes a esse padrão. O módulo será consumido por todos os squads.

**Especificações técnicas**

Padrão interno (Strickland) — deve ser embutido no Context do prompt:

- Tags obrigatórias em todo recurso: `Owner`, `CostCenter`, `Environment`.
- Prefixo `hvt-` no nome de todo recurso AWS.
- Todo bucket S3 deve ter: encryption habilitada (SSE-S3 mínimo, SSE-KMS opcional), versioning ativo, block public access total (4 atributos `true`), logging configurado.
- Variáveis de entrada em `variables.tf` com `description` e `type` obrigatórios.

Exemplo de estilo (módulo VPC já existente — deve ser embutido no Example do prompt):

```hcl
variable "environment" {
  description = "Nome do ambiente (dev, staging, production)"
  type        = string
}

locals {
  common_tags = {
    Owner       = var.owner
    CostCenter  = var.cost_center
    Environment = var.environment
  }
}

resource "aws_vpc" "this" {
  cidr_block = var.cidr_block
  tags = merge(local.common_tags, {
    Name = "hvt-vpc-${var.environment}"
  })
}
```

**Tarefa**

Aplicar o framework **C-A-R-E** (Context, Action, Result, Example) e escrever o prompt que produza o módulo Terraform S3 aderente ao padrão, no mesmo estilo do exemplo.

**Entregar em `questoes/06-modulo-terraform-s3/`**

- `prompt.md`
- `modulo/main.tf`
- `modulo/variables.tf`
- `modulo/outputs.tf`
- `modulo/examples/basic/main.tf`
- `README.md`

---

### Q07 — Runbook para Alerta Recorrente (R-I-S-E)

**Cenário**

Toda semana, em média 4 vezes, o Beacon dispara o mesmo alerta no canal de plantão: `[CRITICAL] High memory usage on Chronos API pods (>85% for 10min)`. O plantão gasta de 30 a 40 minutos para resolver, com alta variância porque não há procedimento documentado. Lorraine (SRE) quer um runbook que qualquer plantonista consiga seguir de ponta a ponta.

**Especificações técnicas**

Ambiente do Chronos:

- Cluster: EKS, namespace `production`.
- Réplicas: 6 com HPA (min 4, max 12, alvo CPU 70%).
- Deploy: Argo CD a partir de `hvt/chronos-api`.
- Dependências diretas: Ledger (PostgreSQL) e Reactor (filas SQS).
- Observabilidade: métricas em `/metrics`, logs no Beacon, dashboards em Grafana.
- Ferramentas no plantão: `kubectl`, `aws cli`, `argocd cli`.
- Canal: `#oncall-chronos`.
- Time sênior de escalação: `@chronos-core` (SLA: 15 min em horário comercial, 30 min fora).

O runbook deve cobrir: passos iniciais de diagnóstico com **comandos exatos** a rodar; **verificação esperada** ao final de cada passo; **critérios objetivos** para escalar ao time sênior; **critério para encerrar o incidente**.

**Tarefa**

Aplicar o framework **R-I-S-E** (Role, Input, Steps, Expectation) e escrever o prompt que produza esse runbook procedural completo.

**Entregar em `questoes/07-runbook-memoria/`**

- `prompt.md`
- `runbook.md`
- `README.md`

---

### Q08 — Postmortem Técnico de Incidente em Produção (Framework de Escolha)

**Cenário**

Um incidente está em andamento durante pico de tráfego. Doc Brown (CTO) entrou na call e precisa de um postmortem técnico em **20 minutos** para decidir entre **(A) rollback** do deploy `v2.48.0` (que subiu ontem) e **(B) scaling emergencial** (aumento de limits do RDS e do pool de conexões).

**Especificações técnicas**

Todos os artefatos abaixo devem ser embutidos no prompt.

Evento do deploy anterior:

```
Deploy chronos-api: v2.47.0 -> v2.48.0
Argo CD sync: 2026-04-23 18:42:11 UTC
Changelog:
- Adicionado endpoint POST /v2/transactions/batch
- Refatorado cliente do Ledger (pool de conexoes movido para nova biblioteca interna)
- Bump de psycopg 3.1.18 -> 3.2.0
- Reduzido timeout do Ledger de 5s para 2s
```

Métricas do Beacon (últimos 30 min):

```
timestamp                p99_latency_ms   req_rate_s   err_rate_pct
2026-04-24 13:30 UTC     420              1200         0.2
2026-04-24 13:45 UTC     510              1450         0.3
2026-04-24 14:00 UTC     780              1780         0.8
2026-04-24 14:10 UTC     2400             2100         4.5
2026-04-24 14:15 UTC     5200             2400         8.2
2026-04-24 14:20 UTC     8100             2650         11.7
```

Trecho do log do pod `chronos-api-79c4d8b9-xk2jp`:

```
2026-04-24 14:19:48 [ERROR] [ledger-client] connection pool exhausted (max=20, active=20, waiting=147)
2026-04-24 14:19:49 [WARN]  [ledger-client] query timeout after 2000ms: SELECT ... FROM transactions WHERE ...
2026-04-24 14:19:49 [ERROR] [handler] POST /v2/transactions/batch failed: context deadline exceeded
2026-04-24 14:19:50 [ERROR] [ledger-client] connection reset by peer
2026-04-24 14:19:51 [WARN]  [circuit-breaker] ledger-client OPEN (threshold 50%, current 87%)
2026-04-24 14:19:52 [ERROR] [reactor] failed to publish message: chronos-api upstream error
```

Estado do Reactor (fila `chronos-transactions`):

- 50.127 mensagens acumuladas, crescendo a ~800/min.
- Consumer lag atual: 18 minutos e aumentando.

Estado do cluster:

- Chronos: 12/12 pods running (HPA no máximo).
- CPU médio dos pods: 62%. Memória média: 71%.
- Conexões ativas ao Ledger: 240/250 (limite do RDS).

**Tarefa**

Escolher entre os 5 frameworks (R-T-F, T-A-G, B-A-B, C-A-R-E, R-I-S-E) aquele que se aplica melhor a esse cenário e escrever o prompt que produza o postmortem técnico que Doc pediu. A Justificativa do `README.md` desta questão deve **comparar explicitamente o framework escolhido com pelo menos 2 outros**, apontando o que se ganha e o que se perde em cada alternativa.

**Entregar em `questoes/08-postmortem-incidente/`**

- `prompt.md`
- `postmortem.md`
- `README.md` (Justificativa estendida com comparação contra 2 alternativas)

---

## Critérios de Aceite

Todos os itens abaixo devem ser atingidos:

- [ ] 8 questões entregues, cada uma na pasta `questoes/NN-tema/` correspondente.
- [ ] Em cada pasta: `prompt.md`, artefato(s) gerado(s) e `README.md`.
- [ ] Todos os artefatos exigidos por questão presentes (lista em "Entregar" de cada questão).
- [ ] `README.md` de cada questão com as 4 seções fixas (Cenário, Modelo, Arquivos, Justificativa).
- [ ] Pelo menos **2 providers distintos** usados ao longo das 8 questões.
- [ ] Modelo identificado em cada questão com **1 linha** de "por quê".
- [ ] Justificativa de cada questão (Q01 a Q07) tem **2 a 4 linhas** e aponta onde cada componente do framework aparece no prompt.
- [ ] Justificativa da Q08 compara o framework escolhido com **pelo menos 2 alternativas**.
- [ ] Repositório público no GitHub com `README.md` na raiz contendo índice das questões.

## Pitfalls Comuns

- **Prompt genérico** — "Você é um assistente, crie um Dockerfile" não aplica framework. Cada componente deve estar nomeado em tag (`[ROLE]`, `[TASK]`, etc.) e usar o contexto técnico específico da questão.
- **Output que não atende ao requisito técnico** — Dockerfile com `:latest`, query SQL usando `NOW()` em vez de `2026-04-24`, deployment sem `runAsNonRoot`, módulo Terraform sem prefixo `hvt-`. Output que não cumpre o requisito não atende ao critério, mesmo com prompt bem-feito.
- **Justificativa que só descreve o framework** — Ver seção "Justificativa: O Que Conta e O Que Não Conta".
- **Q08 sem comparação com 2 alternativas** — A justificativa estendida é o coração da questão. Sem ela, critério não atendido.
- **Apenas 1 provider** — O critério global exige 2 providers distintos ao longo das 8 questões. Usar só ChatGPT (ou só Claude, ou só Gemini) em todas as questões não atende.

## Ordem de Execução Sugerida

1. Ler o desafio inteiro e revisar o Guia Prático do capítulo.
2. Para cada questão: desenhar o prompt aplicando o framework, executar no modelo escolhido, salvar prompt e output, preencher o `README.md` da questão.
3. Preencher o `README.md` raiz com índice das 8 questões.
4. Publicar o repositório no GitHub.

## Entregável

Repositório público no GitHub seguindo a estrutura especificada, com as 8 questões resolvidas. Enviar o link do repositório ao final do desafio.
