#!/usr/bin/env bash
# Apply the Wisteria palette to the Godot 4 editor.
# Safe to re-run. Godot must be closed: it rewrites editor settings on exit.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_SRC="$SCRIPT_DIR/text_editor_themes/wisteria.tet"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/godot"
THEME_DIR="$CONFIG_DIR/text_editor_themes"

if pgrep -x godot >/dev/null || pgrep -x godot4 >/dev/null; then
	echo "Close Godot first — editor settings are rewritten when it exits." >&2
	exit 1
fi

SETTINGS="$(find "$CONFIG_DIR" -maxdepth 1 -name 'editor_settings-4.*.tres' -printf '%p\n' 2>/dev/null | sort -V | tail -1)"
if [ -z "$SETTINGS" ]; then
	echo "No Godot 4 editor settings found in $CONFIG_DIR (open Godot once first)." >&2
	exit 1
fi

mkdir -p "$THEME_DIR"
ln -sfn "$THEME_SRC" "$THEME_DIR/wisteria.tet"

BACKUP="$SETTINGS.pre-wisteria"
if [ ! -e "$BACKUP" ]; then
	cp -a "$SETTINGS" "$BACKUP"
	echo "Backed up settings to $BACKUP"
fi

python3 - "$SETTINGS" <<'PY'
import re
import sys

path = sys.argv[1]
text = open(path).read()

values = {
    "interface/theme/color_preset": '"Custom"',
    "interface/theme/base_color": "Color(0.125490, 0.113725, 0.180392, 1)",
    "interface/theme/accent_color": "Color(0.615686, 0.486275, 0.847059, 1)",
    "interface/theme/contrast": "0.2",
    "interface/theme/custom_theme": '""',
    "text_editor/theme/color_theme": '"wisteria"',
}

for key, value in values.items():
    pattern = re.compile(r"^" + re.escape(key) + r" = .*$", re.MULTILINE)
    if pattern.search(text):
        text = pattern.sub(f"{key} = {value}", text, count=1)
    else:
        text = text.rstrip("\n") + f"\n{key} = {value}\n"

open(path, "w").write(text)
PY

echo "Applied Wisteria:"
echo "  settings: $SETTINGS"
echo "  syntax:   $THEME_DIR/wisteria.tet"
echo "Revert with: $SCRIPT_DIR/revert.sh"
