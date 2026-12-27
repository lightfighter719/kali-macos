#!/bin/bash

set -Eeuo pipefail

echo ""
echo "======================================"
echo "       KALI LINUX SHELL LAUNCHER"
echo "======================================"
echo ""

# Verify Apple Container CLI
if ! command -v container >/dev/null 2>&1; then
    echo "ERROR: Apple Container CLI not found."
    exit 1
fi

# Start container services
echo "[1/4] Starting container services..."
container system start

# Find existing containers
echo "[2/4] Locating Kali container..."

CONTAINER_ID=""

while IFS= read -r ID; do
    [ -z "$ID" ] && continue

    INFO=$(container inspect "$ID" 2>/dev/null || true)

    if echo "$INFO" | grep -qi kali; then
        CONTAINER_ID="$ID"
        break
    fi
done < <(container list --all --quiet)

if [ -z "$CONTAINER_ID" ]; then
    echo "ERROR: Kali container not found."
    echo ""
    container list --all
    exit 1
fi

# Start if stopped
echo "[3/4] Starting Kali container if necessary..."

STATE=$(container inspect "$CONTAINER_ID")

if ! echo "$STATE" | grep -qi running; then
    container start "$CONTAINER_ID"
fi

# Enter root shell
echo "[4/4] Entering Kali Linux..."
echo ""

exec container exec \
    --interactive \
    --tty \
    --user root \
    "$CONTAINER_ID" \
    /bin/bash
