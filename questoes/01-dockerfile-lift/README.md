# Questão 01 — Dockerfile para o Lift

**Framework:** R-T-F (Role, Task, Format)

## Cenário

O Lift vai sair das VMs para o Kubernetes. API Python/Flask na porta 8080, com `requirements.txt` listado e duas envs (DATABASE_URL, API_KEY) que precisam estar no runtime. O comando de produção é `gunicorn --bind 0.0.0.0:8080 --workers 4 app:app`. Falta o Dockerfile e ele tem que seguir as boas práticas de hoje (multi-stage, não-root, sem `:latest`, etc).

## Modelo

**Claude Sonnet 4.5** (Anthropic) — escolhi por entregar Dockerfile direto com aderência a boas práticas de segurança e tamanho de imagem.

## Arquivos

- [`prompt.md`](./prompt.md) — prompt enviado ao modelo
- [`Dockerfile`](./Dockerfile) — output principal
- [`.dockerignore`](./.dockerignore) — output complementar

## Justificativa

Role no `[ROLE]` (DevOps sênior com foco em K8s e segurança), Task no `[TASK]` com a lista numerada de boas práticas obrigatórias, e Format no `[FORMAT]` exigindo só dois blocos de código sem prosa em volta. Listar as boas práticas como checklist explícito foi o detalhe que evitou o modelo esquecer healthcheck e usuário não-root — minha primeira tentativa, sem essa lista, veio sem o HEALTHCHECK.
