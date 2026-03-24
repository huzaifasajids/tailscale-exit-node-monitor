# Tailscale Exit Node Monitor

This script monitors if a specific Tailscale exit node is available and routes traffic through it if it is, otherwise it switches to normal internet.

## Setup

1. Copy the script to `/usr/local/bin/tailscale-exit-node-monitor.sh`
2. Make it executable: `chmod +x /usr/local/bin/tailscale-exit-node-monitor.sh`
3. Edit the script and change the `YOUR-EXIT-NODE` variable to your exit node's Tailscale name (or 100.x.x.x IP)
4. Copy the service and timer files to `/etc/systemd/system/`
5. Create the state file directory: `sudo mkdir -p /var/lib/tailscale`
6. Reload systemd: `sudo systemctl daemon-reload`
7. Enable the timer: `sudo systemctl enable --now tailscale-exit-node-monitor.timer`

## Verification

- Check the status: `systemctl status tailscale-exit-node-monitor.timer`
- Check the logs: `journalctl -u tailscale-exit-node-monitor.service -f`