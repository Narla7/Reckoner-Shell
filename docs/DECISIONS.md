# Decisions

Append-only. One entry per deviation, conflict, substitution, or unverified claim.

## D1 — `improvements.txt` backlog is already implemented

Date: 2026-11-28
Status: verified

Commit `58fb236` ("emoji picker QML panel, keyboard nav, calendar sidebar, fav
reorder") implemented the backlog. Current evidence:

- System menu arrows/Enter: `quickshell/SystemMenu.qml:105-109`
- Calendar progress, arrows, today outline: `quickshell/Calendar.qml:25-35,149,258-259`
- Emoji left/right + `Ctrl+Shift+Up/Down`: `quickshell/EmojiPicker.qml:252-279`
- Launcher favourites reorder: `quickshell/Launcher.qml:250-270`
- Close animation disabled: `hypr/hyprland.lua:84-86`

Consequence: do not rebuild these. Only the calendar keybind comment and the emoji
wheel behaviour remain.

## D2 — Calendar keeps `mod+M`

Date: 2026-11-28
Status: decided

`improvements.txt` asked for `mod+C`, but `mod+C` is clipboard
(`hypr/hyprland.lua:135`) and calendar is already `mod+M` (`:137`). Keep `mod+M`,
fix the stale `mod+C` comment in `Calendar.qml`, and do not steal an existing bind.

## D3 — `neofetch` replaced by `fastfetch`

Date: 2026-11-28
Status: decided, verified

`pacman -Si neofetch` returns missing; it is not in the official repos.
`fastfetch` is available in `extra` and satisfies the intent. `hyfetch` exists if
the cow is required. This is a substitution, not a silent removal.

The logo is a checked-in ASCII file (`fastfetch/ascii.txt`, `logo.type: file`),
not an image backend: no chafa/kitty-graphics dependency, and it renders the same
in a tty, kitty, and over ssh. It is a truecolour half-block render of the user's
mascot (`scripts/render-fetch-mascot.py`), so the disc keeps the source colours
and the terminal background does not show through the logo. `--logo-type file`
passes embedded SGR escapes through. The GPU module is a hard-coded `custom` row
(`Integrated Graphics`) per user request; restore `"gpu"` for real detection.

## D4 — Two package manifests

Date: 2026-11-28
Status: decided

`packages/runtime.packages` is shared by `install.sh` and the ISO.
`packages/system.packages` is distro-only. `ly` must not be installed by the
dotfiles installer on an existing machine.

## D5 — Omarchy adapted, pinned

Date: 2026-11-28
Status: decided

Porting follows `.agents/skills/omarchy-port/references/omarchy-pin.md`
(`ff28eab82eaa655a11a03203c8e0fe5bc01e7de1`, MIT © David Heinemeier Hansson).
Every adapted file goes in `NOTICE`. The root Omarchy `install.sh` at this pin
references directories that do not exist in the tree; the tree is authoritative.

## D6 — Agent infra is gitignored

Date: 2026-11-28
Status: decided

`.agents/`, `.opencode/`, and `scripts/agents-link.sh` are local-only. The
recoverable map is committed at `docs/AGENT-INFRA.md`. Rebuild with
`scripts/agents-link.sh` if the links are lost; the skills themselves must be
restored from a backup if deleted.

## D7 — `ly` deferred to the distro installer

Date: 2026-11-28
Status: decided

`install.sh` provisions the shell on an existing Arch machine; creating users and
enabling a display manager is the distro installer's job (Phase 3). The runtime
manifest does not include `ly`.

## D8 — v0 scope frozen

Date: 2026-11-28
Status: decided

UEFI only, single disk, ext4, systemd-boot, one user, NetworkManager, `ly`, fish,
starship, Hyprland, Quickshell. No BIOS, LUKS, LVM, btrfs, RAID, offline install,
other compositors, or plymouth splash.

## D9 — The distro installer is one file: `making.sh`

Date: 2026-11-29
Status: decided

The earlier `installer/{helpers,phases}/` sketch is dropped for v0. `making.sh`
is a single interactive bash script: preflight, answers, partition, pacstrap,
chroot setup, clone, `install.sh`, systemd-boot, verify. No `archinstall`, no
Python orchestrator, no gum/jq dependency, no ISO profile yet. `install.sh`
stays the single entrypoint for dotfiles on an existing machine.

## D10 — Full-disk layout: Omarchy geometry, ext4 root

Date: 2026-11-29
Status: decided

`making.sh` uses the Omarchy full-disk geometry (1 MiB alignment, 2 GiB FAT32
ESP at `/boot`, remainder for root) but keeps D8's ext4 root. No btrfs
subvolumes, no LUKS, no swap partition, no swapfile, no zram in v0.
Bootloader is systemd-boot, not Omarchy's Limine. Sources: `omarchy-iso`
`8513a2c` (`configs/airootfs/root/configurator`), attribution in `NOTICE`.

## D11 — No optional applications, no application keybinds

Date: 2026-11-29
Status: decided

`zen-browser`, `nautilus`, `obsidian`, `spotify`, `zeditor` and `opencode` are
not installed by `making.sh` or `install.sh`; the user installs what they want.
Their `hyprland.lua` binds were removed so a fresh Reckoner install ships only
Quickshell IPC binds plus core window/workspace/media controls. `install.sh`
still warns when those apps are missing. A keybind-creator script is planned
for user-local app binds.

## D12 — `install.sh` runs in the target chroot, not the live root

Date: 2026-11-29
Status: decided

`making.sh` clones `https://github.com/Narla7/Reckoner-Shell.git` and runs
`install.sh` inside `arch-chroot` as the new user before the reboot. Running it
in the live shell would write to the ISO overlay and lose the desktop on
reboot. `install.sh` calls `sync.sh`; that is required, not optional, because
it is what installs the Quickshell/Hyprland config. On a fresh target there is
nothing to overwrite; on an existing machine `install.sh` backs up first.
`tzdata` was added to `packages/system.packages` because `base` does not pull
it in and `/etc/localtime` needs it.

## D13 — archiso profile is releng plus Reckoner, UEFI only

Date: 2026-11-29
Status: decided

`archiso/reckoner` is copied from the installed `releng` profile (archiso 92-1),
not written from memory. For the alpha it keeps the full releng package set and
appends `packages/system.packages` + `packages/runtime.packages`, so the live
environment is the familiar Arch rescue environment plus the Reckoner payload.
That makes the ISO larger than necessary; trimming is post-alpha work.
`bootmodes=('uefi.systemd-boot')` only. `reckoner-install` autostarts on tty1
and reads the payload from `/usr/local/share/reckoner` (`RECKONER_SRC`), so no
network clone is needed to start, though packages still download.
`making.sh` probes the network over HTTPS instead of ICMP because QEMU user
networking cannot ping.

## D14 — Wallpaper switcher stays in-shell; no `swww`/`hyprpaper`

Date: 2026-12-05
Status: decided

The wallpaper is a Quickshell `PanelWindow` on `WlrLayer.Background`
(`quickshell/Wallpaper.qml`), not a compositor wallpaper daemon. A switcher
built on `swww` or `hyprpaper` would add a package and a second background
surface fighting the existing one, so the switcher is a normal right-edge
panel that only changes the image source.

- Images are read from `${XDG_CONFIG_HOME:-~/.config}/quickshell/wallpapers`
  only. That is the synced copy of `quickshell/wallpapers/`; `sync.sh` never
  deletes live-only files, so personal images added there survive sync.
- The chosen absolute path is persisted at
  `${XDG_STATE_HOME:-~/.local/state}/narla-shell/wallpaper`, the same state
  root the launcher already uses. With no saved choice the old behaviour is
  kept: `~/Downloads/rockman.png`, then the bundled `wallpapers/rockman.png`.
- Keybind is `mod+SHIFT+W` (next to `mod+W` for wifi). Applying an image closes
  the panel; there is no random/shuffle action.
- Only png/jpg/jpeg are listed. WebP would need `qt6-imageformats` in the
  runtime manifest; it is installed on the dev host but not declared, so it is
  deliberately not advertised yet.

## D15 — Vim-motion focus/move keys; flowstate moves to `mod+T`

Date: 2026-12-10
Status: verified

Arrow-key focus/move was replaced with vim motions: `mod+H/J/K/L` focus and
`mod+SHIFT+H/J/K/L` move. `mod+L` was previously flowstate, so flowstate moved to
`mod+T` (the first free letter). `mod+F` was not usable — it is fullscreen.

## D16 — `hypr-dynamic-cursors` built by `install.sh`, not `hyprpm`

Date: 2026-12-30
Status: verified

The request was the plugin's "air" effect (`mode = "tilt"`) with shake-to-find;
both are upstream defaults, so `hypr/hyprland.lua` loads the plugin and
explicitly sets `mode = "tilt"` and `shake.enabled = true` behind
`if hl.plugin.dynamic_cursors`.

`install.sh` clones https://github.com/VirtCode/hypr-dynamic-cursors, reads the
matching plugin commit for the installed Hyprland commit from upstream
`hyprpm.toml` (the same pins `hyprpm` uses), builds with `make` against the
headers shipped by the official `hyprland` package, and installs
`${XDG_DATA_HOME:-~/.local/share}/reckoner/plugins/dynamic-cursors.so`;
`hl.plugin.load()` loads that absolute path. `gcc`, `make`, `pkgconf` and `git`
are in `packages/runtime.packages` for the build (the plugin is MIT-licensed,
not vendored; only the pinned commit is fetched).

Why not `hyprpm add`: it queries the running Hyprland session for the version,
so it cannot run inside the `making.sh` chroot where no compositor is running.
Its `updateHeaders` also overwrites `/usr/share/pkgconfig/hyprland.pc` with a
path inside `/var/cache/hyprpm`. Direct building works in both the chroot and a
live session. The live host was first tested with the official `hyprpm` flow,
then switched to this path and the temporary `hyprpm` package/cache removed and
`hyprland`'s packaged `hyprland.pc` restored.

## D17 — Reckoner DAW is a standalone Rust + GPUI app (now `~/Projects/daw`)

Date: 2026-12-30
Status: demo built; live audio/edit pass partial; moved out of `rice` at user request

The DAW started under `daw/` and was moved to `~/Projects/daw` on 2026-12-30; it is
no longer part of this repo (this entry stays as the ledger). The paths below refer
to the project's current home. It is a native binary
(`~/Projects/daw/`, `gpui = "=0.3.0"`, `gpui_platform` Wayland+X11,
`cpal 0.18.2` with native PipeWire fallback ALSA, `crossbeam-queue`, `serde`). It is
not a Quickshell panel: a timeline does not fit the 380px right-edge column and
sample-level capture/DSP belongs in Rust, not QML. Palette and chrome copy
`quickshell/Gruvbox.qml` and `SidePanelWindow.qml`; no QML, Hyprland or package
manifest changes were made.

Audio engine: UI compiles a `PlaybackPlan` on Play/Record and the cpal callback
drains a command queue; input arrives through a lock-free queue; structural edits
are disabled while transport runs while gain/mute/FX sliders stay live. Per track:
fixed `distortion → reverb → gain`; both effects and all six instruments are custom
Rust DSP in `~/Projects/daw/src/dsp.rs`. Export reuses the same DSP offline to 16-bit stereo
48 kHz WAV in `~/Music/`. Autosave is one project under
`${XDG_DATA_HOME:-~/.local/share}/reckoner-daw/` (`project.json` + raw f32 takes).

Installed for this user by `~/Projects/daw/install-daw.sh` as
`~/.local/share/applications/reckoner-daw.desktop` (`Reckoner DAW`, class
`reckoner-daw`), pointing at `~/Projects/daw/target/release/reckoner-daw`. Not wired into
`install.sh`, the ISO package list, or Reckoner OS manifests (would need Rust +
GPUI/cpal build deps). Input latency is uncompensated; violin is synthesized, not
sampled. Live GUI verification was cut short because the desktop was in active use;
see `docs/PROGRESS.md` for what is proven and what remains manual.

## D18 — Theme system: one palette per theme, rendered into live configs

Date: 2026-12-31
Status: implemented; gruvbox (default) + catppuccin (Mocha)

Themes are flat bash palette files in `hypr/themes/<name>.sh` (shell/UI slots +
ANSI 16 + starship + fastfetch mascot colors). `hypr/theme.sh <name>` renders
every target from that one palette: kitty `current-theme.conf` (the
`transparent_background_colors` line moved out of static kitty.conf into the
generated file so TUI transparency follows the theme), the starship
`[palettes.theme]` block replaced in place (`palette = "theme"`),
`btop/themes/theme.theme` (`btop.conf` now sets `color_theme = "theme"`),
fastfetch's two-color mascot recolored by luminance (dark → `MASCOT_DARK`, light
→ `MASCOT_LIGHT`), and `hypr/theme.lua` border colors loaded by `hyprland.lua`
via `pcall(dofile, ...)` (old colors kept as fallback). The active theme name
and a QML-friendly JSON palette live under `~/.local/state/reckoner/`; reloads
are `SIGUSR1` kitty + `hyprctl reload`.

