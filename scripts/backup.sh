#!/usr/bin/env bash
# =============================================================================
# scripts/backup.sh
#
# Nightly backup of app data to S3.
# Requires: AWS CLI configured, BACKUP_S3_BUCKET set in .env
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../.env" 2>/dev/null || true

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_SRC="${BACKUP_SRC:-/var/app/data}"
S3_BUCKET="${BACKUP_S3_BUCKET:-}"
BACKUP_NAME="backup_${TIMESTAMP}.tar.gz"
TMP_PATH="/tmp/$BACKUP_NAME"

if [[ -z "$S3_BUCKET" ]]; then
  echo "❌ BACKUP_S3_BUCKET is not set. Add it to .env"
  exit 1
fi

echo "[$(date -u)] Starting backup of $BACKUP_SRC → s3://$S3_BUCKET/$BACKUP_NAME"

tar -czf "$TMP_PATH" -C "$(dirname "$BACKUP_SRC")" "$(basename "$BACKUP_SRC")"
aws s3 cp "$TMP_PATH" "s3://$S3_BUCKET/$BACKUP_NAME"
rm -f "$TMP_PATH"

echo "[$(date -u)] Backup complete: $BACKUP_NAME"
