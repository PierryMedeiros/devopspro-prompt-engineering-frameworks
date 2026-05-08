# Postmortem técnico — chronos-api / Ledger saturation
**Incidente:** 2026-04-24 ~13:30 UTC → em curso
**Autor:** on-call Chronos
**Para:** Doc Brown (CTO)

## 1. Sumário executivo

Saturação do pool de conexões do `ledger-client` no `chronos-api`,
amplificada pelo endpoint novo `POST /v2/transactions/batch` e pela
redução do timeout do Ledger de 5s para 2s, ambos introduzidos no
deploy `v2.48.0` de ontem 18:42 UTC. Impacto agora: p99 8100 ms,
erro 11,7%, fila do Reactor com 50.127 msgs e crescendo.
**Recomendação: OPÇÃO A — rollback de v2.48.0 para v2.47.0. Confiança: ALTA.**

## 2. Timeline reconstruída

| Timestamp (UTC) | Evento | Fonte |
|---|---|---|
| 2026-04-23 18:42:11 | Argo CD sync `chronos-api` v2.47.0 → v2.48.0 | [Deploy] |
| 2026-04-24 13:30 | Tráfego em 1.200 req/s, p99 420 ms, err 0,2% — baseline | [Métrica] |
| 2026-04-24 13:45 | Tráfego subindo (1.450 req/s), p99 510 ms, err 0,3% | [Métrica] |
| 2026-04-24 14:00 | 1.780 req/s, p99 780 ms, err 0,8% — primeiro sinal de pressão | [Métrica] |
| 2026-04-24 14:10 | 2.100 req/s, p99 2.400 ms, err 4,5% — degradação visível | [Métrica] |
| 2026-04-24 14:15 | 2.400 req/s, p99 5.200 ms, err 8,2% — HPA atinge teto (12/12) | [Métrica] [Cluster] |
| 2026-04-24 14:19:48 | `connection pool exhausted (max=20, active=20, waiting=147)` | [Log] |
| 2026-04-24 14:19:49 | `query timeout after 2000ms` em endpoint `POST /v2/transactions/batch` | [Log] |
| 2026-04-24 14:19:51 | Circuit breaker `ledger-client` OPEN (87% > threshold 50%) | [Log] |
| 2026-04-24 14:19:52 | Reactor falha em publicar (`chronos-api upstream error`) | [Log] [Reactor] |
| 2026-04-24 14:20 | 2.650 req/s, p99 8.100 ms, err 11,7%; RDS 240/250 conn | [Métrica] [Cluster] |
| 2026-04-24 14:20 | Reactor: 50.127 msgs acumuladas, lag 18 min, +800/min | [Reactor] |

## 3. Análise de causa raiz

### H1 — Pool de conexões insuficiente combinado com endpoint amplificador (PRIMÁRIA)

**Evidência:**
- `connection pool exhausted (max=20, active=20, waiting=147)` às 14:19:48.
- 12 pods × 20 conexões = **240 conexões totais**, exatamente o número observado no RDS (240/250). Isso indica que o pool de 20 por pod foi dimensionado **sem coordenação com o limite do RDS** — qualquer aumento de pool por pod hoje empurra o RDS além do teto.
- O endpoint novo `POST /v2/transactions/batch` aparece literalmente na linha de timeout (14:19:49). Endpoints batch tipicamente fazem N queries por request, multiplicando a pressão sobre o pool.

**O que refutaria:** se o pool já estivesse com `max=20` em v2.47.0 e o erro só aparecesse agora, indicaria gatilho externo. Pelo changelog, o cliente foi refatorado em v2.48.0, então o sizing foi reescolhido nesse deploy.

### H2 — Timeout 2s vs 5s amplificando contenção (CONTRIBUINTE FORTE)

**Evidência:**
- Changelog v2.48.0: "Reduzido timeout do Ledger de 5s para 2s".
- Log às 14:19:49: `query timeout after 2000ms`.
- Com timeout menor, queries que antes completariam em 3–4s agora viram timeout, devolvendo erro para upstream → upstream retenta → cria nova conexão → pool satura mais rápido.

**O que refutaria:** se queries do Ledger estivessem todas <500ms p99 baseline, o corte de 5s para 2s seria seguro. O log mostra claramente queries reais batendo nos 2000ms.

### H3 — Endpoint novo `/v2/transactions/batch` como amplificador (CONTRIBUINTE)

**Evidência:** o único endpoint citado nos logs de erro do handler é o novo. É o suspeito direto pela curva de tráfego correlacionar com horário comercial em pico — quando consumidores externos passariam a usar o batch.

**O que refutaria:** dados de tráfego por endpoint não estão no input. Se o batch responder por <5% dos requests, ele seria suspeito secundário, e a saturação viria do tráfego total apenas.

