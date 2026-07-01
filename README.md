# Jio PPP Gateway for Raspberry Pi

Production-ready PPP setup for a Raspberry Pi 4 using a Quectel 4G modem, tested with Jio SIM and PPP interface `ppp0`.

This project is useful when you want a Raspberry Pi to use a 4G modem as an internet uplink for IoT gateways, AWS MQTT clients, industrial data loggers, or remote deployments.

## Features

- Auto-start PPP connection on boot
- Waits for modem USB detection before starting PPP
- Waits for `/dev/ttyUSB0` and AT command response
- Checks SIM readiness and network registration
- Creates `ppp0` interface using `pppd`
- Internet watchdog service
- Auto-restarts PPP when internet fails
- Logs to `/var/log/jio-ppp.log`
- One-command installer
- Uninstaller included
- GitHub-ready project structure

## Tested Setup

| Item | Value |
|---|---|
| Board | Raspberry Pi 4 |
| OS | Debian/Raspberry Pi OS Trixie |
| Modem | Quectel EC200U class modem |
| USB ID | `2c7c:0901` |
| SIM | Jio India |
| APN | `jionet` |
| PPP port | `/dev/ttyUSB0` |
| Interface | `ppp0` |

## Project Structure

```text
jio-ppp-rpi-gateway/
├── chatscripts/
│   └── jio
├── peers/
│   └── jio
├── scripts/
│   ├── jio-ppp-start.sh
│   ├── jio-ppp-monitor.sh
│   └── jio-ppp-status.sh
├── systemd/
│   ├── jio-ppp.service
│   └── jio-ppp-monitor.service
├── docs/
│   └── troubleshooting.md
├── config.example
├── install.sh
├── uninstall.sh
├── LICENSE
├── .gitignore
└── README.md
```

## Quick Install

```bash
sudo ./install.sh
```

The installer will:

1. Install required packages.
2. Disable `ModemManager` if present.
3. Copy PPP/chat/systemd files.
4. Create `/etc/jio-ppp.conf`.
5. Enable and start both services.

## Check Status

```bash
jio-ppp-status
```

Or manually:

```bash
systemctl status jio-ppp.service
systemctl status jio-ppp-monitor.service
ip addr show ppp0
ping -I ppp0 8.8.8.8 -c 4
```

## Configuration

Main config file after installation:

```bash
/etc/jio-ppp.conf
```

Default values:

```bash
MODEM_USB_ID="2c7c:0901"
AT_PORT="/dev/ttyUSB0"
PPP_PEER="jio"
APN="jionet"
PING_TARGET="8.8.8.8"
PING_INTERVAL="30"
FAIL_LIMIT="3"
```

If your AT command port is different, edit:

```bash
sudo nano /etc/jio-ppp.conf
```

Then restart:

```bash
sudo systemctl restart jio-ppp.service
sudo systemctl restart jio-ppp-monitor.service
```

## Logs

```bash
sudo journalctl -u jio-ppp.service -f
sudo journalctl -u jio-ppp-monitor.service -f
sudo tail -f /var/log/jio-ppp.log
```

## Manual Recovery

```bash
sudo systemctl restart jio-ppp.service
ip addr show ppp0
ping -I ppp0 8.8.8.8 -c 4
```

## Uninstall

```bash
sudo ./uninstall.sh
```

## Notes

- `ModemManager` is disabled because it may capture `/dev/ttyUSB*` ports and block PPP.
- For this tested setup, `/dev/ttyUSB0` responded to `AT` and worked for PPP.
- The service uses `replacedefaultroute`, so PPP may become the default internet route.
- If you need LAN traffic to stay on Ethernet and only AWS/MQTT to use PPP, configure policy routing separately.
