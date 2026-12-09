#!/usr/bin/env bash
# Scrolling "now playing" ticker for mangobar's custom/media module.
#
# Revert:
#   cp ~/.config/mangobar/config.jsonc.before-media ~/.config/mangobar/config.jsonc
#   rm ~/.config/mangobar/media.sh
#
# Tuning:
#   WIDTH = characters shown inside the brackets
#   STEP  = characters the text advances per refresh (mangobar refreshes 1x/second)

WIDTH=28
STEP=2

STATE_DIR="${XDG_RUNTIME_DIR:-/tmp}/mangobar-media"
POS_FILE="$STATE_DIR/pos"
TRACK_FILE="$STATE_DIR/track"

mkdir -p "$STATE_DIR" 2>/dev/null

# MEDIA_TEXT is a debugging hook so you can preview without a player running.
track="${MEDIA_TEXT:-}"
if [ -z "$track" ]; then
    track="$(timeout 1 playerctl metadata --format '{{artist}} - {{title}}' 2>/dev/null)"
fi
track="${track//$'\n'/ }"
track="${track//$'\r'/ }"

# Nothing playing: print nothing (module hides) and reset the scroll state.
if [ -z "$track" ]; then
    rm -f "$POS_FILE" "$TRACK_FILE"
    exit 0
fi

len=${#track}

if [ "$len" -le "$WIDTH" ]; then
    # Fits: reset scrolling and center it inside the brackets, keeping a fixed
    # width so the bar never jumps between songs.
    rm -f "$POS_FILE" "$TRACK_FILE"
    left=$(( (WIDTH - len) / 2 ))
    right=$(( WIDTH - len - left ))
    out="$(printf '%*s' "$left" '')$track$(printf '%*s' "$right" '')"
else
    # Restart from the beginning whenever the track changes.
    if [ ! -f "$TRACK_FILE" ] || [ "$(cat "$TRACK_FILE" 2>/dev/null)" != "$track" ]; then
        pos=0
    else
        pos=$(cat "$POS_FILE" 2>/dev/null)
        case $pos in
            ''|*[!0-9]*) pos=0 ;;
        esac
    fi

    # Repeat the text so the window wraps seamlessly.
    gap="   "
    loop="$track$gap"
    loop="$loop$loop"
    out="${loop:$pos:$WIDTH}"
    pos=$(( (pos + STEP) % (len + ${#gap}) ))

    printf '%s' "$track" > "$TRACK_FILE"
    printf '%s' "$pos" > "$POS_FILE"
fi

# mangobar trims trailing ASCII spaces from exec output, so pad/gap with
# non-breaking spaces to keep the module a fixed width.
printf '%s' "${out// /$'\u00a0'}"
