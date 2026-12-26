#!/usr/bin/bash
set -eu
SRC=$1; R="${NOTHING_ROOT:-}"; B=$R/var/lib/nothing-login-backup; H=$R/var/lib/plasmalogin; C=$H/.config
[ -d "$H" ] || { echo "login manager home missing"; exit 1; }
if [ ! -f "$B/done" ]; then
  mkdir -p "$B"; chmod 700 "$B"
  for f in kdeglobals plasmarc; do if [ -e "$C/$f" ]; then cp -a "$C/$f" "$B/$f"; fi; done
  touch "$B/done"
fi
U=$R/usr/local; mkdir -p "$U/share/wallpapers" "$U/share/icons" "$U/share/color-schemes" "$U/sbin" "$R/etc/plasmalogin.conf.d"
install -m644 "$SRC/wallpaper.png" "$U/share/wallpapers/nothing-desktop.png"
install -m644 "$SRC/NothingDark.colors" "$U/share/color-schemes/NothingDark.colors"
mkdir -p "$U/share/icons/NothingMono"; cp -r --no-preserve=all "$SRC/NothingMono/." "$U/share/icons/NothingMono/"
chmod -R u=rwX,go=rX "$U/share/icons/NothingMono"
install -m755 "$SRC/undo.sh" "$U/sbin/nothing-login-undo"
if [ -z "$R" ]; then O=(-o plasmalogin -g plasmalogin); else O=(); fi
[ -d "$C" ] || install -d -m700 "${O[@]}" "$C"
for f in kdeglobals plasmarc; do install -m600 "${O[@]}" "$SRC/config/$f" "$C/$f"; done
install -m644 "$SRC/90-nothing.conf" "$R/etc/plasmalogin.conf.d/90-nothing.conf"
if [ -z "$R" ]; then restorecon -RF "$C" "$U/share/icons/NothingMono" "$U/share/wallpapers" "$U/share/color-schemes" "$U/sbin/nothing-login-undo" /etc/plasmalogin.conf.d; fi
echo "--- installed"; ls -laZ "$C" "$R/etc/plasmalogin.conf.d"
echo "--- greeter account can read:"
if [ -z "$R" ]; then for f in "$C/kdeglobals" "$C/plasmarc" "$U/share/wallpapers/nothing-desktop.png" "$U/share/icons/NothingMono/index.theme" /etc/plasmalogin.conf.d/90-nothing.conf; do runuser -u plasmalogin -- test -r "$f" && echo "ok $f" || echo "NOT READABLE $f"; done; fi
