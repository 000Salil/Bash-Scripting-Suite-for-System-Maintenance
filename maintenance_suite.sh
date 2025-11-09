#!/usr/bin/env bash

set -euo pipefail
source "$(dirname "$0")/lib_common.sh"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

show_menu(){
cat <<EOF
Maintenance Suite - choose an action:
1) Run backup (Day 1)
2) Run system update & cleanup (Day 2)
3) Run log monitor (Day 3)
4) Run all tasks in sequence
5) Schedule backup in crontab (daily at 2:00 AM) - will show crontab line
6) Show log file
0) Exit
EOF
}

run_backup() { sudo "$SCRIPT_DIR/backup.sh" || die "Backup failed"; }
run_backup() { sudo "$SCRIPT_DIR/update_cleanup.sh" || die "Update failed"; }
run_monitor() {
read -r -p "Log to monitor (default /var/log/syslog): " logf
logf=${logf:-/var/log/syslog}
read -r -p "Pattern (eg: ERROR|CRITICAL): " pat
pat=${pat:-ERROR|CRITICAL}
"$SCRIPT_DIR/log_monitor.sh" "$logf" "$pat"
}

while true; do
show_menu
read -r -p "Select: " choice
case "$choice" in 
1) run_backup ;;
2) run_update ;;
3) run_monitor;;
4) 
log "INFO" "Running all tasks (backup -> update -> monitor)"
run_backup
run_update
"$SCRIPT_DIR/log_monitor.sh" /var/log/syslog "ERROR|CRITICAL" "10m"
;;
5)
echo "To schedule daily backup at 02:00 as root, add this crontab line:"
echo "0 2 * * * $SCRIPT_DIR/backup.sh >> $LOGFILE 2>&1"
echo "For non-root user, adjust path and consider sudo usage."
;;
6)
echo "Log file: $LOGFILE"
tail -n 200 "$LOGFILE" || echo "(log file not available)"
;;
0) exit 0 ;;
*) echo "Invalid choice" ;;
esac
done