Quickshell: `Gruvbox.qml` and `Miasma.qml` were replaced by a single
`Theme.qml` whose `FileView` watches `theme.json`, so the shell recolors live
without restarting Quickshell. The hardcoded outliers (`#f7768e` error,
`#fb4934` hot, `#b0a187` focused pill) became palette properties (`error`,
`hot`, `bright`), and Notifications/Wallpaper now use the unified palette
instead of Miasma. `flowstate.sh` uses ANSI indexed colors (8/9/11) so the
timer window follows kitty; its `~/Projects/flowstate` twin is updated too.

`sync.sh` re-applies the active theme after mirroring, otherwise every sync
would revert generated files to repo defaults. `kitty/current-theme.conf` was
removed from the repo; `hypr/theme.lua`, `btop/themes/theme.theme` and
`kitty/current-theme.conf` are live-generated extras, so `diff -r` intentionally
shows them. `ThemeSwitcher.qml` follows the WallpaperSwitcher panel pattern
(`mod+G`, IPC `bar theme`, system menu "theme" row) and stays open on apply so
the live recolor is visible. Spicetify, GTK/Qt app chrome and per-theme
wallpapers are not wired.

## D19 — Wallpapers grouped per theme; switcher asks for a theme first

Date: 2026-12-31
Status: implemented

