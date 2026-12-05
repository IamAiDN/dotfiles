#!/usr/bin/env bash

# DualShock 4 battery for mangobar.
#
# The kernel hid-playstation driver exposes the charge at
# /sys/class/power_supply/ps-controller-battery-<mac>/, so the common case is a
# single instant file read. upower is the fallback for PlayStation pads that
# only surface through it. Unlike the headset there is no slow HID++ query to
# hide, so nothing is cached and no background refresh is needed.

ICON="󰊴"

query_sysfs() {
    local f
    for f in /sys/class/power_supply/ps-controller-battery-*/capacity; do
        [[ -r "$f" ]] || continue
        cat "$f"
        return 0
    done
    return 1
}

query_upower() {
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

pct=$(query_sysfs || query_upower) || exit 0
[[ -z "$pct" ]] && exit 0

printf '%s %s%%\n' "$ICON" "$pct"
