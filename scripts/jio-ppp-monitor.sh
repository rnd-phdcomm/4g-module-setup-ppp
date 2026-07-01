#!/bin/bash
set -euo pipefail

CONFIG="/etc/jio-ppp.conf"
[ -f "$CONFIG" ] && source "$CONFIG"

PING_TARGET="${PING_TARGET:-8.8.8.8}"
PING_COUNT="${PING_COUNT:-2}"
PING_INTERVAL="${PING_INTERVAL:-30}"
FAIL_LIMIT="${FAIL_LIMIT:-3}"
LOG_FILE="${LOG_FILE:-/var/log/jio-ppp.log}"
PPP_SERVICE="jio-ppp.service"

fail_count=0

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [monitor] $*" | tee -a "$LOG_FILE"
}

while true; do
    if ip link show ppp0 >/dev/null 2>&1 && ping -I ppp0 -c "$PING_COUNT" -W 5 "$PING_TARGET" >/dev/null 2>&1; then
        fail_count=0
        log "PPP internet OK via ppp0"
    else
        fail_count=$((fail_count + 1))
        log "PPP check failed ($fail_count/$FAIL_LIMIT)"
    fi

    if [ "$fail_count" -ge "$FAIL_LIMIT" ]; then
        log "Restarting $PPP_SERVICE"
        systemctl restart "$PPP_SERVICE" || true
        fail_count=0
        sleep 15
    fi

    sleep "$PING_INTERVAL"
done
