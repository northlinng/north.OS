<p align="center"><img src="banner.svg" alt="Northling Arch — a custom desktop environment for Arch Linux" width="100%"></p>

<p align="center">
  <img src="https://img.shields.io/badge/Arch%20Linux-supported-8686fe?style=flat-square&logo=archlinux&logoColor=white" alt="Arch Linux">
  <img src="https://img.shields.io/badge/Hyprland-desktop-ae86fe?style=flat-square" alt="Hyprland">
  <img src="https://img.shields.io/badge/QML-shell-86aefe?style=flat-square" alt="QML">
  <img src="https://img.shields.io/badge/status-alpha-8686fe?style=flat-square" alt="Alpha">
</p>

# Northling Arch

A custom Arch Linux + Hyprland desktop environment built around a unified QML shell instead of a collection of separate panels and menus.

**Version:** 0.4.0-alpha.2

> **Alpha status:** this release has not yet been run on a physical Arch Linux + Hyprland installation. The shell has been checked on a virtual display. The previous version is available in the [old branch](../../tree/old).

![Northling Arch desktop](docs/desktop.jpg)

## Desktop widgets

| Widget | What it does |
|---|---|
| Clock | Time, date and how much of the day has passed |
| Weather | Current conditions and the next few hours |
| Session | Time since login and the apps you used most |
| System | CPU, memory, GPU, disk and network |
| Quotes | Quotes from real people; click for the next one, add your own in ~/.config/northling/quotes.json |
| Sandbox | Falling sand, water and stone |
| Reminders | "15m tea", "18:30 call" or a plain note |
| Bubble wrap | It pops |

**Right-click an empty spot** to toggle widgets, change the wallpaper or the skin; the cross on a card hides it. Drag a widget by its header. The left column holds clock, session, system and reminders; quotes, sandbox and bubble wrap sit bottom right. Bubble wrap is off by default.

App time is counted from the active window (three idle minutes are not counted), stays on your computer and resets at logout. Weather locates your city by IP; set services.weatherLocation in shell.json to override. The widget interface is in Russian.

![Northling Arch desktop skins](docs/skins.jpg)

## Desktop skins

| Skin | Desktop scene | Pointer interaction | Typeface |
|---|---|---|---|
| **Classic** | "Morning Glory" (day) and "Sleepy Snep" (night) artwork with bubbles | Bubbles dodge the pointer; clicking pops them into hearts | Nunito |
| **Space** | Parallax stars and a planet | Clicking launches a comet | Unbounded + Nunito |
| **Sea** | Waves, a small ship and time-aware sky | Water follows the pointer; clicking creates ripples | Comfortaa |
| **Minimal** | Solid background and a soft light spot | The light follows the pointer; colors are configurable | Rubik |
| **Art** | Paper sheet and paper planes | Draw with the pointer; clicking adds a paint spot | Caveat + Nunito |

Each skin changes the palette, typefaces, corner radius, spring behavior and window borders.

Press **Super+I** for settings, **Super+W** for wallpapers, **Super+B** for the big player, **Super+Tab** for the workspace overview and **Super+/** for the shortcut cheat sheet. Switch skins with **Super+T**, **Super+R → >skin**, or northling skin sea. Animated backgrounds pause while windows are open.

## Roadmap

What is done and what comes next, in plain words: [docs/ROADMAP.md](docs/ROADMAP.md) (Russian).

## Components

- **Northling Shell** (shell/): a fork of [caelestia-shell](https://github.com/caelestia-dots/shell) 2.5.0. It provides the panel, launcher, dashboard, notifications, wallpapers and lock screen. Northling-specific modules are in shell/modules/northling/.
- **Bottom panel** (layout inspired by [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland)): the lavender "n." menu button on the left; CPU/memory rings, now playing, numbered workspaces, clock and quick toggles in the center; tray and status on the right.
- **Launcher:** >pkg searches repositories and AUR, >clip opens clipboard history, >skin selects skins and >calc opens the calculator.
- **Motion:** panels use spring animations; windows gently wobble while being dragged.

## Installation

Run the installer from a TTY (for example, press Ctrl+Alt+F3):

    git clone https://github.com/northlinng/nyarch
    cd nyarch
    bash install.sh --dry-run   # inspect the planned changes
    bash install.sh

The shell is built from source with paru -Bi; the first build may take some time. If the build fails, existing configuration files are left unchanged.

To update an existing installation, use a TTY and run:

    northling update --full

## Keyboard shortcuts

| Shortcut | Action |
|---|---|
| Super+R | Launcher |
| Super+T | Next skin |
| Super+V | Clipboard history |
| Super+A | Dashboard |
| Super+N | Notifications |
| Super+L | Lock screen |
| Super+Q / E / C | Terminal / Files / Close window |
| Super+G | Game mode |
| Print / Shift+Print | Screenshot area / full screen |
| Ctrl+Alt+Del | Session power menu |
| Ctrl+Super+Alt+R | Restart the shell |

## Configuration

    northling skin color primary '#8686fe'
    northling skin mode light
    northling skin motion jelly
    northling skin live off
    northling skin phrases off
    northling skin glass off          # no translucency
    northling skin wall auto          # artwork by time of day (or: next, morning, sleepy)

- **Custom skins:** copy a JSON file from skins/ to ~/.config/northling/skins/, change its id and colors, then run northling skin <id>.
- **Northling settings:** ~/.config/northling/northling.json.
- **Custom wallpapers:** choose one from the launcher with >wallpaper. Selecting a skin again restores its live scene.
- **Shell settings:** ~/.config/caelestia/shell.json.

## Commands

northling update [--full] · skin · pkg · doctor · diag · wallpaper · shell restart|rebuild|log · snapshot · sddm · boot · sound · gamemode

## Changelog

See [docs/CHANGELOG.en.md](docs/CHANGELOG.en.md) for the English release history.

## Rollback

Run bash uninstall.sh to restore the previous files from the backup. Backups are stored in ~/.local/share/northling/backups/.

## Licensing

- shell/ is licensed under [GPL-3.0](shell/LICENSE) (upstream caelestia-shell code).
- Fonts in assets/fonts/ are licensed under SIL OFL; license texts are included alongside them.
- The remaining project files are licensed under [MIT](LICENSE).