### H4 — Limite do RDS (240/250) como ponto de saturação real (SECUNDÁRIA)

**Evidência:** 240/250 conexões ativas. Mesmo que aumentássemos o pool no app, o RDS já está em 96% do limite. Subir pool sem subir o RDS não resolve.

**O que refutaria:** nada — é fato observado. Mas é **consequência** de H1, não causa raiz.

### H5 — Regressão em psycopg 3.1.18 → 3.2.0 (POUCO PROVÁVEL)

**Evidência:** bump de versão minor sem changelog detalhado disponível.

**O que refutaria:** ausência de erros tipicamente associados a regressões de driver (segfault, encoding, prepared statement). Os erros visíveis (pool exhausted + timeout) são compatíveis com qualquer driver. Mantenho como follow-up, não como suspeita primária.

## 4. Correlação deploy ↔ incidente

O deploy foi às 18:42 UTC de ontem; o incidente começa a aparecer ~14:00 UTC de hoje (~19h depois). Compatível com regressão tardia: o tráfego entre 19:00 UTC de ontem e 13:00 UTC de hoje (madrugada/manhã em horário comercial latino) é tipicamente 30–40% do pico do meio-dia. O pool de 20 e o timeout de 2s **só falham acima de um throughput crítico**, e a curva [Métrica] mostra o crossing por volta de 1.780 req/s às 14:00. Não é deploy ruim que falha imediatamente; é **deploy ruim que falha quando o tráfego comercial chega**. Padrão clássico.

## 5. Decisão recomendada — **OPÇÃO A: rollback v2.48.0 → v2.47.0**

### Por que A e não B (agora)
- Rollback reverte 4 mudanças simultaneamente (pool refactor + timeout 2s + batch endpoint + psycopg bump). **Não conseguimos isolar qual é a culprit durante o incidente** — corrigir só uma é apostar.
- Aumentar limit do RDS exige `modify-db-instance` que aplica em janela ou força reboot — minutos a horas. Aumentar pool no app sem subir RDS empurra o limite RDS de 250 para o teto e quebra outras dependências do banco.
- v2.47.0 rodou estável até 18:42 ontem com mesmo perfil de tráfego histórico. **Estado conhecido-bom existe e é alcançável em 3–5 min via Argo CD.**

### Tempo esperado para estabilização
3–5 min para Argo CD reciclar todos os pods em rolling, +5–10 min para a fila do Reactor drenar (50.127 msgs / consumer normal ~5.000/min ≈ 10 min após circuit breaker fechar).

### Riscos do rollback
- v2.47.0 não tem o endpoint `POST /v2/transactions/batch`. Clientes que adotaram o batch nas últimas horas vão receber 404. Aceitável: até ontem 18:42 ninguém usava esse endpoint.
- Possível débito do Reactor: mensagens enfileiradas referindo schema do v2.48.0. Verificar idempotência do consumer antes de drenar.

### O que monitorar nos próximos 15 min (pós-rollback)
- p99 < 800 ms.
- err_rate < 0,5%.
- Conexões RDS < 200/250.
- Circuit breaker do `ledger-client` em CLOSED.
- Consumer lag do Reactor decrescendo (-1.000/min mínimo).

### Plano contingente
Se em 10 min após rollback o p99 não cair de 8.100 para <2.000 ms, então a hipótese H1/H2 está parcialmente errada e o gatilho é puro pico de tráfego. Aí entra a **Opção B** como segunda etapa: aumentar pool para 35 + RDS de 250 para 400 conexões, com janela curta de manutenção.

## 6. Follow-ups pós-incidente (não bloqueantes)

- **Pool sizing definitivo:** dimensionar baseado em (réplicas × pool) ≤ 70% do RDS limit. Hoje seria max=14 por pod com 12 réplicas, mas o número correto sai de teste de carga.
- **Revisão do corte de timeout 5s → 2s:** mais arriscado do que aparenta para queries do Ledger; precisa baseline real de p99 por query type.
- **Teste de carga do `POST /v2/transactions/batch`** antes de relançar — vetor mais provável da amplificação.
- **psycopg 3.2.0:** rebumpar separadamente em PR isolado para validar sem confundir com pool refactor.
- **Idempotência do consumer do Reactor:** confirmar que mensagens de v2.48.0 podem ser processadas por v2.47.0 sem corromper estado.

## Limitações da análise
- Não temos breakdown de tráfego por endpoint — não dá pra confirmar quanto do volume é do batch novo.
- Não temos métricas de latência do RDS (CPU, IOPS) — `DatabaseConnections` é o único dado do banco no input.
- Não temos changelog detalhado de psycopg 3.1.18 → 3.2.0 para confirmar/descartar H5 hoje.