`quickshell/wallpapers/<theme>/` mirrors the theme ids from `hypr/themes/*.sh`
(`gruvbox`, `catppuccin`, `everforest`, `mono`, `nord`). The nine bundled
wallpapers moved into `gruvbox/`; empty theme folders carry `.gitkeep` so git
keeps them and `sync.sh` creates them live. `WallpaperSwitcher.qml` now opens on
a theme chooser (same swatch rows as the theme switcher, reads `theme.sh list`,
highlights the active theme), then lists png/jpg/jpeg from
`~/.config/quickshell/wallpapers/<theme>/` in the old 2-column grid.
Enter/click on a theme drills in; in the grid Esc/Backspace or the header
"themes" action goes back; Enter/click applies and closes. `Wallpaper.qml`'s
fallback moved to `wallpapers/gruvbox/rockman.png`. Live-only images that sat
in the wallpaper root (`corpus hypercubus dali.jpg`, `Hunt,...png`) were moved
into live `wallpapers/gruvbox/`, and the saved wallpaper path was updated to
`wallpapers/gruvbox/wall.jpg`, so nothing disappeared from the picker; fresh
installs only get the repo images.

## D20 — GTK/Qt theming, Dolphin as file manager, tracked default apps

Date: 2026-12-31
Status: implemented

