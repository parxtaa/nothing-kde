# Nothing-style KDE

A minimal black, white and red theme for **KDE Plasma 6 on Fedora**, inspired by Nothing OS: dot-matrix clocks, monochrome icons, a slim top bar, a floating dock and matching apps.

![Desktop with dot-matrix clock, weather, battery, system stats and music widgets, a slim top bar and a dock](assets/screenshot.png)

![VS Code, Dolphin and kitty in the matching black, white and red theme](assets/screenshot-apps.png)

> Unofficial fan project. Not affiliated with or endorsed by Nothing Technology Limited or KDE.

## Install

```bash
git clone https://github.com/parxtaa/nothing-kde.git
cd nothing-kde
./install.sh
```

The script asks before each optional part, and asks for your password only for packages and the login screen. Your settings are backed up first. For example, to skip the questions:

```bash
./install.sh --yes --city "Tokyo" --no-login
```

Run `./install.sh --help` for all options. Log out and back in afterwards.

## What you get

| Part | Details |
|---|---|
| Desktop | Colors, monochrome icons, Inter font, rounded windows (Darkly), wallpaper, lock screen |
| Layout | Top bar with compact clock and calendar, floating dock |
| Widgets | Clock, weather, battery, system stats, music player, peek at desktop |
| Terminal | kitty with JetBrains Mono, set as default (Ctrl+Alt+T) |
| Browsers | Firefox (toolbar and a clean new tab page), Brave |
| Apps | VS Code theme, Telegram theme |
| Login screen | Plasma Login Manager only |

## Good to know

- **Your panels are replaced** if you say yes to the layout. They come back when you uninstall.
- **Widget positions** suit a 1920×1080 screen or larger. Press and hold a widget to move it.
- **Weather** comes from [Open-Meteo](https://open-meteo.com), which receives your city's approximate coordinates and your IP address. Right-click the widget to change the city.
- **Terra:** Darkly comes from the third-party [Terra](https://terra.fyralabs.com) repo. The script asks before adding it.
- **Close Firefox and Brave** when you run the script, or they are skipped.
- **Telegram:** send `~/.local/share/nothing-desktop/Nothing.tdesktop-theme` to your Saved Messages, click it, then choose Apply.
- **Music widget:** click the song title to open the app that is playing. To jump to the exact browser tab, add KDE's Plasma Integration browser extension.

## Uninstall

```bash
./uninstall.sh
```

This restores the desktop you had before the first install, plus the browsers and login screen. Packages, fonts, icons and the VS Code and Telegram themes stay installed.

## Credits and licenses

The scripts, widgets, color scheme and VS Code theme are under the [MIT License](LICENSE). Other parts keep their own licenses:

- [Doto](https://github.com/google/fonts/tree/main/ofl/doto) font: SIL Open Font License, included in `assets/doto`
- Telegram theme: based on the night theme from [Telegram Desktop](https://github.com/telegramdesktop/tdesktop), GPL-3.0 with OpenSSL exception
- [YAMIS](https://bitbucket.org/dirn-typo/yet-another-monochrome-icon-set) icons by dirn: GPL-3.0, downloaded during install
- [Darkly](https://github.com/Bali10050/Darkly): installed as a package; its Plasma theme is adjusted on your computer
