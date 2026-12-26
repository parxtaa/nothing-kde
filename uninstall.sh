#!/usr/bin/env bash
# Puts back the desktop saved by install.sh. Installed packages are left alone.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"; DATA="${XDG_DATA_HOME:-$HOME/.local/share}"; ND="$DATA/nothing-desktop"
[ "$(id -u)" != 0 ] || { echo "Run this as your normal user."; exit 1; }
BK=""; for b in "$ND"/backup-*/; do [ -f "$b/paths.txt" ] && { BK="${b%/}"; break; }; done   # the oldest one is your original
[ -n "$BK" ] || { echo "No backup found in $ND"; exit 1; }
if [ "${1:-}" != --yes ] && [ "${1:-}" != -y ]; then
  read -rp "Restore the desktop from $(basename "$BK")? Your current settings are set aside, not deleted. [y/N] " a; [[ "$a" == [yY]* ]] || exit 0
fi
OLD="$ND/replaced-$(date +%Y%m%d-%H%M%S)"; mkdir -p "$OLD"
systemctl --user stop plasma-plasmashell || true   # it rewrites its settings on exit, so stop it first
(cd "$HOME"; while read -r p; do
  if [ -e "$p" ]; then mkdir -p "$OLD/$(dirname "$p")"; mv "$p" "$OLD/$p"; fi
  if [ -e "$BK/files/$p" ]; then mkdir -p "$(dirname "$p")"; cp -a "$BK/files/$p" "$p"; fi
done < "$BK/paths.txt")
[ ! -s "$BK/gnome-interface.dconf" ] || dconf load /org/gnome/desktop/interface/ < "$BK/gnome-interface.dconf" || true
systemctl --user start plasma-plasmashell || true
qdbus-qt6 org.kde.KWin /KWin reconfigure || true
[ "$(kreadconfig6 --file kdeglobals --group General --key TerminalApplication)" = kitty ] || "$HERE/lib/terminal-shortcut.sh" konsole || true
python3 -I "$HERE/lib/firefox.py" undo "$HERE/browsers" || true
for b in Brave-Origin Brave-Browser; do
  s="$ND/browser-backup/brave-previous.json"; [ $b = Brave-Origin ] || s="$ND/browser-backup/brave-previous-$b.json"
  [ ! -f "$s" ] || python3 -I "$HERE/lib/brave.py" undo "$CFG/BraveSoftware/$b" "$s" || true
done
[ ! -f "$ND/vscode-settings-before.json" ] || cp "$ND/vscode-settings-before.json" "$CFG/Code/User/settings.json"
if [ -x /usr/local/sbin/nothing-login-undo ]; then echo "Restoring the login screen (needs your password)"; sudo /usr/local/sbin/nothing-login-undo || true; fi
echo "Restored. Log out and back in to finish. Your previous settings are in $OLD"
