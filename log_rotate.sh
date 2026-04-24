#!/usr/bin/env bash
# =============================================================================
# scripts/log_rotate.sh
#
# Compress and archive app logs weekly (EC2 only).
# Requires: LOG_DIR set in .env (defaults to /var/log/app)
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../.env" 2>/dev/null || true

LOG_DIR="${LOG_DIR:-/var/log/app}"
ARCHIVE_DIR="${LOG_ARCHIVE_DIR:-/var/log/app/archive}"
TIMESTAMP=$(date +"%Y%m%d")

mkdir -p "$ARCHIVE_DIR"

echo "[$(date -u)] Rotating logs in $LOG_DIR"

# Compress .log files older than 1 day (not already .gz)
find "$LOG_DIR" -maxdepth 1 -name "*.log" -mtime +1 | while read -r logfile; do
  gzip -c "$logfile" > "$ARCHIVE_DIR/$(basename "$logfile").$TIMESTAMP.gz"
  truncate -s 0 "$logfile"   # Clear original without deleting (keeps file handles open)
  echo "  Archived: $logfile"
done

# Delete archives older than 30 days
find "$ARCHIVE_DIR" -name "*.gz" -mtime +30 -delete
echo "[$(date -u)] Log rotation complete"
