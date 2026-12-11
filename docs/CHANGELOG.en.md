# north.OS Changelog

## 0.10.0-beta.3

- **neonexp is now a real app**: a standalone window (not an overlay). Drag and drop files out to other apps, in, onto folders, sidebar places and breadcrumbs.
- **Media player** (`caelestia shell media open <file>`): mp3/flac/ogg via mpv with cover art, lyrics, folder playlist; images with zoom and paging; video opens in an mpv window. From neonexp on Enter.
- **Three new apps** in the system style (standalone windows): **system monitor** (`Super+Ctrl+Esc`: CPU/RAM/disk, live per-process load, terminate/kill), **packages** (`Super+Ctrl+P`: repo and AUR search, installed, updates; install and remove run in a terminal) and **config editor** (`Super+Ctrl+C`: Hyprland, shell, kitty, zsh and more; auto-backup on save, rollback, apply).
- **Lyrics fixed**: browser titles ("Artist - Track (Official Video)") are cleaned, and when lrclib has no exact match a loose search runs.

## 0.10.0-beta.2: neonexp

- **neonexp** (Neo Northling Explorer): an own system-styled file manager on Super+E (Dolphin stays as fallback on Super+Shift+E). Breadcrumb path (click empty space or Ctrl+L to type one), places sidebar, grid and list views, search (just type), hidden files, copy/cut/paste, rename, new folder, move to trash, image previews. Spring animations throughout.
- Keys: arrows, Enter (open), Backspace/Alt+Left (up/back), Space (mark), Ctrl+C/X/V, Ctrl+A, F2, Del, Ctrl+N, Ctrl+H, Ctrl+F, Esc.
- The shell also opens folders through neonexp (`caelestia shell neonexp open <path>`).

## 0.10.0-beta.1: grid, light skins, calculator

- Desktop cards now arrange themselves in a gapless grid by default (right column: weather, a stretchy sandbox, quotes at the bottom; Pomodoro and pop-it in a second column). "Free placement" in the north.OS settings or the right-click menu brings dragging back.
- Space, Sea and Minimal have a light variant, Art has a dark one ("Light theme" switch in settings, `northling skin mode light|dark|toggle`). Classic has a single variant. The sea is always daytime in light mode.
- Sandbox: stretches to fit its card, new "seeds" material: on sand next to water they sprout, branch and bloom.
- Quotes: +18 (Gagarin, Bulgakov, Gorky, Chernomyrdin, Ranevskaya, Prutkov, proverbs and a bit of internet folklore).
- A system-styled calculator on Super+= (libqalculate, keyboard input, history).
- The SDDM login screen takes colours and font from the current skin: `northling sddm sync`.
- Session menu: a lavender cat instead of the GIF (rc.6).

Not in this build yet: file manager, configurable card sizes.

## 0.9.0-rc.6: update fix

- Updating never installed the new shell: a package built earlier was left next to the PKGBUILD and got reinstalled instead of rebuilding. Stale build output is now cleaned, and the fast update offers to rebuild the shell.
- After the repository rename and history cleanup, `northling update` switches to the new address and resyncs on its own.
- Session menu: the anime girl is replaced by a small lavender cat (breathes, blinks, wags its tail, hops on click).

## 0.9.0-rc.5: first test fixes

- The "n." logo is now centred in its tile. Active workspace: deep-violet pill with a white digit instead of black on lavender.
- Hardware card: percentages are smoothed, GPU no longer jumps every second.
- Removed the second (upstream) desktop clock. The bongo cat stays.
- Reminders: the input takes focus on click, Enter adds a note. The card no longer stretches to the bottom after being dragged.
- Weather: default city is Vilnius, changeable in Settings → north.OS → Weather.
- Russian: added a translation catalogue (732 strings: bar, lock screen, notifications, Nexus settings). Default language is ru.
- Lock screen: the clock no longer shifts depending on the digits.
- Nexus: the selected nav item no longer morphs into a capsule; constant geometry.
- About page is now north.OS, with credits.
- GitHub: the project is now north.OS, with new banners, README in two languages, docs (architecture, credits, contributing) and a cleaned-up history.

## 0.9.0-rc.4

- Removed the bubbles floating over the Classic artwork.
- New "Pomodoro" desktop card (idea from end-4/dots-hyprland): ring, 25/5/15 minute phases, notification at the end. Off by default, enable via right-click on the desktop.

## 0.9.0-rc.3: animation everywhere

