#!/usr/bin/env bash
# install / smoke test do ledger-backup
# Rodar a partir deste diretório (questoes/02-backup-ledger/)

set -euo pipefail

sudo install -o root -g root -m 0750 ledger-backup.sh /usr/local/bin/ledger-backup.sh
sudo touch /var/log/ledger-backup.log
sudo chown root:adm /var/log/ledger-backup.log
sudo chmod 0640 /var/log/ledger-backup.log
sudo install -o root -g root -m 0644 ledger-backup.cron /etc/cron.d/ledger-backup

# smoke test (executa com PGPASSWORD vindo do Secrets Manager)
sudo PGPASSWORD="$(aws secretsmanager get-secret-value \
    --secret-id ledger/backup_user \
    --region us-east-1 \
    --query SecretString --output text)" \
  /usr/local/bin/ledger-backup.sh

# verificar resultado
sudo tail -n 20 /var/log/ledger-backup.log
aws s3 ls s3://hvt-ledger-backups/ --region us-east-1 | tail -n 5
