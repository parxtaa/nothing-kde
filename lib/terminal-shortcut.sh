#!/usr/bin/env bash
# Gives Ctrl+Alt+T to kitty or konsole. Usage: terminal-shortcut.sh kitty|konsole
set -euo pipefail
g() { busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel "$@" >/dev/null; }
KEY=201326676   # Ctrl+Alt+T
K=(kitty.desktop _launch kitty kitty); O=(org.kde.konsole.desktop _launch Konsole Konsole)
if [ "$1" = kitty ]; then ON=("${K[@]}") OFF=("${O[@]}"); else ON=("${O[@]}") OFF=("${K[@]}"); fi
g setForeignShortcutKeys 'asa(ai)' 4 "${OFF[@]}" 0
g doRegister as 4 "${ON[@]}"
g setForeignShortcutKeys 'asa(ai)' 4 "${ON[@]}" 1 4 $KEY 0 0 0
