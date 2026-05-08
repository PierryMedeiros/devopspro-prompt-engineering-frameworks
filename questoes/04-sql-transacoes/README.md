# Questão 04 — Relatório mensal de transações do Ledger (SQL)

**Framework:** T-A-G (Task, Action, Goal)

## Cenário

Jennifer está montando apresentação para Goldie sobre crescimento de transações nos últimos 6 meses por categoria. Não escreve SQL e mandou a demanda. Categorias em produção: subscription, one_time, refund, credit_adjustment. Só entram transações `completed`, agrupadas por mês (YYYY-MM) e categoria, com quantidade e volume em reais (2 casas decimais). Janela: 6 meses corridos a partir de 2026-04-24.

## Modelo

**Gemini 2.5 Pro** (Google) — escolhi pela qualidade em SQL analítico e por respeitar índices existentes em vez de inventar.

## Arquivos

- [`prompt.md`](./prompt.md) — prompt enviado ao modelo
- [`query.sql`](./query.sql) — query gerada
- [`saida-exemplo.txt`](./saida-exemplo.txt) — exemplo do formato da saída

## Justificativa

Task no `[TASK]` (escrever a query SQL), Action no `[ACTION]` com 8 passos numerados (filtros, agrupamento, métricas, ordenação) e Goal no `[GOAL]` exigindo que rodasse em segundos e virasse slide direto. O passo 6 do Action proibindo JOIN com customers foi importante — sem isso o modelo costuma adicionar JOIN profilático que só atrapalha. Numa próxima já pediria variação mês-a-mês com `LAG`, porque a Goldie vai pedir.
