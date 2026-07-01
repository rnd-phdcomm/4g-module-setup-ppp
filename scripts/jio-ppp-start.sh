#!/bin/bash
set -euo pipefail

CONFIG="/etc/jio-ppp.conf"
[ -f "$CONFIG" ] && source "$CONFIG"

MODEM_USB_ID="${MODEM_USB_ID:-2c7c:0901}"
AT_PORT="${AT_PORT:-/dev/ttyUSB0}"
PPP_PEER="${PPP_PEER:-jio}"
MODEM_WAIT_TIMEOUT="${MODEM_WAIT_TIMEOUT:-90}"
LOG_FILE="${LOG_FILE:-/var/log/jio-ppp.log}"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

send_at() {
    local cmd="$1"
    timeout 3 bash -c "cat '$AT_PORT' & CATPID=\$!; sleep 0.2; echo -e '$cmd\r' > '$AT_PORT'; sleep 1; kill \$CATPID 2>/dev/null" 2>/dev/null || true
}

wait_for_modem() {
    local elapsed=0
    log "Waiting for modem USB ID $MODEM_USB_ID"
    while ! lsusb | grep -qi "$MODEM_USB_ID"; do
        sleep 1
        elapsed=$((elapsed + 1))
        if [ "$elapsed" -ge "$MODEM_WAIT_TIMEOUT" ]; then
            log "ERROR: Modem USB ID $MODEM_USB_ID not detected"
            return 1
        fi
    done
    log "Modem USB detected"

    elapsed=0
    log "Waiting for AT port $AT_PORT"
    while [ ! -e "$AT_PORT" ]; do
        sleep 1
        elapsed=$((elapsed + 1))
        if [ "$elapsed" -ge "$MODEM_WAIT_TIMEOUT" ]; then
            log "ERROR: AT port $AT_PORT not found"
            return 1
        fi
    done
    log "AT port exists: $AT_PORT"

    elapsed=0
    log "Waiting for modem AT response"
    while ! send_at "AT" | grep -q "OK"; do
        sleep 2
        elapsed=$((elapsed + 2))
        if [ "$elapsed" -ge "$MODEM_WAIT_TIMEOUT" ]; then
            log "ERROR: No AT OK response from $AT_PORT"
            return 1
        fi
    done
    log "AT response OK"

    log "Checking SIM readiness"
    elapsed=0
    while ! send_at "AT+CPIN?" | grep -q "READY"; do
        sleep 2
        elapsed=$((elapsed + 2))
        if [ "$elapsed" -ge "$MODEM_WAIT_TIMEOUT" ]; then
            log "WARNING: SIM not confirmed READY, continuing anyway"
            break
        fi
    done

    log "Checking network registration"
    elapsed=0
    while true; do
        if send_at "AT+CEREG?" | grep -Eq "\+CEREG:.*,[15]"; then
            log "LTE registered"
            break
        fi
        if send_at "AT+CREG?" | grep -Eq "\+CREG:.*,[15]"; then
            log "Network registered"
            break
        fi
        sleep 3
        elapsed=$((elapsed + 3))
        if [ "$elapsed" -ge "$MODEM_WAIT_TIMEOUT" ]; then
            log "WARNING: Network registration not confirmed, starting PPP anyway"
            break
        fi
    done
}

main() {
    mkdir -p "$(dirname "$LOG_FILE")"
    log "Stopping old PPP sessions"
    poff "$PPP_PEER" 2>/dev/null || true
    killall pppd 2>/dev/null || true
    rm -f /var/lock/LCK..ttyUSB* 2>/dev/null || true

    wait_for_modem

    log "Starting PPP peer: $PPP_PEER"
    exec /usr/sbin/pppd call "$PPP_PEER"
}

main "$@"
