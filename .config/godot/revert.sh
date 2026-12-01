#!/usr/bin/env bash
# Revert the Wisteria Godot editor theme.
#   ./revert.sh            restore the default editor colors in place
#   ./revert.sh --restore  restore the full pre-Wisteria settings backup
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/godot"
THEME_DIR="$CONFIG_DIR/text_editor_themes"

if pgrep -x godot >/dev/null || pgrep -x godot4 >/dev/null; then
	echo "Close Godot first — editor settings are rewritten when it exits." >&2
	exit 1
fi

SETTINGS="$(find "$CONFIG_DIR" -maxdepth 1 -name 'editor_settings-4.*.tres' -printf '%p\n' 2>/dev/null | sort -V | tail -1)"
if [ -z "$SETTINGS" ]; then
	echo "No Godot 4 editor settings found in $CONFIG_DIR." >&2
	exit 1
fi

if [ "${1:-}" = "--restore" ]; then
	BACKUP="$SETTINGS.pre-wisteria"
	if [ ! -e "$BACKUP" ]; then
		echo "No backup found at $BACKUP." >&2
		exit 1
	fi
	cp -a "$BACKUP" "$SETTINGS"
	echo "Restored $SETTINGS from $BACKUP"
else
	python3 - "$SETTINGS" <<'PY'
import re
import sys

path = sys.argv[1]
text = open(path).read()

values = {
    "interface/theme/color_preset": '"Default"',
    "interface/theme/base_color": "Color(0.161, 0.161, 0.161, 1)",
    "interface/theme/accent_color": "Color(0.337, 0.62, 1, 1)",
    "interface/theme/contrast": "0.3",
    "text_editor/theme/color_theme": '"Default"',
}

for key, value in values.items():
    pattern = re.compile(r"^" + re.escape(key) + r" = .*$", re.MULTILINE)
    if pattern.search(text):
        text = pattern.sub(f"{key} = {value}", text, count=1)
    else:
        text = text.rstrip("\n") + f"\n{key} = {value}\n"

open(path, "w").write(text)
PY
	echo "Restored default Godot editor colors."
fi

# Remove only our symlink; leave any other themes alone.
if [ -L "$THEME_DIR/wisteria.tet" ]; then
	rm "$THEME_DIR/wisteria.tet"
	echo "Removed $THEME_DIR/wisteria.tet"
fi

echo "The theme source remains at $SCRIPT_DIR/text_editor_themes/wisteria.tet."
