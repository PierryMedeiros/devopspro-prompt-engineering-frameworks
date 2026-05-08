[ROLE]
Você é um SRE sênior especializado em rotinas de backup de PostgreSQL
em AWS, com forte experiência em scripts bash robustos para produção
(set -euo pipefail, trap de cleanup, idempotência, observabilidade,
exit codes adequados). Seus scripts costumam passar limpos em
shellcheck.

[TASK]
Escrever um script bash para backup automatizado do PostgreSQL Ledger,
que vai rodar como cron diária na própria instância EC2 do banco.

Ambiente de execução:
- Host PostgreSQL: ledger-db.internal.hvt.io:5432
- Database: ledger_prod
- Usuário: backup_user
- Senha: variável de ambiente PGPASSWORD (populada pelo AWS Secrets
  Manager via IAM role da instância — NÃO hardcodear, NÃO inventar)
- SO: Ubuntu 22.04 LTS
- Região AWS: us-east-1
- Diretório local: /var/backups/ledger (80 GB livres)
- Tamanho médio do dump compactado: ~12 GB
- Bucket destino: s3://hvt-ledger-backups/

Requisitos funcionais:
1. Dump completo via pg_dump, formato plain piped para gzip
2. Nome do arquivo: ledger_prod_YYYY-MM-DD_HHMMSS.sql.gz (UTC)
3. Upload para s3://hvt-ledger-backups/ com aws s3 cp
4. Retenção de 30 dias no S3 (remover objetos mais antigos que 30 dias)
5. Log em /var/log/ledger-backup.log com timestamp ISO 8601 UTC em
   cada linha, função de log centralizada
6. Limpar arquivo local APÓS upload bem-sucedido
7. Exit code 0 em sucesso, !=0 em qualquer falha (set -e + trap)
8. Trap para garantir limpeza local mesmo em erro
9. set -euo pipefail no topo
10. Validar PGPASSWORD antes de começar (falhar cedo se ausente)

[FORMAT]
Três blocos de código, na seguinte ordem:

1. Script bash completo (`/usr/local/bin/ledger-backup.sh`), com
   shebang, comentários nos blocos lógicos, função de log centralizada
   e trap de cleanup.

2. Linha de crontab (`/etc/cron.d/ledger-backup`), com path absoluto e
   redirecionamento de stdout/stderr para /var/log/ledger-backup.log.

3. Comandos de instalação (chmod, chown, criação do logfile, smoke
   test manual).

Sem explicações fora dos blocos de código.
