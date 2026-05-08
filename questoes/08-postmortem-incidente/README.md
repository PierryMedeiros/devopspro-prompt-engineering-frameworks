# Questão 08 — Postmortem técnico em incidente em produção

**Framework escolhido:** R-I-S-E (Role, Input, Steps, Expectation)
**Frameworks comparados:** C-A-R-E e T-A-G

## Cenário

Incidente em curso no Chronos, pico de tráfego. Deploy `v2.48.0` subiu ontem 18:42 UTC. Métricas degradaram nos últimos 30 min (p99 de 420 ms → 8100 ms; erro 0,2% → 11,7%). Logs mostram pool exhausted (`max=20, waiting=147`), circuit breaker do `ledger-client` em OPEN, timeout de queries em 2s. Reactor com 50k mensagens acumuladas e lag de 18 min. Cluster Chronos no teto do HPA (12/12), RDS no limite (240/250 conexões). Doc precisa de postmortem técnico em **20 minutos** para decidir entre **A) rollback do v2.48.0** ou **B) scaling emergencial** (RDS + pool).

## Modelo

**Claude Opus 4.7** (Anthropic) — escolhi pela qualidade de raciocínio em decisão técnica sob pressão; é o modelo que tende a não devolver "talvez" ou "depende" quando o prompt pede compromisso.

## Arquivos

- [`prompt.md`](./prompt.md) — prompt enviado ao modelo
- [`postmortem.md`](./postmortem.md) — postmortem gerado

## Justificativa estendida

### Por que escolhi R-I-S-E

Os 5 artefatos do incidente (deploy, métricas, log, fila, cluster) são literalmente Input estruturado, e o postmortem precisa de uma sequência fixa de raciocínio (sumário → timeline → causa raiz → correlação deploy/incidente → decisão → follow-ups). Os componentes mapeiam direto:

- **Role**: tom técnico e o público (CTO que rejeita "talvez").
- **Input**: os 5 artefatos como dados brutos para o modelo ler com precisão.
- **Steps**: 6 seções na ordem certa. Sem isso, o modelo embaralha causa raiz e decisão na prosa.
- **Expectation**: critérios objetivos (decisão em negrito, confiança declarada, evidência citada por timestamp).

### Comparação com C-A-R-E

C-A-R-E ganharia em Context (descrever os 5 sistemas da Hill Valley, o histórico do George etc). Mas perde forte no Example: não tenho um postmortem anterior para usar como gabarito. Sem o Example, C-A-R-E vira um R-I-S-E mais frouxo, sem `Steps` explícitos. Resultado provável: a seção "correlação deploy ↔ incidente" sumiria por não ser "óbvia" — e perder essa seção em incidente em curso custa decisão errada.

### Comparação com T-A-G

T-A-G ganharia disciplina no Goal (decisão em 20 min, opção A ou B). O texto sairia mais curto e mais direto, talvez 200–300 palavras, bom para mensagem de Slack. Mas perde em Steps: análise multi-evidência em prosa contínua vira opinião sustentada por exemplos cherry-pick. Pior: sem prescrição da seção 4 (correlação deploy ↔ incidente), a pergunta crítica "deploy de 19h atrás é compatível com falha agora?" não entra espontaneamente.

### Conclusão

R-I-S-E é o único framework que absorve os 5 artefatos como Input estruturado, prescreve a sequência de raciocínio em Steps, e codifica o checklist do CTO em Expectation. C-A-R-E perde por falta de exemplo. T-A-G perde estrutura analítica. R-T-F é fino demais. B-A-B forçaria narrativa "antes/depois" que não é o ponto — o ponto é decidir.
