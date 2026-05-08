# Questão 02 — Script de backup do Ledger

**Framework:** R-T-F (Role, Task, Format)

## Cenário

Lorraine descobriu que o Ledger (PostgreSQL na EC2 que o George subiu anos atrás) nunca teve rotina automatizada de backup. Quer fechar com cron diária. Script tem que rodar `pg_dump`, compactar com gzip, subir pro bucket `hvt-ledger-backups`, manter 30 dias de retenção, logar em `/var/log/ledger-backup.log` e sair com exit code adequado em caso de falha.

## Modelo

**GPT-4o** (OpenAI) — meu modelo padrão para scripts bash, costuma sair shellcheck-clean sem precisar de muita iteração.

## Arquivos

- [`prompt.md`](./prompt.md) — prompt enviado ao modelo
- [`ledger-backup.sh`](./ledger-backup.sh) — script principal
- [`ledger-backup.cron`](./ledger-backup.cron) — entrada de crontab
- [`install.sh`](./install.sh) — comandos de instalação e smoke test

## Justificativa

Role no `[ROLE]` (SRE com mania de shellcheck-clean), Task no `[TASK]` com os 10 requisitos numerados, e Format no `[FORMAT]` definindo 3 blocos de código (script + cron + install). Numerar os requisitos foi o que evitou o modelo pular a retenção do S3 e o trap de cleanup, que costumam ficar de fora num primeiro draft.
