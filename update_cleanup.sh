#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib_common.sh"

lock
log "INFO" "Starting update and cleanup"

if command -v apt-get >/dev/null 2>&1; then
PM="apt"
elif command -v dnf >/dev/null 2>&1; then
PM="dnf"
elif command -v yum >/dev/null 2>&1; then
PM="yum"
else
die "No supported package manager found (apt/dnf/yum)."
fi

log "INFO" "Using package manager: $PM"

if [[ "$PM" == "apt" ]]; then
run_and_log "apt-get update -y"
run_and_log "DEBIAN_FRONTEND=noninteractive apt-get upgrade -y"
run_and_log "apt-get autoremove -y"
run_and_log "apt-get autoclean -y"
elif [[ "$PM" == "dnf"]]; then
run_and_log "dnf -y upgrade"
run_and_log "dnf -y autoremove"
run_and_log "dnf -y clean all"
elif [[ "$PM" == "yum" ]]; then
run_and_log "yum -y update"
run_and_log "yum -y autoremove"
run_and_log "yum -y clean all"
fi

if command -v journalctl >/dev/null 2>&1; then
log "INFO" "Vacuuming journal logs older than 2 weeks"
run_and_log "journalctl --vacuum-time=2weeks"
fi

log "INFO" "Update and cleanup finished"

unlock 
