#!/usr/bin/env bash

# Peripheral batteries for mangobar.
#
#   devices.sh status   icons only when collapsed, icons + charge when expanded
#   devices.sh toggle   flip between those two views (bound to on-click)
#
# Controller: the kernel hid-playstation driver exposes the charge under
# /sys/class/power_supply/ps-controller-battery-<mac>/ (instant read), with
# upower as the fallback.
#
# Headset: solaar (HID++) first, then upower, then bluetoothctl. `solaar show`
# takes ~1.5s and mangobar blocks the bar while a custom module's exec runs, so
# the result is cached and refreshed in the background; the bar only reads the
# cache. Clicking the pill switches the bar to numbers for a few seconds.

ICON_CONTROLLER="󰊴"
ICON_HEADSET="󰋋"

STATE_DIR="${XDG_RUNTIME_DIR:-/tmp}/mangobar-devices"
HEADSET_CACHE="$STATE_DIR/headset"
HEADSET_LOCK="$STATE_DIR/headset.lock"
EXPANDED="$STATE_DIR/expanded"

TTL=30 # seconds between headset cache refreshes
BAR_SIGNAL=5 # mangobar's "signal" for custom/devices (SIGRTMIN+5)

mkdir -p "$STATE_DIR" 2>/dev/null

# --- Controller -------------------------------------------------------------

controller_sysfs() {
    local f
    for f in /sys/class/power_supply/ps-controller-battery-*/capacity; do
        [[ -r "$f" ]] || continue
        cat "$f"
        return 0
    done
    return 1
}

controller_upower() {
    command -v upower >/dev/null 2>&1 || return 1

    local dev info model native pct
    for dev in $(upower -e 2>/dev/null); do
        case "$dev" in *DisplayDevice) continue ;; esac

        info=$(upower -i "$dev" 2>/dev/null) || continue
        model=$(printf '%s\n' "$info" | sed -n 's/^[[:space:]]*model:[[:space:]]*//p' | head -n1)
        native=$(printf '%s\n' "$info" | sed -n 's/^[[:space:]]*native-path:[[:space:]]*//p' | head -n1)

        printf '%s %s\n' "$model" "$native" | grep -qiE 'ps-controller|wireless controller' || continue

        pct=$(printf '%s\n' "$info" | awk -F: '/percentage:/ {gsub(/[^0-9]/, "", $2); print $2; exit}')
        [[ -n "$pct" ]] && { printf '%s\n' "$pct"; return 0; }
    done
    return 1
}

controller_pct() {
    controller_sysfs || controller_upower || true
}

# --- Headset ----------------------------------------------------------------

headset_solaar() {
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

headset_upower() {
    command -v upower >/dev/null 2>&1 || return 1

    local dev info model native pct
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

headset_bluetoothctl() {
    command -v bluetoothctl >/dev/null 2>&1 || return 1

    local mac pct
    while IFS= read -r mac; do
        [[ -z "$mac" ]] && continue
        pct=$(bluetoothctl info "$mac" 2>/dev/null | awk -F'[()]' '/Battery Percentage:/ {gsub(/[^0-9]/, "", $2); print $2; exit}')
        [[ -n "$pct" ]] && { printf '%s\n' "$pct"; return 0; }
    done < <(bluetoothctl devices Connected 2>/dev/null | awk '{print $2}')
    return 1
}

headset_query() {
    headset_solaar || headset_upower || headset_bluetoothctl || true
}

# Refresh without holding the bar hostage: detached, output to /dev/null so
# mangobar sees EOF immediately, with flock so overlapping runs are skipped.
headset_refresh_async() {
    (
        flock -n 9 || exit 0
        pct=$(headset_query)
        printf '%s\n' "$pct" > "$HEADSET_CACHE.tmp" && mv "$HEADSET_CACHE.tmp" "$HEADSET_CACHE"
    ) 9>"$HEADSET_LOCK" >/dev/null 2>&1 &
}

headset_pct() {
    # First run after login: populate synchronously so the pill shows immediately.
    if [ ! -e "$HEADSET_CACHE" ]; then
        printf '%s\n' "$(headset_query)" > "$HEADSET_CACHE"
    fi

    local now mtime
    now=$(date +%s)
    mtime=$(stat -c %Y "$HEADSET_CACHE" 2>/dev/null || echo 0)
    if [ $((now - mtime)) -ge "$TTL" ]; then
        headset_refresh_async
    fi

    cat "$HEADSET_CACHE" 2>/dev/null
}

# --- Views ------------------------------------------------------------------

expanded() {
    [ "$(cat "$EXPANDED" 2>/dev/null)" = "1" ]
}

status() {
    local controller headset out=""
    controller=$(controller_pct)
    headset=$(headset_pct)

    if expanded; then
        [ -n "$controller" ] && out="$ICON_CONTROLLER $controller%"
        [ -n "$headset" ] && out="${out:+$out }$ICON_HEADSET $headset%"
    else
        [ -n "$controller" ] && out="$ICON_CONTROLLER"
        [ -n "$headset" ] && out="${out:+$out }$ICON_HEADSET"
    fi

    printf '%s' "$out"
}

toggle() {
    if expanded; then
        printf '0\n' > "$EXPANDED"
    else
        printf '1\n' > "$EXPANDED"
    fi

    # Force an immediate re-run instead of waiting for the interval to elapse.
    local pids
    pids=$(pidof mangobar 2>/dev/null) || return 0
    kill -s "RTMIN+$BAR_SIGNAL" $pids 2>/dev/null || true
}

case "${1:-status}" in
    status) status ;;
    toggle) toggle ;;
    *) printf 'usage: %s [status|toggle]\n' "$0" >&2; exit 2 ;;
esac
