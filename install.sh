#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"

if [ "${EUID}" -ne 0 ]; then
    echo "Please run as root: sudo ./install.sh"
    exit 1
fi

echo "Installing required packages..."
apt update
apt install -y ppp usb-modeswitch usb-modeswitch-data minicom

if systemctl list-unit-files | grep -q '^ModemManager.service'; then
    echo "Disabling ModemManager to prevent it grabbing the modem..."
    systemctl stop ModemManager 2>/dev/null || true
    systemctl disable ModemManager 2>/dev/null || true
fi

echo "Installing PPP files..."
install -d /etc/chatscripts /etc/ppp/peers /usr/local/bin /etc/systemd/system
install -m 0644 "$PROJECT_DIR/chatscripts/jio" /etc/chatscripts/jio
install -m 0644 "$PROJECT_DIR/peers/jio" /etc/ppp/peers/jio
install -m 0755 "$PROJECT_DIR/scripts/jio-ppp-start.sh" /usr/local/bin/jio-ppp-start.sh
install -m 0755 "$PROJECT_DIR/scripts/jio-ppp-monitor.sh" /usr/local/bin/jio-ppp-monitor.sh
install -m 0755 "$PROJECT_DIR/scripts/jio-ppp-status.sh" /usr/local/bin/jio-ppp-status
install -m 0644 "$PROJECT_DIR/systemd/jio-ppp.service" /etc/systemd/system/jio-ppp.service
install -m 0644 "$PROJECT_DIR/systemd/jio-ppp-monitor.service" /etc/systemd/system/jio-ppp-monitor.service

if [ ! -f /etc/jio-ppp.conf ]; then
    install -m 0644 "$PROJECT_DIR/config.example" /etc/jio-ppp.conf
    echo "Created /etc/jio-ppp.conf"
else
    echo "/etc/jio-ppp.conf already exists, keeping existing config"
fi

# Ensure peer file AT port matches config
AT_PORT="/dev/ttyUSB0"
# shellcheck disable=SC1091
source /etc/jio-ppp.conf || true
sed -i "1c ${AT_PORT:-/dev/ttyUSB0}" /etc/ppp/peers/jio

touch /var/log/jio-ppp.log
chmod 644 /var/log/jio-ppp.log

echo "Enabling services..."
systemctl daemon-reload
systemctl enable jio-ppp.service
systemctl enable jio-ppp-monitor.service
systemctl restart jio-ppp.service
systemctl restart jio-ppp-monitor.service

echo "Done. Check status with:"
echo "  jio-ppp-status"
echo "  ip addr show ppp0"
echo "  ping -I ppp0 8.8.8.8 -c 4"
