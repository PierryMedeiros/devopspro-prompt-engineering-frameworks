#!/usr/bin/env bash
# /usr/local/bin/ledger-backup.sh
# Daily backup of ledger_prod (PostgreSQL) to s3://hvt-ledger-backups/
# Retention: 30 days. Logs: /var/log/ledger-backup.log

set -euo pipefail

# ---- configuration ----
readonly PG_HOST="ledger-db.internal.hvt.io"
readonly PG_PORT="5432"
readonly PG_DB="ledger_prod"
readonly PG_USER="backup_user"
readonly S3_BUCKET="hvt-ledger-backups"
readonly AWS_REGION="us-east-1"
readonly WORKDIR="/var/backups/ledger"
readonly LOGFILE="/var/log/ledger-backup.log"
readonly RETENTION_DAYS=30

readonly TS="$(date -u +%Y-%m-%d_%H%M%S)"
readonly DUMP_FILE="${WORKDIR}/${PG_DB}_${TS}.sql.gz"

# ---- helpers ----
log() {
    printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*" | tee -a "$LOGFILE"
}

cleanup() {
    local rc=$?
    if [[ -f "$DUMP_FILE" ]]; then
        rm -f "$DUMP_FILE"
        log "[cleanup] removed local dump $DUMP_FILE"
    fi
    if (( rc != 0 )); then
        log "[FATAL] backup failed with exit code $rc"
    fi
    exit "$rc"
}
trap cleanup EXIT

prune_s3() {
    local cutoff
    cutoff="$(date -u -d "${RETENTION_DAYS} days ago" +%Y-%m-%d)"
    log "[prune] deleting objects older than ${cutoff} from s3://${S3_BUCKET}/"
    aws s3 ls "s3://${S3_BUCKET}/" --region "$AWS_REGION" \
      | awk -v cutoff="$cutoff" '$1 < cutoff && $4 ~ /\.sql\.gz$/ {print $4}' \
      | while IFS= read -r obj; do
            log "[prune] removing s3://${S3_BUCKET}/${obj}"
            aws s3 rm "s3://${S3_BUCKET}/${obj}" --region "$AWS_REGION" >/dev/null
        done
}

# ---- main ----
main() {
    : "${PGPASSWORD:?PGPASSWORD must be set (Secrets Manager + IAM role)}"
    mkdir -p "$WORKDIR"
    log "[start] backup of ${PG_DB} -> ${DUMP_FILE}"

    PGPASSWORD="$PGPASSWORD" pg_dump \
        --host="$PG_HOST" --port="$PG_PORT" \
        --username="$PG_USER" --dbname="$PG_DB" \
        --format=plain --no-owner --no-privileges \
      | gzip -c > "$DUMP_FILE"

    local size
    size="$(du -h "$DUMP_FILE" | cut -f1)"
    log "[dump] success — size=${size}"

    log "[upload] uploading to s3://${S3_BUCKET}/$(basename "$DUMP_FILE")"
    aws s3 cp "$DUMP_FILE" "s3://${S3_BUCKET}/" \
        --region "$AWS_REGION" --only-show-errors

    log "[upload] success"
    prune_s3
    log "[done] backup completed for ${PG_DB} (${TS})"
}

main "$@"
