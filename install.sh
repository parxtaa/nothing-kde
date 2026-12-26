#!/usr/bin/env bash
# Nothing-style theme for KDE Plasma 6 on Fedora. Run as your normal user, not root.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"; DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
ND="$DATA/nothing-desktop"
YAMIS_COMMIT=7f963ebde1005816085b9c9d1b5c9817b0a43616
YES=0 LOGIN=ask APPS=ask BROWSERS=ask LAYOUT=ask WALL=waves CITY="" PACKAGES=1

usage() { cat <<'USAGE'
Usage: ./install.sh [options]
  --city NAME        city for the weather widget (looked up with Open-Meteo)
  --wallpaper NAME   waves (default) or dots
  --apps/--no-apps           install and theme VS Code and Telegram
  --browsers/--no-browsers   theme Firefox and Brave, if installed
  --login/--no-login         theme the login screen (Plasma Login Manager only)
  --layout/--no-layout       replace your panels with the top bar, dock and widgets
  --no-packages      do not install any packages
  -y, --yes          say yes to every question
  -h, --help         show this help
USAGE
}
while [ $# -gt 0 ]; do case "$1" in
  --city) CITY="${2:?--city needs a name}"; shift;;
  --wallpaper) WALL="${2:?--wallpaper needs a name}"; shift;;
  --apps) APPS=1;; --no-apps) APPS=0;; --browsers) BROWSERS=1;; --no-browsers) BROWSERS=0;;
  --login) LOGIN=1;; --no-login) LOGIN=0;; --layout) LAYOUT=1;; --no-layout) LAYOUT=0;;
  --no-packages) PACKAGES=0;; -y|--yes) YES=1;; -h|--help) usage; exit 0;;
  *) echo "Unknown option: $1"; usage; exit 1;;
esac; shift; done