Replaced the GTK-only file managers with a Qt one: removed `nautilus`,
`thunar`, `thunar-volman`, `tumbler` and `xfdesktop` (plus the custom
unowned `/usr/local/bin/ski` binary, desktop entry and icon), installed
`dolphin`. `packages/runtime.packages` now includes `dolphin`,
`plasma-integration` and `kcolorscheme`; `install.sh` no longer warns about a
missing nautilus.

`hypr/theme.sh` now renders GTK and Qt colors from the same palette as
everything else (palettes gained `ACCENT_FG` for text on accent backgrounds):

- Qt/KDE: writes `~/.local/share/color-schemes/Reckoner-<id>.colors`
  (Window/View/Button/Selection/Tooltip/WM/Effects; per-theme scheme name so
  `plasma-apply-colorscheme` actually re-applies on switch) and runs
  `plasma-apply-colorscheme`. Live Qt apps read it via
  `QT_QPA_PLATFORMTHEME=kde` (already in `hyprland.lua`).
- GTK: writes `~/.config/gtk-3.0/colors.css` (84 `_breeze` vars consumed by
  the existing Darkly/Breeze theme; previously Gruvbox-only) and
  `~/.config/gtk-4.0/colors.css` (same vars plus libadwaita named colors like
  `accent_bg_color`, `window_bg_color`, `headerbar_*`), creating `gtk.css`
  import stubs only if absent. `gsettings` color-scheme set to `prefer-dark`
  for libadwaita.
