#!/usr/bin/bash
# Puts the login screen back as it was before the Nothing theme.
set -eu
R="${NOTHING_ROOT:-}"; B=$R/var/lib/nothing-login-backup; C=$R/var/lib/plasmalogin/.config
[ -f "$B/done" ] || { echo "No login backup found"; exit 1; }
rm -f "$R/etc/plasmalogin.conf.d/90-nothing.conf"
for f in kdeglobals plasmarc; do
  if [ -e "$B/$f" ]; then cp -a "$B/$f" "$C/$f"; else rm -f "$C/$f"; fi
done
echo "Login screen restored."
