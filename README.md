# Desafio - Frameworks de Prompt Engineering

Resolução das 8 questões do desafio do Capítulo 01.

## Estrutura

Cada questão fica em uma pasta dentro de `questoes/`, com:

- `prompt.md` — o prompt exato que mandei para o modelo
- artefato(s) com extensão nativa (Dockerfile, .sql, .yaml, .tf, etc.)
- `README.md` — cenário, modelo usado e justificativa do framework

Separei assim para o prompt ficar isolado (vai ser fácil versionar quando chegar no Capítulo 04) e o output já ter a extensão certa para usar direto, sem ter que copiar de bloco markdown.

## Resumo das questões

| Q | Framework | Tema | Modelo |
|---|---|---|---|
| 01 | R-T-F | Dockerfile do Lift | Claude Sonnet 4.5 |
| 02 | R-T-F | Backup do Ledger | GPT-4o |
| 03 | T-A-G | Relatório de custos cloud | Claude Sonnet 4.5 |
| 04 | T-A-G | Query SQL de transações | Gemini 2.5 Pro |
| 05 | B-A-B | Modernizar deployment | Claude Sonnet 4.5 |
| 06 | C-A-R-E | Módulo Terraform S3 | Gemini 2.5 Pro |
| 07 | R-I-S-E | Runbook de memória | GPT-4o |
| 08 | R-I-S-E (escolha livre) | Postmortem técnico | Claude Opus 4.7 |

Providers usados: Anthropic, OpenAI e Google.

## Sobre o `ENUNCIADO.md`

Criei uma nova versão do enunciado (`ENUNCIADO.md` na raiz) tentando resolver alguns pontos de melhoria que identifiquei comparado à versão original. Os principais:

- **Storytelling muito verboso** — a lista detalhada de personas no início (com nome e descrição de cada um) foi cortada. Os nomes aparecem inline nas questões com o role anotado, ex.: "Lorraine (SRE) descobriu que…".
- **Falta de clareza no que entregar e como** — adicionei templates obrigatórios para `prompt.md` e `README.md` de cada questão, mais uma árvore de estrutura prescritiva do repositório.
- **Estruturação das questões** — cada uma tem `Cenário`, `Especificações técnicas`, `Tarefa` e `Entregar` em ordem fixa, em vez de prosa corrida misturando contexto e requisitos.
- **Critérios de avaliação explícitos** — adicionei seção "Pitfalls Comuns" (erros que mais derrubam aluno) e "Justificativa: o que conta e o que não conta" (mata a confusão mais comum nesse tipo de desafio).
- **Sem opcional** — o bônus de marketing pessoal saiu. Tudo no enunciado novo é obrigatório.

Original: 265 linhas em prosa densa. Nova versão: 555 linhas em listas, blocos de código e templates — mais linhas, mas tempo de leitura menor e menos margem para o aluno entregar fora do esperado.