- Writes are content-conditional so `sync.sh --dry-run` stays clean.

Default applications moved into the repo as `mimeapps.list`, mirrored to
`~/.config/mimeapps.list` by `sync.sh` and backed up by `install.sh`. Mapping:
Dolphin for `inode/directory` and `application/zip`, Zen for web/html/pdf,
Zed for text/markdown, feh for images, mpv for video, audacious for audio.

## D21 — Theme-following Arch logo and per-theme wallpaper memory

Date: 2027-01-01
Status: implemented

The bar Arch mark was an `Image` of `arch.svg` with a hardcoded gruvbox fill
(`#78824b`). `Bar.qml` now draws the same SVG path with `QtQuick.Shapes`
(`Shape`/`ShapePath`/`PathSvg`) filled with `bar.pal.accent`, so it recolors
live with the active theme; `arch.svg` stays as an asset only.

Per-theme wallpaper memory lives in
`~/.local/state/narla-shell/wallpapers/<theme>` (one absolute path each).
`hypr/theme.sh` on every apply captures the current
`~/.local/state/narla-shell/wallpaper` path under the theme folder it belongs
to, then switches to the new theme's remembered wallpaper (fallback:
`wall.*`/`wallpaper.*` in `wallpapers/<theme>/`, then first image; no-op when
the folder has no images, leaving the current wallpaper). `Wallpaper.qml` now
watches its state file with a `FileView` (`watchChanges`/`reload`) instead of a
one-shot `cat` at startup, so the wallpaper swaps live on theme change without
touching the shell; picker writes still work through the existing `stateSave`
process.

## D22 — Wallpaper switcher opens on the current wallpaper's theme; Ctrl+F stars

Date: 2027-01-01
Status: implemented

`WallpaperSwitcher.qml` no longer opens on the theme chooser: it derives the
theme folder from `wallpaper.currentPath` (parent directory under
`wallpapers/<theme>/`, fallback to the active theme from
`~/.local/state/reckoner/theme`) once `theme.sh list` returns, and jumps
straight into that folder's grid with the current image selected. The theme
chooser is still reachable from the grid via the `themes` header action or
Esc/Backspace (`esc themes`); Esc there closes.

Ctrl+F in the grid stars/unstars the selected wallpaper. Starred paths are
stored one per line in `~/.local/state/narla-shell/wallpaper-favorites`
(loaded on open and start, saved like Launcher favourites), sorted before the
rest of the folder alphabetically and marked with a ★ in the tile's corner.

## D23 — Ctrl+D deletes the selected wallpaper in the switcher

Date: 2027-01-01
Status: implemented

In the wallpaper grid, Ctrl+D calls `deleteSelected()`: it refuses paths outside
the current theme's `wallpapers/<theme>/` directory, then runs a bash guard
(`[ -f ] && [ ! -L ]` + prefix check) to `rm --` the file, so symlinks and
anything outside the theme folder cannot be deleted. On success the tile is
removed from the model, its star entry is dropped and persisted, selection
stays on the nearest remaining tile, and if the deleted file was the current
wallpaper the nearest remaining one is applied (or the bundled fallback if the
folder is now empty). Ctrl+D ignores auto-repeat and is ignored while a delete
is already running.

## D24 — Zen chrome surfaces use accent-tinted (olive) colors, not neutral/cool greys

Date: 2027-01-01
Status: implemented

The generated Zen userChrome mapped the sidebar/toolbox to ROW (`#1d2021`,
cool dark) and the active tab to HOVER (`#3c3836`, neutral grey), so the
sidebar read as blue-ish instead of following the accent. `theme.sh` now
derives tinted chrome surfaces via CSS `color-mix` from the palette accent:
sidebar/main chrome background = 18% accent + 82% BG, active tab/selected =
32% accent + 68% BG, hover = 24% accent + 76% BG, input fields = 12% accent +
88% ROW. It also writes `user_pref("zen.theme.accent-color", "<ACCENT>")` into
each Zen profile's `user.js` (replacing the pref line) so Zen's own accent
variable uses the theme accent instead of the default system `AccentColor`.
Gecko reads these at startup, so restarts are still required; cache, sessions
and `zen-themes.css` are untouched.

