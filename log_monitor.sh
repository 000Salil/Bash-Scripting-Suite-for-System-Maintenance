#!/usr/bin/ env bash

set -euo pipefail
source "$(dirname "$0")/lib_common.sh"

LOG_TO_MONITOR="${1:-/var/log/syslog}"
PATTERN="${2:-ERROR|CRITICAL|fail|Failed}"
SINCE="${3:-10m}"
ALERT_EMAIL="${ALERT_EMAIL:-}"

lock
log "INFO" "Monitoring $LOG_TO_MONITOR for pattern: $PATTERN (since: $SINCE)"

if [[ "$LOG_TO_MONITOR" == "journal" ]] || [[ "$LOG_TO_MONITOR" == "/var/log/journal" ]]; then
matches=$(journalctl --since="$SINCE" -o short-iso | egrep -i "$PATTERN" || true)
else
if [[ -f "$LOG_TO_MONITOR" ]]; then
matches=$(tail -n 1000 "$LOG_TO_MONITOR" | egrep -i "$PATTERN" || true)
else
log "WARN" "Log file not found: $LOG_TO_MONITOR"
matches=""
fi
fi

if [[ -n "$matches" ]]; then
log "WARN" "Found matches in $LOG_TO_MONITOR:"
log "WARN" "$matches"

ALERT_FILE="/tmp/maintenance_alert_$(date +%s).txt"
{
echo "Time: $(date -Iseconds)"
echo "Log: $LOG_TO_MONITOR"
echo "Pattern: $PATTERN"
echo "---"
echo "$matches"
} > "$ALERT_FILE"
log "INFO" "Alert stored in $ALERT_FILE"

if [[ -n "$ALERT_EMAIL" ]] && command -v mail >/dev/null2>&1; then
log "INFO" "Sending email alert to $ALERT_EMAIL"
cat "$ALERT_FILE" | mail -s "Maintenance alert: $PATTERN on $(hostname)" "$ALERT_EMAIL" }} log "WARN" "mail command failes"
else
log "INFO" "No ALERT_EMAIL configured or mail command missing; skipping email"
fi
else
log "INFO" "No matches found in $LOG_TO_MONITOR"
fi

unlock
