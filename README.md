<p align="center"><img src="docs/banners/hero.png" alt="north.OS: an Arch Linux + Hyprland desktop with one QML shell" width="100%"></p>

<p align="center">
  <a href="README.ru.md">Русский</a> ·
  <a href="docs/ROADMAP.md">Roadmap</a> ·
  <a href="docs/CHANGELOG.en.md">Changelog</a> ·
  <a href="docs/ARCHITECTURE.md">Architecture</a> ·
  <a href="docs/CREDITS.md">Credits</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Arch%20Linux-supported-8686fe?style=flat-square&logo=archlinux&logoColor=white" alt="Arch Linux">
  <img src="https://img.shields.io/badge/Hyprland-0.57-ae86fe?style=flat-square" alt="Hyprland">
  <img src="https://img.shields.io/badge/shell-Quickshell%20%2F%20QML-86aefe?style=flat-square" alt="Quickshell / QML">
  <img src="https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2Fnorthlinng%2Fnorth.OS%2Fmain%2FVERSION&search=%5B%5E%5Cs%5D%2B&label=version&color=8686fe&style=flat-square" alt="Version">
  <img src="https://img.shields.io/badge/status-beta-ae86fe?style=flat-square" alt="Beta">
</p>

# north.OS

An Arch Linux + Hyprland desktop built around **one** QML shell instead of a pile of separate panels, menus and widgets. Everything (panel, launcher, dashboard, notifications, lock screen, settings, overview, player, wallpaper picker, desktop cards) lives in a single process, shares one palette and moves with the same spring animations.

> **Status:** beta. It has been tested on a real Arch + Hyprland machine and is moving towards 0.10.0. Expect rough edges; bug reports are welcome. The previous generation of the project (Waybar-based) is kept in the [`old`](../../tree/old) branch.

![north.OS desktop](docs/desktop.jpg)

## Highlights

- **One shell.** A fork of [caelestia-shell](https://github.com/caelestia-dots/shell) 2.5.0 with our own modules in `shell/modules/northling/`.
- **Five living skins.** Palette, fonts, corner radius, motion and window borders change together; each skin has its own animated desktop scene.
- **Animation everywhere.** Cascading entrances, springs, drag tilt and overshoot on panels, cards, overview, player and pickers.
- **Desktop cards.** Clock, session, hardware, reminders, quotes, weather, a falling-sand sandbox and an optional Pomodoro timer. Draggable, hideable, glass-backed.
- **Everyday tools.** Workspace overview with live windows, a big media player, a wallpaper picker, a shortcut cheat sheet and a settings app (Nexus) with a dedicated north.OS page.
- **Matching terminal.** kitty recolours itself with the skin.
- **Russian interface** out of the box (translation catalogue in `shell/plugin/src/Caelestia/I18n/trs/ru.po`).

![Skins](docs/banners/skins.png)

| Skin | Scene | Pointer interaction | Typeface |
|---|---|---|---|
| **Classic** | "Morning Glory" (day) and "Sleepy Snep" (night) artwork | Clicking pops heart bubbles | Nunito |
| **Space** | Parallax stars and a planet | Clicking launches a comet | Unbounded + Nunito |
| **Sea** | Waves, a small ship, time-aware sky | Water follows the pointer | Comfortaa |
| **Minimal** | Solid background and a soft light spot | The light follows the pointer | Rubik |
| **Art** | Paper sheet and paper planes | Draw with the pointer | Caveat + Nunito |

## Installation

Run the installer from a TTY (for example Ctrl+Alt+F3):

    git clone https://github.com/northlinng/north.OS
    cd north.OS
    bash install.sh --dry-run   # inspect the planned changes first
    bash install.sh

The shell is built from source with `paru -Bi`; the first build takes a while. If the build fails, your existing configuration is left untouched. Everything replaced is backed up to `~/.local/share/northling/backups/`, and `bash uninstall.sh` restores it.

Update an existing installation from a TTY:

    northling update --full

## Keyboard shortcuts

| Shortcut | Action |
|---|---|
| Super+E | Files (neonexp; Super+Shift+E: Dolphin) |
| Super+R | Launcher (`>pkg`, `>clip`, `>skin`, `>calc` actions) |
| Super+I | Settings |
| Super+Tab | Workspace overview |
| Super+W | Wallpaper picker |
| Super+B | Big player |
| Super+/ | Shortcut cheat sheet |
| Super+T | Next skin |
| Super+V | Clipboard history |
| Super+A / Super+N | Dashboard / notifications |
| Super+L | Lock screen |
| Super+Q / E / C | Terminal / files / close window |
| Super+G | Game mode |
| Print / Shift+Print | Screenshot area / full screen |
| Ctrl+Alt+Del | Session menu |
| Ctrl+Super+Alt+R | Restart the shell |

## Configuration

    northling skin sea                  # switch skin
    northling skin color primary '#8686fe'
    northling skin mode light
    northling skin motion jelly
    northling skin live off             # static wallpaper instead of a live scene
    northling skin glass off            # no translucency
    northling skin wall auto            # artwork by time of day

- **Weather city:** Settings (Super+I) → north.OS → Weather, or `services.weatherLocation` in `shell.json`.
- **Custom skins:** copy a file from `skins/` to `~/.config/northling/skins/`, change its `id` and colours, run `northling skin <id>`. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md#skins).
- **Settings files:** `~/.config/northling/northling.json` (ours), `~/.config/caelestia/shell.json` (the shell).
- **Quotes:** add your own in `~/.config/northling/quotes.json`.

Other commands: `northling update [--full] · skin · pkg · doctor · diag · wallpaper · shell restart|rebuild|log · snapshot · sddm · boot · sound · gamemode`.

## Roadmap

0.10.0 is the next big update: grid/free card layout with auto-layout, light and dark variants for every skin, a complete Russian interface, SDDM theme, own apps (files, calculator) and more ideas from end-4/dots-hyprland. Details in [docs/ROADMAP.md](docs/ROADMAP.md) (Russian).

## Credits and licensing

north.OS stands on the shoulders of open source: [caelestia-shell](https://github.com/caelestia-dots/shell) (soramanew), [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (ideas and inspiration), [Hyprland](https://hyprland.org), [Quickshell](https://quickshell.org). Full list in [docs/CREDITS.md](docs/CREDITS.md).

- `shell/` is licensed under [GPL-3.0](shell/LICENSE) (upstream caelestia-shell code and our additions to it).
- Fonts in `assets/fonts/` are under SIL OFL; licence texts sit alongside them.
- Everything else is [MIT](LICENSE).
