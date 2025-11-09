#!/usr/bin/env bash

set -o pipefail

if [[ $EUID -eq 0 ]]; then
LOGFILE="/var/log/maintenance_suite.log"
else
mkdir -p "$HOME/.local/share"
LOGFILE="$HOME/.local/share/maintenance_suite.log"
fi

LOCK_DIR="/tmp/maintenance_suite_lock"

log(){
local level="$1"; shift
local msg="$*"
local ts
ts=$(date '+%Y-%m-%d %H:%M:%S')
echo "[$ts] [$level] $msg"
echo "[$ts] [$level] $msg" >> "$LOGFILE"
}

die(){
log "ERROR" "$*"
unlock
exit 1
}

lock(){
if mkdir "$LOCK_DIR" 2>/dev/null; then
echo "$$" > "$LOCK_DIR/pid"
trap unlock EXIT INT TERM
else
local otherpid
otherpid=$(cat "$LOCK_DIR/pid" 2>/dev/null || echo "unknown")
die "Another maintenance process is running (pid: $otherpid). Exiting."
fi
}

unlock(){
if [[ -d "$LOCK_DIR" ]]; then
rm -f "$LOCK_DIR/pid"
rmdir "LOCK_DIR" 2>/dev/null || true
fi
}

run_and_log(){
local cmd="$*"
log "INFO" "Running: $cmd"
if eval "$cmd" >> "$LOGFILE" 2>&1; then
log "INFO" "Success: $cmd"
return 0
else
log "ERROR" "Failed: $cmd"
return 1
fi
}