- Shared `Stagger` helper: things appear one after another with a springy overshoot.
- Desktop cards slide in from the nearest screen edge, lift on hover, tilt toward the drag direction, cast a growing shadow and collapse on close.
- Hardware percentages roll up, the clock pulses on minute change, seconds tick with a bounce.
- Panel groups rise in sequence and spring under the cursor; the active workspace number bounces.
- Overview, cheat sheet, wallpaper picker and player cascade in; dragged overview windows tilt; the player cover breathes and an equalizer dances while music plays.

## 0.9.0-rc.2

- Readability fixes after a design/accessibility review of the screenshot: small card text is brighter and at least 12 px, denser card backing, brighter inactive workspace numbers, empty-reminders hint no longer clipped.

## 0.9.0-rc.1: first release candidate for live testing

Everything on the roadmap that can be written without a live machine is done: panel, desktop cards, 5 skins, workspace overview, cheat sheet, wallpaper picker, player, settings, terminal. Lock screen, session menu and volume/brightness indicators come from Caelestia and follow the skin.
Not verified on real Hyprland: the package build, windows in the overview, the player with music, blur, the lock screen. If something is broken, send `northling diag`.

## 0.5.0-alpha.2

- Settings window (Super+I, or right-click the desktop > Settings): Caelestia's Nexus (network, audio, Bluetooth, apps, wallpapers) plus our own "Northling" page: skins, glass, live scenes, cute phrases, motion, desktop cards, quick windows.
- Terminal: kitty colours are now generated from the skin and change with it live; transparency follows the glass toggle; cursor trail, roomier padding, round tabs, familiar shortcuts.

## 0.5.0-alpha.1

- Full-screen wallpaper picker (Super+W): thumbnails from ~/Pictures/Wallpapers, folder filter, random button.
- Big media player (Super+B or click the music in the panel): blurred cover backdrop, seek, volume, shuffle/repeat, player switcher.

## 0.4.0-alpha.5

- Workspace overview on Super+Tab or right-click on the panel workspaces: live window previews, drag windows to another workspace, click to jump, middle-click to close, 1-9 to switch.

## 0.4.0-alpha.4

- Removed the "Desktop / Desk 1" label; workspaces now show numbers. Panel spacing evened out (all buttons 40 px, edges 10 px).
- Full-screen keyboard shortcut cheat sheet on Super+/ (idea from end-4/dots-hyprland).

## 0.4.0-alpha.3

- Removed pinned-app icons from the panel (Super+R is enough); `northling skin dock` is gone.
- Workspaces are back to pretty dot pills: busy ones merge, the marker stretches like elastic.
- "n." menu button: a lavender tile with a transparent letter.
- Reminders stretch down to the screen bottom, with a hint when empty.
- Added docs/ROADMAP.md (Russian).

## 0.4.0-alpha.2

- Rebuilt the bottom panel in grouped pills: "n." menu button, focused window, CPU/memory rings, now playing, workspaces with app icons, quick toggles.
- New widget layout: left column with reminders under it, quotes and toys bottom right. Reminders are on by default.

## 0.4.0-alpha.1

- Added desktop widgets: clock, weather, session and top apps, system stats, quotes, sandbox, reminders and bubble wrap.
- Classic now uses the Morning Glory and Sleepy Snep artwork, switched by time of day.
- Added translucent, blurred panels.
- Fixed application icons: the shell now uses the Papirus theme.

## 0.3.0-alpha.2

- Moved the panel from the left side to the bottom.
- Audio, network and system-tray popups now open above the panel.
- Removed the separate dock; application launchers now live in the center of the panel.

## 0.3.0-alpha.1

- Added five skins: Classic, Space, Sea, Minimal and Art, each with an interactive live background.
- Added skin switching through northling skin, Super+T and the >skin launcher action.
- Added a spring-animated dock with icon magnification.
- Added launcher search and package installation from repositories and AUR through >pkg.
- Added clipboard history through >clip and custom launcher actions.
- Bundled Nunito, Comfortaa, Unbounded, Rubik and Caveat fonts.
- Fixed caelestia wallpaper failing with the Northling color scheme.
- Prevented the Caelestia CLI from recoloring GTK, Qt, terminal and other applications.

## 0.2.0-alpha.1

- Consolidated the desktop into a single shell based on caelestia-shell 2.5.0, packaged as northling-shell.
- Removed the previous Waybar, Rofi, SwayNC, hyprlock, hypridle and GTK widget stack.
- Added spring animations and window wobble behavior.
- Preserved the previous desktop implementation in the old branch.

Earlier beta release notes are preserved in the original docs/CHANGELOG.md.