## D25 — Zen chrome tint darkened

Date: 2027-01-01
Status: implemented

D24's accent mixes (18%/32% over BG) were too light. `theme.sh` now mixes
against the darker ROW slot at lower percentages: sidebar/main chrome 10%
accent + 90% ROW, inputs 8%, hover 14%, active tab/selected 20% — e.g. gruvbox
sidebar ≈ `#262a25` and active tab ≈ `#2f3429` (down from `#36382e`/`#424533`).
Restart Zen to apply; cache/sessions untouched.

## D26 — Fix theme-switch wallpaper being skipped with large wallpaper folders

Date: 2027-01-01
Status: implemented

`theme.sh` runs under `set -euo pipefail`. The per-theme fallback picker used
`find ... | sort | head -n 1`; with Nord's 551 wallpapers, `head` closed the
pipe early, `sort` died with SIGPIPE, and the assignment aborted the script
(exit 141) after writing `state/theme` but before the wallpaper step and the
app reloads. So switching to Nord left the gruvbox wallpaper in place and the
switcher opened the gruvbox folder. Replaced both `head -n 1` pipeline endings
with `sed -n '1p'` (reads the whole stream, no SIGPIPE). Re-ran
`theme.sh nord` → exit 0, `~/.local/state/narla-shell/wallpaper` now
`.../nord/Abstract-Nord.png`, gruvbox memory preserved; mod+SHIFT+W opens the
Nord folder.

## D27 — Top-bar text: Reckoner palette colors only, white everywhere else

Date: 2027-01-01
Status: implemented

`theme.sh` now writes `"id": "<theme id>"` into `theme.json` and `Theme.qml`
exposes `themeId`. `Bar.qml` adds `barColor(c)` which returns `c` only when
`pal.themeId === "gruvbox"` (Reckoner Default) and fixed white `#ffffff`
otherwise. All bar text/icons pass their original palette color through
`barColor()`; the logo (accent), hover backgrounds and the opaque bar bg are
unchanged. Verified: Catppuccin bar crop has 94–95 pure-white pixels, gruvbox
crop has 0 (uses original `pal.muted`/`pal.bright`/`pal.accent`/`pal.error`).

## D28 — Nord window outline uses darker frost blues

Date: 2027-01-01
Status: implemented

`theme.sh` now honors optional `HYPR_ACTIVE`/`HYPR_ACTIVE_ALT` per palette for
the Hyprland active border (fallback `ACCENT`/`ACCENT_DIM`). `nord.sh` sets
them to nord9 `#81a1c1` and nord10 `#5e81ac` instead of the lighter nord8
`#88c0d0`, leaving the shell/GTK/Zen accent unchanged.

## D29 — Website mirrors the five desktop themes with a live switcher

Date: 2027-01-01
Status: implemented

`website/` uses palette tokens for Reckoner Default, Catppuccin Mocha,
Everforest, Nord and Mono under `:root[data-theme]`, mapped from
`hypr/themes/*.sh` (bg = ROW, background = BG, ink = FG, accent = ACCENT;
gruvbox keeps the brighter ANSI green `#a9b665` for site text contrast, and
muted/dim are slightly brightened in Everforest/Nord/Mono to keep 4.5:1 on the
darker surfaces; the desktop palette files are unchanged). The theme switcher bar (swatches with names) and the five theme cards live in
the Themes section after the panel gallery; they apply a theme by setting
`data-theme` on `<html>`, updating the hero screenshot/caption, matrix colors
and `<meta name=theme-color>`, saving `reckoner-site-theme` in `localStorage`
(restored in an inline head script before CSS), and announcing via
`aria-pressed` plus a status line. GitHub is emphasized with a filled header
CTA, the primary hero button, a footer accent link, and an install-section
banner. No build step or dependency was added.

Five 1600x900 WebP captures in `website/assets/themes/` show the actual desktop
per theme with `ThemeSwitcher.qml` open and a theme wallpaper; the bar's media
title was painted out. The capture used a temporary empty workspace and theme
switches via `theme.sh --no-reload`, then restored the user's state exactly
(backed-up `~/.local/state/{reckoner,narla-shell}` and verified by `diff -r`). The gallery gains a
13th Theme switcher tab (reusing the gruvbox capture) and the OG card was
regenerated.
