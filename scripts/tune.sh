#!/bin/sh -e
# One-shot host tuning for maximum xmrig RandomX performance.
# Must be run as root before starting the miner. Re-run after each reboot.

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)

[ "$(id -u)" -eq 0 ] || { echo "Error: run as root (sudo $0)"; exit 1; }

echo "[1/4] Allocating 1GB hugepages..."
"$SCRIPT_DIR/enable_1gb_pages.sh"

echo "[2/4] Applying CPU MSR tweaks (RandomX boost)..."
"$SCRIPT_DIR/randomx_boost.sh"

echo "[3/4] Setting CPU frequency governor to performance..."
for gov in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
    [ -w "$gov" ] && echo performance > "$gov" || true
done

echo "[4/4] Disabling deep C-states (reduces wake latency)..."
for state in /sys/devices/system/cpu/cpu*/cpuidle/state*/disable; do
    # Skip state0 (the idle state that must remain enabled)
    case "$state" in *state0/*) continue ;; esac
    [ -w "$state" ] && echo 1 > "$state" || true
done

echo ""
echo "Done. Launch xmrig now:"
echo "  sudo ./xmrig -c config.json"
