# Troubleshooting

## 1. Check modem detection

```bash
lsusb
ls -l /dev/ttyUSB*
```

Expected USB ID:

```text
2c7c:0901
```

## 2. Test AT port

```bash
sudo minicom -D /dev/ttyUSB0
```

Run:

```text
AT
AT+CPIN?
AT+CSQ
AT+CEREG?
AT+CGATT?
```

Expected:

```text
OK
+CPIN: READY
+CEREG: 0,1
```

`0,5` is also okay. It means roaming/registered.

## 3. PPP interface exists but is DOWN after boot

Restart service:

```bash
sudo systemctl restart jio-ppp.service
```

If restart works, the modem was not ready during boot. This project waits for modem readiness, but some modems can still need extra time. Increase:

```bash
sudo nano /etc/jio-ppp.conf
```

Change:

```bash
MODEM_WAIT_TIMEOUT="120"
```

Restart:

```bash
sudo systemctl restart jio-ppp.service
```

## 4. Internet by IP works but domain does not

Test:

```bash
ping -I ppp0 8.8.8.8 -c 4
ping -I ppp0 google.com -c 4
cat /etc/resolv.conf
```

If DNS fails, set a DNS server manually or verify `usepeerdns` in `/etc/ppp/peers/jio`.

## 5. Useful logs

```bash
sudo journalctl -u jio-ppp.service -n 100 --no-pager
sudo journalctl -u jio-ppp-monitor.service -n 100 --no-pager
sudo tail -n 100 /var/log/jio-ppp.log
```
