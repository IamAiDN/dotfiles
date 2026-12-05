#!/bin/sh
d="$HOME/.config/mangobar"
[ -n "$("$d/$1-battery.sh")" ] && printf '◇\n'
