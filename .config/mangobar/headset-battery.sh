#!/usr/bin/env bash

# Logitech headset battery for mangobar.
#
# solaar (HID++) is the primary source, with upower and bluetoothctl as
# fallbacks for non-Logitech / Bluetooth headsets.
#
# `solaar show` takes ~1.5s, and mangobar blocks the bar while a custom
# module's exec runs, so queries are cached and refreshed in the background.
# The bar only ever reads the cache, which is instant.

ICON="󰋋"
CACHE="${XDG_RUNTIME_DIR:-/tmp}/mangobar-headset-battery"
LOCK="${CACHE}.lock"
TTL=30 # seconds between background refreshes

query_solaar() {
    command -v solaar >/dev/null 2>&1 || return 1

    timeout 15 solaar show 2>/dev/null | awk '
        /^[^[:space:]]/ {
            name = tolower($0)
            in_headset = (name ~ /headset|headphone|earbud/)
        }
        in_headset && /^[[:space:]]+Battery:/ {
            line = $0
            sub(/.*Battery:[[:space:]]*/, "", line)
            sub(/%.*/, "", line)
            gsub(/[^0-9]/, "", line)
            if (line != "") { print line; exit }
        }
    '
}

query_upower() {
    command -v upower >/dev/null 2>&1 || return 1

    for dev in $(upower -e 2>/dev/null); do
        case "$dev" in *DisplayDevice) continue ;; esac

        info=$(upower -i "$dev" 2>/dev/null) || continue
        model=$(printf '%s\n' "$info" | sed -n 's/^[[:space:]]*model:[[:space:]]*//p' | head -n1)
        native=$(printf '%s\n' "$info" | sed -n 's/^[[:space:]]*native-path:[[:space:]]*//p' | head -n1)

        printf '%s %s\n' "$model" "$native" | grep -qiE 'headset|headphone|bluez' || continue

        pct=$(printf '%s\n' "$info" | awk -F: '/percentage:/ {gsub(/[^0-9]/, "", $2); print $2; exit}')
        [[ -n "$pct" ]] && { printf '%s\n' "$pct"; return 0; }
    done
    return 1
}

query_bluetoothctl() {
    command -v bluetoothctl >/dev/null 2>&1 || return 1

    while IFS= read -r mac; do
        [[ -z "$mac" ]] && continue
        pct=$(bluetoothctl info "$mac" 2>/dev/null | awk -F'[()]' '/Battery Percentage:/ {gsub(/[^0-9]/, "", $2); print $2; exit}')
        [[ -n "$pct" ]] && { printf '%s\n' "$pct"; return 0; }
    done < <(bluetoothctl devices Connected 2>/dev/null | awk '{print $2}')
    return 1
}

query_all() {
    query_solaar || query_upower || query_bluetoothctl || true
}

# Refresh without holding the bar hostage: detached, output to /dev/null so
# mangobar sees EOF immediately, with flock so overlapping runs are skipped.
refresh_async() {
    (
        flock -n 9 || exit 0
        pct=$(query_all)
        printf '%s\n' "$pct" > "$CACHE.tmp" && mv "$CACHE.tmp" "$CACHE"
    ) 9>"$LOCK" >/dev/null 2>&1 &
}

# First run after login: populate synchronously so the pill shows immediately.
if [ ! -e "$CACHE" ]; then
    printf '%s\n' "$(query_all)" > "$CACHE"
fi

now=$(date +%s)
mtime=$(stat -c %Y "$CACHE" 2>/dev/null || echo 0)
if [ $((now - mtime)) -ge "$TTL" ]; then
    refresh_async
fi

pct=$(cat "$CACHE" 2>/dev/null)
[[ -z "$pct" ]] && exit 0
printf "%s %s%%\n" "$ICON" "$pct"
