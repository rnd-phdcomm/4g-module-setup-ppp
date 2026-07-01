#!/bin/bash
set -euo pipefail

if [ "${EUID}" -ne 0 ]; then
    echo "Please run as root: sudo ./uninstall.sh"
    exit 1
fi

systemctl stop jio-ppp-monitor.service 2>/dev/null || true
systemctl stop jio-ppp.service 2>/dev/null || true
systemctl disable jio-ppp-monitor.service 2>/dev/null || true
systemctl disable jio-ppp.service 2>/dev/null || true

rm -f /etc/systemd/system/jio-ppp.service
rm -f /etc/systemd/system/jio-ppp-monitor.service
rm -f /usr/local/bin/jio-ppp-start.sh
rm -f /usr/local/bin/jio-ppp-monitor.sh
rm -f /usr/local/bin/jio-ppp-status
rm -f /etc/chatscripts/jio
rm -f /etc/ppp/peers/jio

systemctl daemon-reload

echo "Uninstalled Jio PPP services and scripts."
echo "Kept /etc/jio-ppp.conf and /var/log/jio-ppp.log for reference."