step() { printf '\n\033[1;31m●\033[0m \033[1m%s\033[0m\n' "$*"; }
note() { printf '  %s\n' "$*"; }
ask() { local a; [ $YES = 1 ] && return 0; [ -t 0 ] || return 1; read -rp "  $1 [y/N] " a; [[ "$a" == [yY]* ]]; }
decide() { local -n ref=$1; if [ "$ref" = ask ]; then if ask "$2"; then ref=1; else ref=0; fi; fi; }
kw() { kwriteconfig6 "$@"; }
shell_js() { qdbus-qt6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$1"; }
restart_shell() { systemctl --user restart plasma-plasmashell; sleep 5; }

# ---- checks
[ "$(id -u)" != 0 ] || { echo "Run this as your normal user. It asks for your password when it needs it."; exit 1; }
[ -f "$HERE/assets/$WALL.png" ] || WALL="$WALL-4k"
[ -f "$HERE/assets/$WALL.png" ] || { echo "Unknown wallpaper. Use waves or dots."; exit 1; }
. /etc/os-release
[ "${ID:-}" = fedora ] || { echo "This script is made for Fedora."; exit 1; }
command -v plasmashell >/dev/null && [[ "$(plasmashell --version 2>/dev/null)" == *" 6."* ]] || { echo "KDE Plasma 6 is required."; exit 1; }

step "What would you like?"
decide LAYOUT "Replace your current panels with the top bar, dock and widgets?"
decide BROWSERS "Theme Firefox and Brave (if installed)?"
decide APPS "Install and theme VS Code and Telegram?"
decide LOGIN "Theme the login screen?"
if [ $LAYOUT = 1 ] && [ -z "$CITY" ] && [ $YES = 0 ] && [ -t 0 ]; then read -rp "  City for the weather widget (blank to set it later): " CITY; fi

# ---- backup, only the first time so it always holds your original desktop
step "Backing up your settings"
if compgen -G "$ND/backup-*/paths.txt" >/dev/null; then note "Keeping the existing backup in $ND"; else
  BK="$ND/backup-$(date +%Y%m%d-%H%M%S)"; mkdir -p "$BK/files"; : > "$BK/absent.txt"
  printf '%s\n' kdeglobals kdedefaults plasmarc plasmashellrc plasma-org.kde.plasma.desktop-appletsrc kwinrc kcminputrc kscreenlockerrc \
    darklyrc gtk-3.0 gtk-4.0 gtkrc gtkrc-2.0 xsettingsd kitty | sed 's|^|.config/|' > "$BK/paths.new"; echo .gtkrc-2.0 >> "$BK/paths.new"
  while read -r p; do if [ -e "$HOME/$p" ]; then (cd "$HOME" && cp -a --parents "$p" "$BK/files/"); else echo "$p" >> "$BK/absent.txt"; fi; done < "$BK/paths.new"
  mv "$BK/paths.new" "$BK/paths.txt"   # last, so an interrupted backup is never mistaken for a finished one
  note "Saved to $BK"
fi

# ---- packages
if [ $PACKAGES = 1 ]; then
  step "Installing packages (needs your password)"
  if ! rpm -q darkly >/dev/null 2>&1 && ! dnf -q repolist --enabled 2>/dev/null | grep -q '^terra '; then
    note "The Darkly window style comes from Terra, a third-party Fedora repo (terra.fyralabs.com)."
    if ask "Add the Terra repo?"; then
      # shellcheck disable=SC2016  # dnf expands $releasever itself
      sudo dnf install -y --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release
    fi
  fi
  sudo dnf install -y kitty jetbrains-mono-fonts rsms-inter-fonts python3 curl tar
  sudo dnf install -y --setopt=install_weak_deps=False darkly || note "Darkly is not available, so KDE's Breeze style will be used."
fi
DARKLY=0; [ -d "${DARKLY_DIR:=/usr/share/plasma/desktoptheme/darkly}" ] && DARKLY=1

# ---- files
step "Copying fonts, colors, icons and wallpapers"
mkdir -p "$ND/browser-backup" "$DATA"/{fonts/doto,color-schemes,icons,plasma/desktoptheme} "$CFG"
cp "$HERE"/assets/doto/* "$DATA/fonts/doto/"; fc-cache -f "$DATA/fonts"
cp "$HERE/assets/NothingDark.colors" "$DATA/color-schemes/"
cp "$HERE/assets/dots.png" "$ND/wallpaper.png"; cp "$HERE/assets/waves-4k.png" "$HERE/assets/launcher.svg" "$ND/"
if [ ! -f "$DATA/icons/NothingMono/index.theme" ]; then
  note "Downloading the YAMIS icon set..."
  T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
  curl -fsSL --retry 2 -o "$T/yamis.tar.gz" "https://bitbucket.org/dirn-typo/yet-another-monochrome-icon-set/get/$YAMIS_COMMIT.tar.gz"
  mkdir "$T/src"; tar -xzf "$T/yamis.tar.gz" -C "$T/src" --strip-components=1 --no-same-owner
  sed -i -e 's/^Name=.*/Name=Nothing Mono (YAMIS)/' -e 's/^Inherits=.*/Inherits=breeze-dark,hicolor/' "$T/src/index.theme"
  for n in brave-origin com.brave.Origin; do [ -e "$T/src/apps/scalable/$n.svg" ] || cp "$T/src/apps/scalable/brave.svg" "$T/src/apps/scalable/$n.svg"; done
  rm -rf "$DATA/icons/NothingMono"; cp -r "$T/src" "$DATA/icons/NothingMono"
fi
[ $DARKLY = 0 ] || python3 -I "$HERE/lib/theme.py" plasma "$DARKLY_DIR" "$DATA/plasma/desktoptheme/nothing"

# ---- look
step "Applying colors, fonts and window style"
plasma-apply-colorscheme NothingDark
"${CHANGEICONS:-/usr/libexec/plasma-changeicons}" NothingMono
F='-1,5,400,0,0,0,0,0,0,0,0,0,0,1'
for k in font menuFont toolBarFont; do kw --notify --file kdeglobals --group General --key $k "Inter,10,$F"; done
kw --notify --file kdeglobals --group General --key smallestReadableFont "Inter,8,$F"
kw --notify --file kdeglobals --group General --key fixed "JetBrains Mono,10,$F"
kw --notify --file kdeglobals --group WM --key activeFont "Inter,10,-1,5,500,0,0,0,0,0,0,0,0,0,0,1"
if [ $DARKLY = 1 ]; then
  kw --notify --file kdeglobals --group KDE --key widgetStyle Darkly
  plasma-apply-desktoptheme nothing
  D=(--file kwinrc --group org.kde.kdecoration2)
  kw "${D[@]}" --key library org.kde.darkly; kw "${D[@]}" --key theme Darkly; kw "${D[@]}" --key BorderSize None
  kw "${D[@]}" --key BorderSizeAuto --type bool false; kw "${D[@]}" --key ButtonsOnLeft ""; kw "${D[@]}" --key ButtonsOnRight IAX
  kw --file darklyrc --group Common --key CornerRadius 12; kw --file darklyrc --group Common --key OutlineEnabled --type bool true
  kw --file darklyrc --group Common --key ShadowSize ShadowMedium
  kw --file darklyrc --group Windeco --key ButtonSize ButtonSmall; kw --file darklyrc --group Windeco --key TitleAlignment AlignCenterFullWidth
  kw --file darklyrc --group Windeco --key DrawTitleBarSeparator --type bool false
fi
qdbus-qt6 org.kde.KWin /KWin reconfigure || true

step "Setting up kitty as the default terminal"
mkdir -p "$CFG/kitty"; cp "$HERE/kitty/nothing-theme.conf" "$CFG/kitty/"
if [ ! -s "$CFG/kitty/kitty.conf" ]; then cp "$HERE/kitty/kitty.conf" "$CFG/kitty/kitty.conf"
elif ! grep -q '^include nothing-theme.conf' "$CFG/kitty/kitty.conf"; then printf '\ninclude nothing-theme.conf\n' >> "$CFG/kitty/kitty.conf"; note "Kept your kitty settings and added the theme."; fi
kw --file kdeglobals --group General --key TerminalApplication kitty; kw --file kdeglobals --group General --key TerminalService kitty.desktop
"$HERE/lib/terminal-shortcut.sh" kitty || note "Could not move Ctrl+Alt+T to kitty. You can set it in System Settings > Shortcuts."

# ---- widgets and layout
step "Installing widgets"
for w in "$HERE"/widgets/*/; do
  id="local.nothing.$(basename "$w")"
  if [ -d "$DATA/plasma/plasmoids/$id" ]; then kpackagetool6 -t Plasma/Applet -u "$w" >/dev/null; else kpackagetool6 -t Plasma/Applet -i "$w" >/dev/null; fi; note "$id"
done
IMG="$ND/waves-4k.png"; [ "$WALL" = dots ] && IMG="$ND/wallpaper.png"
restart_shell   # so it sees the new fonts and widgets
if [ $LAYOUT = 1 ]; then
  step "Building the top bar, dock and desktop"
  PLACE='["London","51.51","-0.13"]'; HAVE=0
  if [ -n "$CITY" ]; then PLACE="$(python3 -I "$HERE/lib/theme.py" place "$CITY")" && HAVE=1 || { note "Could not find that city. Right-click the weather widget to set it."; PLACE='["London","51.51","-0.13"]'; }; fi
  WEB="$(xdg-settings get default-web-browser 2>/dev/null || true)"; L=""
  for d in org.kde.dolphin.desktop "$WEB" kitty.desktop systemsettings.desktop org.kde.discover.desktop; do [ -z "$d" ] || L="$L\"applications:$d\","; done
  OUT="$(shell_js "$(sed -e "s|@ICON@|$ND/launcher.svg|" -e "s|@LAUNCHERS@|[${L%,}]|" "$HERE/lib/panels.js")")"; [ -z "$OUT" ] || note "$OUT"
  sleep 2   # let the old widgets go before placing new ones
  OUT="$(shell_js "var place = $PLACE, setPlace = $HAVE; $(cat "$HERE/lib/desktop.js")")"; [ -z "$OUT" ] || note "$OUT"
fi
plasma-apply-wallpaperimage "$IMG"
kw --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "file://$IMG"

# ---- apps
if [ $BROWSERS = 1 ]; then
  step "Theming browsers"
  ! command -v firefox >/dev/null || python3 -I "$HERE/lib/firefox.py" apply "$HERE/browsers" || true
  for b in Brave-Origin Brave-Browser; do
    [ ! -f "$CFG/BraveSoftware/$b/Default/Preferences" ] && continue
    s="$ND/browser-backup/brave-previous.json"; [ $b = Brave-Origin ] || s="$ND/browser-backup/brave-previous-$b.json"
    python3 -I "$HERE/lib/brave.py" apply "$CFG/BraveSoftware/$b" "$s" "$ND/wallpaper.png" || true
  done
fi
if [ $APPS = 1 ]; then
  step "Setting up VS Code and Telegram"
  if [ $PACKAGES = 1 ]; then
    if ! rpm -q code >/dev/null 2>&1; then sudo bash "$HERE/lib/add-vscode-repo.sh" && sudo dnf install -y code || note "VS Code was not installed."; fi
    rpm -q telegram-desktop >/dev/null 2>&1 || sudo dnf install -y telegram-desktop || note "Telegram needs the RPM Fusion repo: https://rpmfusion.org/Configuration"
  fi
  if command -v code >/dev/null; then
    python3 -I "$HERE/lib/theme.py" vsix "$HERE/vscode" "$ND/nothing-dark.vsix"
    code --install-extension "$ND/nothing-dark.vsix" --force >/dev/null 2>&1 || note "Could not add the VS Code theme."
    [ ! -f "$CFG/Code/User/settings.json" ] || [ -f "$ND/vscode-settings-before.json" ] || cp "$CFG/Code/User/settings.json" "$ND/vscode-settings-before.json"
    python3 -I "$HERE/lib/theme.py" vscode-settings "$CFG/Code/User/settings.json" || true
  fi
  cp "$HERE/telegram/Nothing.tdesktop-theme" "$ND/"
  note "Telegram: send $ND/Nothing.tdesktop-theme to your Saved Messages, click it, then Apply."
fi
if [ $LOGIN = 1 ]; then
  step "Theming the login screen (needs your password)"
  if [ -d /var/lib/plasmalogin ] && [ $DARKLY = 1 ]; then
    ST="$(mktemp -d)"; python3 -I "$HERE/lib/theme.py" login "$CFG/kdeglobals" "$ST/config"
    cp "$ND/wallpaper.png" "$HERE/assets/NothingDark.colors" "$HERE"/login/{90-nothing.conf,undo.sh} "$ST/"; cp -r "$DATA/icons/NothingMono" "$ST/"
    sudo bash "$HERE/login/install.sh" "$ST" || note "The login screen was not changed."; rm -rf "$ST"
  else note "Skipped: this needs Plasma Login Manager and Darkly."; fi
fi

step "Done"
note "Log out and back in to finish applying the fonts."
note "To go back to your old desktop, run ./uninstall.sh"
