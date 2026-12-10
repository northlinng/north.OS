# Architecture

How north.OS is put together. For installation and usage see the [README](../README.md).

## Layout

| Path | What lives there |
|---|---|
| `shell/` | The QML shell: a vendored fork of caelestia-shell 2.5.0 (GPL-3.0). Upstream files are kept as close to stock as possible. |
| `shell/modules/northling/` | Our own modules: bar, desktop widgets and cards, live scenes, overview, player, wallpaper picker, cheat sheet. |
| `shell/modules/nexus/pages/northling/` | The north.OS page in the settings app. |
| `shell/plugin/src/Caelestia/I18n/trs/` | Translation catalogues (`ru.po`). |
| `skins/` | Skin definitions (JSON). |
| `scripts/bin/` | The `northling` command line tools (`northling-skin`, `-wallpaper`, `-pkg`, `-snapshot`, …). |
| `dotfiles/` | Hyprland (Lua), kitty, zsh, GTK/Qt, fastfetch, VS Code configs. |
| `installer/`, `install.sh`, `update.sh`, `uninstall.sh` | Modular installer with backups and a dry-run mode. |
| `packages/` | Package lists and the `northling-shell` PKGBUILD (builds from `shell/`). |
| `tests/` | Mock tests for the installer and tools (`bash tests/run-mock-tests.sh`). |
| `docs/` | Changelogs, roadmap, banners (`docs/banners/build.py` re-renders them). |

## Skins

A skin is a JSON file:

    {
      "id": "space", "order": 2,
      "title": "Space", "tagline": "stars, a planet and comets on click", "icon": "rocket_launch",
      "scene": "space", "mode": "dark", "motion": "soft",
      "font": "Nunito", "headingFont": "Unbounded", "rounding": 1.1,
      "colors": { "background": "#070a1a", "text": "#e6ecff", "primary": "#9fb4ff", "secondary": "#6fe3e6", "tertiary": "#ffb48f" }
    }

`northling skin <id>` (the Python tool `scripts/bin/northling-skin`) applies it by writing:

- the shell colour scheme and `~/.config/caelestia/shell.json` (transparency, fonts, rounding, language, weather city defaults);
- `~/.config/northling/northling.json` (current skin, motion, glass, live scene flags);
- `~/.config/northling/hypr-skin.lua` (window borders, animation curves, shadows);
- `~/.config/northling/kitty-theme.conf` (terminal palette, then kitty is signalled to reload);
- the wallpaper.

The live desktop scene is drawn only when the current wallpaper is named `northling-*`; picking another wallpaper switches to it as a plain background.

## Shell modules

- **Overlays** (cheat sheet, overview, wallpaper picker, player) are separate layer-shell windows with their own IPC targets: `caelestia shell <cheatsheet|overview|wallpapers|player> toggle`; settings open with `caelestia shell nexus open`.
- **Desktop cards** live in a window on the background layer. `Card.qml` provides the glass backing, entrance/close animation and dragging; each card is a small QML file, and `Store.qml` keeps the catalogue, positions and enabled state.
- **Animation helper:** `Stagger.qml` gives a 0→1 value with overshoot for cascading entrances.
- **Localisation:** strings go through `Tr.tr(...)`; catalogues are compiled from `.po` to `.mo` at build time (needs `gettext`).

## Conventions

- Keep upstream (caelestia) files untouched where possible; hook into them minimally.
- No component zoo: if something does what another component already does, the old one goes.
- Everything non-essential must be switchable off.
- Commit messages are short and say what changed for the user.
