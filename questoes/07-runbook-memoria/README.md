# Questão 07 — Runbook para alerta recorrente de memória

**Framework:** R-I-S-E (Role, Input, Steps, Expectation)

## Cenário

`[CRITICAL] High memory usage on Chronos API pods (>85% for 10min)` dispara umas 4 vezes por semana no `#oncall-chronos`. Tempo de resolução varia de 30 a 40 min porque ninguém documentou o procedimento. Lorraine quer um runbook que qualquer plantonista, sem conhecer o Chronos, consiga executar de ponta a ponta.

## Modelo

**GPT-4o** (OpenAI) — mesmo modelo que usei na Q02. Para documentação procedural com comandos específicos, costuma render bem sem custo de top de linha.

## Arquivos

- [`prompt.md`](./prompt.md) — prompt enviado ao modelo
- [`runbook.md`](./runbook.md) — runbook gerado

## Justificativa

Role no `[ROLE]` (SRE escrevendo para plantonista que nunca viu o serviço), Input no `[INPUT]` com alerta literal + ambiente + ferramentas + canal + SLA da escalação, Steps com a sequência de 6 seções fixas e timeboxes em cada uma, e Expectation com critérios mensuráveis (comandos específicos, output esperado por passo, happy path < 30 min). Os timeboxes nos Steps foram o que diferenciou runbook executável de doc decorativo.

Primeira tentativa veio sem timebox em cada Step e o runbook ficou narrativo, sem bifurcações claras. Adicionei `(timebox: X min)` explícito em cada seção dos Steps e o segundo run trouxe a estrutura procedural com critérios de "se ver X, vá para Y; se ver Z, escale".
