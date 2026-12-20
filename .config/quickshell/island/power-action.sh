#!/usr/bin/env bash

# System actions behind the Quickshell island's power menu.
#   power-action.sh poweroff|reboot|windows
#
# Mirrors the behavior of the mangobar power menu (same confirmation flow is
# handled by the QML UI; this script only performs the action).

action="${1:-}"

case "$action" in
    poweroff)
        systemctl poweroff
        ;;
    reboot)
        systemctl reboot
        ;;
    windows)
        # Resolve the Windows entry by label instead of hardcoding a boot number,
        # since EFI boot numbers are reassigned by the firmware.
        bootnum=$(efibootmgr 2>/dev/null \
            | sed -n 's/^Boot\([0-9A-Fa-f]\{4\}\)\* Windows Boot Manager.*/\1/p' \
            | head -n1)
        if [ -z "$bootnum" ]; then
            notify-send "Power Menu" "No 'Windows Boot Manager' EFI entry found."
            exit 1
        fi

        # Prompts for password via fuzzel (--password); empty/Esc cancels before rebooting
        pw=$(printf "" | fuzzel --dmenu --password \
            --anchor top-right \
            --x-margin 10 \
            --y-margin 28 \
            --width 24 \
            --lines 0 \
            --prompt "Sudo password (Esc to cancel) > ")

        [ -z "$pw" ] && exit 0

        if printf '%s\n' "$pw" | sudo -S efibootmgr -n "$bootnum" >/dev/null 2>&1; then
            systemctl reboot
        else
            notify-send "Power Menu" "Couldn't set the Windows boot entry (wrong password or efibootmgr failed)."
        fi
        ;;
    *)
        printf 'usage: %s [poweroff|reboot|windows]\n' "$0" >&2
        exit 2
        ;;
esac
