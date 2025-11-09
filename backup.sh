#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib_common.sh"

DEST="${1:-}"
if [[ -z "$DEST" ]]; then
if [[ $EUID -eq 0 ]]; then
DEST="/var/backups/maintenance"
else
DEST="$HOME/maintenance-backups"
fi
fi

BACKUP_ITEMS=(/etc /home /var/www)
MAX_BACKUPS=7
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
ARCHIVE_NAME="backup_${TIMESTAMP}.tar.gz"

lock

log "INFO" "Starting backup to $DEST"

mkdir -p "$DEST"

items_to_archive=()
for p in "${BACKUP_ITEMS[@]}"; do
if [[ -e "$p" ]]; then
items_to_archive+=("$p")
else
log "WARN" "Path not found: $p (skipping)"
fi
done

if [[ ${#items_to_archive[@]} -eq 0 ]]; then
die "No existing items to back up. Check BACKUP_ITEMS."
fi

tar -czf "$DEST/$ARCHIVE_NAME" "${items_to_archive[@]}" || die "tar failed"

log "INFO" "Backup created: $DEST/$ARCHIVE_NAME"

cd "$DEST"
ls -1t backup_*.tar.gz 2>/dev/null | tail -n "+$((MAX_BACKUPS+1))" | xargs -r rm -f --
log "INFO" "Rotation complete (kept $MAX_BACKUPS backups)"

unlock
