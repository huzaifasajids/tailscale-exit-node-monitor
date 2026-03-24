#!/bin/bash
# ================================================
# Tailscale Exit Node Monitor for Ubuntu
# - Uses your specific exit node if it's online
# - Falls back to normal internet if it's down
# ================================================

# ================== CONFIGURATION ==================
# CHANGE THIS to your exit node's Tailscale name (or 100.x.x.x IP)
EXIT_NODE="YOUR-EXIT-NODE"   # e.g. "home-server" or "100.64.12.34"

# Optional: allow LAN access while using exit node (uncomment if you need it)
LAN_ACCESS="--exit-node-allow-lan-access"

# Timeout for ping test (seconds)
PING_TIMEOUT=3
# ===================================================

# Check if Tailscale is running
if ! timeout 5 tailscale status >/dev/null 2>&1; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') - Tailscale is not running. Skipping."
    exit 1
fi

# Test if the exit node is reachable
if timeout "$PING_TIMEOUT" tailscale ping -c 1 --timeout="${PING_TIMEOUT}s" "$EXIT_NODE" >/dev/null 2>&1; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') - Exit node '$EXIT_NODE' is AVAILABLE → Enabling"
    sudo tailscale set --exit-node="$EXIT_NODE" ${LAN_ACCESS:-}
else
    echo "$(date '+%Y-%m-%d %H:%M:%S') - Exit node '$EXIT_NODE' is OFFLINE → Disabling (normal internet)"
    sudo tailscale set --exit-node=
fi
