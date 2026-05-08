# Questão 03 — Relatório de redução de custos cloud

**Framework:** T-A-G (Task, Action, Goal)

## Cenário

Goldie definiu meta de 15% de redução do custo cloud no trimestre, sem degradar SLA. Doc Brown passou o breakdown AWS do último mês (12 linhas, ~US$ 41.800/mês). Preciso devolver um relatório com oportunidades priorizadas por impacto, % da conta, esforço (B/M/A) e riscos/pré-requisitos.

## Modelo

**Claude Sonnet 4.5** (Anthropic) — escolhi pela qualidade em análise tabular e cálculo de percentuais sem alucinar quando o denominador está no prompt.

## Arquivos

- [`prompt.md`](./prompt.md) — prompt enviado ao modelo
- [`relatorio.md`](./relatorio.md) — output (relatório executivo)

## Justificativa

Task no `[TASK]` (analisar o CSV e produzir o relatório), Action no `[ACTION]` com os critérios explícitos para classificar esforço e ordenar por impacto, e Goal no `[GOAL]` ancorando os 15% e o público (CEO + CTO em reunião). O Goal foi o que deixou o tom executivo, sem hedge. Numa próxima vez pediria também coluna de "tempo até realizar a economia" — Goldie ia querer isso.
