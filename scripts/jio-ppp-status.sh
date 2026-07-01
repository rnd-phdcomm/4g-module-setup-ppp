#!/bin/bash
set -euo pipefail

echo "==== Services ===="
systemctl --no-pager status jio-ppp.service || true
systemctl --no-pager status jio-ppp-monitor.service || true

echo
 echo "==== PPP Interface ===="
ip addr show ppp0 || true

echo
 echo "==== Route ===="
ip route || true

echo
 echo "==== DNS ===="
cat /etc/resolv.conf || true

echo
 echo "==== USB Modem ===="
lsusb || true
ls -l /dev/ttyUSB* 2>/dev/null || true

echo
 echo "==== Recent logs ===="
journalctl -u jio-ppp.service -n 40 --no-pager || true
journalctl -u jio-ppp-monitor.service -n 40 --no-pager || true
