#!/usr/bin/env bash

menu() {
    fuzzel --dmenu \
        --anchor top-right \
        --x-margin 10 \
        --y-margin 28 \
        --width 24 \
        --lines "$1" \
        --prompt "$2"
}

choice=$(printf "  Power Off\n  Restart\n  Restart into Windows" | menu 3 "Power > ")

[ -z "$choice" ] && exit 0

confirm=$(printf "  Cancel\n  Confirm %s" "$choice" | menu 2 "Are you sure? > ")

case "$confirm" in
    *"Power Off")
        systemctl poweroff
        ;;
    *"Restart into Windows")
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
    *"Restart")
        systemctl reboot
        ;;
    *)
        exit 0
        ;;
esac
