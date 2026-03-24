#!/bin/bash
# ================================================
# Tailscale Exit Node Monitor for Ubuntu (v2)
# - Uses your specific exit node if it's online
# - Falls back to normal internet if it's down
# - Only runs 'tailscale set' when the state actually changes
# - Uses ping to check if your exit node is reachable
# ================================================

# ================== CONFIGURATION ==================
EXIT_NODE="YOUR-EXIT-NODE"   # ← CHANGE THIS (name or 100.x.x.x IP)

# Optional: allow LAN access while using exit node
# LAN_ACCESS="--exit-node-allow-lan-access"

PING_TIMEOUT=3
STATE_FILE="/var/lib/tailscale/exit-node-state"   # persists across reboots
# ===================================================

# Ensure state directory exists
mkdir -p "$(dirname "$STATE_FILE")"

# Get current actual exit node from Tailscale
CURRENT_EXIT_NODE=$(tailscale status --json | jq -r '.ExitNode.ID // empty' 2>/dev/null || echo "")

# Determine desired state: "enabled" or "disabled"
if timeout "$PING_TIMEOUT" tailscale ping -c 1 --timeout="${PING_TIMEOUT}s" "$EXIT_NODE" >/dev/null 2>&1; then
    DESIRED="enabled"
    DESIRED_CMD="--exit-node=$EXIT_NODE ${LAN_ACCESS:-}"
    DESIRED_DISPLAY="ENABLED ($EXIT_NODE)"
else
    DESIRED="disabled"
    DESIRED_CMD="--exit-node="
    DESIRED_DISPLAY="DISABLED (normal internet)"
fi

# Read last desired state
LAST_DESIRED=$(cat "$STATE_FILE" 2>/dev/null || echo "unknown")

echo "$(date '+%Y-%m-%d %H:%M:%S') - Exit node ping: ${DESIRED_DISPLAY} | Last state: $LAST_DESIRED"

# Only apply change if desired state is different from last time
if [[ "$DESIRED" != "$LAST_DESIRED" ]]; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') - State changed → Applying: $DESIRED_DISPLAY"
    sudo tailscale set $DESIRED_CMD
    echo "$DESIRED" > "$STATE_FILE"
else
    echo "$(date '+%Y-%m-%d %H:%M:%S') - No change in desired state → Skipping tailscale set"
fi
