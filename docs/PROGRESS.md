# Reckoner progress ledger

Every checked box needs a command and a result. `UNVERIFIED` is a valid state; an
unproven claim is not.

## Infra

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| I1 | `.agents/` skills, agents, commands created | done | `scripts/agents-check.sh` | 2026-11-28 |
| I2 | `.opencode` shims linked | done | `readlink .opencode/agents` | 2026-11-28 |
| I3 | AGENTS.md contract + routing | done | `wc -l AGENTS.md` | 2026-11-28 |
| I4 | Docs moved into `docs/` | done | `ls docs/` | 2026-11-28 |
| I5 | Backlog reconciled | done | see `docs/DECISIONS.md` D1 | 2026-11-28 |
| I6 | Skill discovery proven in a live session | done | `opencode run --agent build` loaded `qml-panel`; listed all 8 IDs | 2026-11-28 |

## Phase 0 — audit

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| P0.1 | Repo inventory | partial | `docs/AUDIT.md` | 2026-11-28 |
| P0.2 | Dependency list with package verification | partial | `docs/AUDIT.md` | 2026-11-28 |
| P0.3 | Machine assumptions (paths, users, monitors) | UNVERIFIED | — | — |
| P0.4 | External downloads / network requirements | UNVERIFIED | — | — |
| P0.5 | Licences and attribution | partial | `docs/DECISIONS.md` D5 | 2026-11-28 |

## Phase 1 — reproducible installer

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| P1.1 | Single package manifest (`packages/runtime.packages`) | done | `install.sh` reads it | 2026-11-28 |
| P1.2 | `qt6-multimedia` gap fixed | done | manifest + `pacman -Q` | 2026-11-28 |
| P1.3 | `fish` runtime dependency declared | done | manifest | 2026-11-28 |
| P1.4 | Starship activated for fish | done (distro) | `making.sh` writes `/etc/fish/conf.d/starship.fish` and verifies it; `install.sh` on an existing machine still uses the user's own fish config | 2026-11-29 |
| P1.5 | `install.sh` idempotent / runs twice | UNVERIFIED | needs dry-run twice | — |
| P1.6 | User creation, password, sudo, ly (distro installer) | written, UNVERIFIED | `making.sh`: chroot script creates user, wheel sudoers, enables `ly.service`; `arch-chroot ... su - user -c "cd ~/reckoner && ./install.sh"` | 2026-11-29 |
| P1.7 | Shipped config has no app-specific keybinds | done | `grep -n 'zen-browser\|obsidian\|spotify\|zeditor\|nautilus\|opencode' hypr/hyprland.lua` → no binds; `./sync.sh`; `hyprctl reload`; `hyprctl configerrors` empty | 2026-11-29 |

## Phase 2 — archiso profile

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| P2.1 | Host tooling installed (archiso, qemu-full, edk2-ovmf) | done | `pacman -Q archiso qemu-full edk2-ovmf` → 92-1, 11.1.3-1, 202608-1 | 2026-11-29 |
| P2.2 | Profile created from releng | done | `cp -a /usr/share/archiso/configs/releng archiso/reckoner`; UEFI-only `profiledef.sh` | 2026-11-29 |
| P2.3 | `packages.x86_64` | done | releng + `packages/system.packages` + `packages/runtime.packages`, deduplicated | 2026-11-29 |
| P2.4 | airootfs payload | done | `airootfs/usr/local/share/reckoner/` + `/usr/local/bin/reckoner-install`; tty1 autostart | 2026-11-29 |
| P2.5 | efiboot entries | done | `efiboot/loader/entries/01-archiso-linux.conf` titled Reckoner OS; systemd-boot | 2026-11-29 |
| P2.6 | Build succeeds | done | `sudo mkarchiso -v -w /var/tmp/reckoner-work -o out/ archiso/reckoner` → exit 0, `out/reckoner-0.1.0-alpha-x86_64.iso` (1.7G); xorriso listing + `unsquashfs -l` confirm kernel, initramfs, loader entries, payload | 2026-11-29 |

## Phase 3 — installer / ISO integration

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| P3.1 | Installer phases | written (single file), UNVERIFIED | `bash -n making.sh` OK; `RECKONER_DISK=/dev/nvme0n1 ./making.sh --dry-run` → plan printed, no writes | 2026-11-29 |
| P3.2 | Disk confirmation gate | written, UNVERIFIED | `read -rp "Type 'yes' to erase $DISK"` in `making.sh`; dry run exits before it | 2026-11-29 |
| P3.3 | Logging + failure reporting | written, UNVERIFIED | `exec > >(tee -a /tmp/reckoner-install.log)` + `ERR` trap with line number | 2026-11-29 |
| P3.4 | Does not target live medium | written, UNVERIFIED | `live_disk()` walks `findmnt /run/archiso/bootmnt` → `lsblk PKNAME`; live disk excluded from the menu | 2026-11-29 |
| P3.5 | Static review of making.sh | done | Fixed: `su -` used fish before it was installed (now bash → `chsh` after install.sh); `/etc/sudoers.d` created; system-wide starship for fish; reserved usernames rejected; timezone path validation; zram/loop disks excluded; install log copied to `/var/log` | 2026-11-29 |

## Phase 4 — desktop packaging

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| P4.1 | Quickshell QML + assets included | OPEN | — | — |
| P4.2 | Hyprland Lua config included | OPEN | — | — |
| P4.3 | Fonts render | OPEN | — | — |
| P4.4 | No duplicate shell instances | OPEN | — | — |
| P4.5 | fish + starship work at login | OPEN | — | — |
| P4.6 | fastfetch mascot logo (replaces distro logo) | done | `scripts/render-fetch-mascot.py` → `fastfetch/ascii.txt` (40x20, exactly two colours `99,145,99`/`26,26,26`, hard edges; Arch logo 39x19); regen `cmp` identical; `./sync.sh`; `diff -r fastfetch ~/.config/fastfetch` clean; `fastfetch` exit 0 | 2026-12-05 |

## Phase 5 — applications

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| P5.1 | Declare default vs optional apps | OPEN | — | — |
| P5.2 | Obsidian / Zen availability checked | OPEN | — | — |
| P5.3 | No third-party repos | OPEN | — | — |
| P5.4 | Optional apps are not hard deps | OPEN | — | — |

## Phase 6 — build and test

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| P6.1 | Clean build | OPEN | — | — |
| P6.2 | UEFI VM boot | OPEN | — | — |
| P6.3 | Install to blank virtual disk | OPEN | — | — |
| P6.4 | Reboot -> systemd-boot | OPEN | — | — |
| P6.5 | ly -> Hyprland -> Quickshell | OPEN | — | — |
| P6.6 | Second clean install | OPEN | — | — |

## Phase 7 — release

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| P7.1 | Name + version | done | `iso_name="reckoner"`, `iso_version="0.1.0-alpha"` in `archiso/reckoner/profiledef.sh` | 2026-11-29 |
| P7.2 | README + install docs | done | `README.md` Reckoner OS (alpha) section: making.sh, build-iso.sh, scope | 2026-11-29 |
| P7.3 | Checksums | done | `sha256sum out/reckoner-0.1.0-alpha-x86_64.iso` → `out/reckoner-0.1.0-alpha-x86_64.iso.sha256` | 2026-11-29 |
| P7.4 | Known issues | OPEN | — | — |
| P7.5 | NOTICE / attribution | OPEN | — | — |

## Website visual pass

| Task | Status | Evidence | Date |
|---|---|---|---|
| Gruvbox visual pass with shorter copy | done | Existing sections and screenshots retained; `website/index.html`, `styles.css`, `app.js` updated; no em dashes in page code | 2026-12-01 |
| Browser and interaction verification | done | `node --check website/app.js` PASS; headless Firefox: all 11 gallery tabs, ArrowDown/End/Home, copy, active nav, reveals, and local requests PASS at 320/390/768/1024/1440 px; no overflow or console errors | 2026-12-01 |
| Accessibility and fallback verification | done | axe-core WCAG 2 A/AA + 2.1 AA: 0 violations; reduced-motion: 0 hidden reveals; JavaScript disabled: 0 hidden reveals and hero image loaded | 2026-12-01 |
| Matrix layer | done | Structure unchanged; all standalone ASCII art and unused styles removed; throttled animated canvas, heading glitches, and screenshot scanlines retained; animation, hover, automatic glitch, responsive suite, and axe checks PASS | 2026-12-01 |
| Interactive cursor | done | Square reticle, five-glyph ASCII trail, action labels, press states, and magnetic buttons; pointer, timeout, magnetic, responsive, and axe checks PASS; disabled for reduced motion | 2026-12-01 |
| Production deployment | done | Wrangler 4.169.1 Pages deployment `e5af3652` on `main`; production HTML/CSS/JS SHA-256 hashes match local files; health and media return 200; production browser smoke test: 0 ASCII artifacts, matrix and cursor active, 0 console errors | 2026-12-01 |

## Desktop changes

| Task | Status | Evidence | Date |
|---|---|---|---|
| Disable all Hyprland and Quickshell shadows | done | Desktop and ISO Hyprland configs set `decoration.shadow.enabled = false`; `./sync.sh`; `hyprctl reload`; `hyprctl configerrors` empty; `hyprctl getoption decoration:shadow:enabled` → `bool: false`; Quickshell shadow/effect grep → no matches; `qs log` → no QML/JS errors | 2026-12-01 |
| Wallpaper switcher (`mod+SHIFT+W`) | done (keyboard/click injection UNVERIFIED) | New `quickshell/WallpaperSwitcher.qml` + save/restore in `Wallpaper.qml`; `hyprctl binds` → `modmask: 65` `key: W`; `qs ipc call bar wallpaper` → `hyprctl layers` shows `quickshell-wallpaper-switcher` 380x1080; panel listed `rockman.png` plus test png/jpg files with spaces and `#`; apply wrote `/home/narla/.config/quickshell/wallpapers/test blue.png` to `~/.local/state/narla-shell/wallpaper` and the blue image rendered; restart (`pkill -x quickshell; qs -d`) restored the saved path and the active border; test images removed; `./sync.sh`; `diff -r quickshell ~/.config/quickshell` → exit 0; `hyprctl configerrors` empty; post-restart `qs log` has no QML errors. Arrow/Enter/click delivery not machine-tested (no input injection; `uinput` module unavailable) | 2026-12-05 |
| Top bar transparency toggle (`mod+SHIFT+SPACE`) | done (physical keypress UNVERIFIED) | `quickshell/shell.qml` `barOpaque` + `togglebar` IPC toggles `quickshell/Bar.qml` background rectangle between opacity 0 (`pal.bg` #282828); `hypr/hyprland.lua` binds `SUPER + SHIFT + SPACE` to `qs ipc call bar togglebar`; `hyprctl binds` → `modmask: 65` `key: SPACE`; `qs ipc call bar togglebar` twice; grim bar strip (0,0 1600x30) centre pixel `srgb(58,54,51) colors=1892` → `srgb(40,40,40)` → `srgb(58,54,51) colors=1892`; `./sync.sh`; `diff -r hypr ~/.config/hypr` and `diff -r quickshell ~/.config/quickshell` show only live-only extras; `hyprctl configerrors` empty; `qs log` no QML/JS errors. Keypress delivery not injected (`uinput` unavailable) | 2026-12-05 |
| Caps lock indicator in bar | done (caps-on state change UNVERIFIED) | `quickshell/Bar.qml` shows `⇪` (U+21EA, confirmed in JetBrains Mono charset) in the right status group before flowstate, fixed 14px slot so nothing shifts; state read from the main keyboard via `hyprctl devices -j`; `hypr/hyprland.lua` binds `Caps_Lock` with `non_consuming = true` to `qs ipc call bar caps`, `quickshell/shell.qml` bumps `capsTick` on that IPC, `Bar.qml` refreshes on `capsTickChanged` (5s poll kept as fallback). `hyprctl binds -j` → `key: Caps_Lock`, `non_consuming: true`; `qs ipc call bar caps` exit 0 with no QML errors; icon render checked by temporarily forcing it visible, `grim -g "1420,0 500x30"` shows the arrow right of the clock, then reverted to `visible: bar.capsLock`; `./sync.sh`; `diff -r quickshell ~/.config/quickshell` → only live-only wallpapers; `hyprctl configerrors` empty; `qs log` no QML/JS errors. Actual Caps Lock keypress not tested (synthetic `send_shortcut` does not change lock state; no input injection tool), so the bind firing / caps still toggling is the unverified part | 2026-12-05 |
| Ship all live wallpapers, rockman default | done (ISO rebuild UNVERIFIED) | Copied 8 missing images from `~/.config/quickshell/wallpapers/` into `quickshell/wallpapers/` (flower, forest-4, grey_lain, kiddae, leaves-3, wallhaven-jerrjy, wall, White-Mountain; `sha256sum` repo vs live match, rockman `5910441e…` identical); repo now 9 files, ~25M. No QML change: `Wallpaper.qml:21` fallback already `wallpapers/rockman.png`, `WallpaperSwitcher.qml:23` lists `~/.config/quickshell/wallpapers` so fresh `install.sh`/`making.sh` via `./sync.sh` ships all 9 with rockman default. `scripts/build-iso.sh` rsyncs repo `--delete` into `airootfs/usr/local/share/reckoner/`, so ISO picks it up on next build (payload not hand-edited). `./sync.sh --dry-run` → only `.d..t...... wallpapers/`; `./sync.sh` exit 0; `diff -r quickshell ~/.config/quickshell` clean; `hyprctl reload` ok, `hyprctl configerrors` empty; `qs ipc call bar wallpaper` → `hyprctl layers` shows `quickshell-wallpaper-switcher` 380x1080; `qs log` no QML/JS errors (only existing `~/Downloads/rockman.png` fallback warning). ISO build not run (`archiso` not installed) | 2026-12-05 |
| White line at right edge with wall.jpg | done | Root cause was in the asset, not QML: `wall.jpg` (6554x4944) had a 1px white left edge and a white+black 2px right/bottom border (edge-column avg 241 vs ~60 elsewhere; all other wallpapers uniform). Cropped losslessly with `jpegtran -perfect -optimize -crop 6544x4928+8+8` (8px-aligned, no recompression; 9.9M→9.8M). Also fixed a restart race in `Wallpaper.qml` stateLoad: a saved choice now clears `usingFallback`, so the Downloads-missing error path can't stick to rockman over the saved wallpaper. `./sync.sh`, `diff -r quickshell ~/.config/quickshell` clean; single `qs -d` instance; `grim -g "1915,500 5x580"` → 100 samples min 27 max 90, 0 white pixels; `qs ipc call bar wallpaper` opens 380px panel, `close` returns it offscreen; `hyprctl configerrors` empty; `qs log` no QML/JS errors | 2026-12-05 |
| Tiny dot between time and date in top bar | done | `Bar.qml` center row rendered `"· "` before the date; removed the literal and gave `centerGroup` `spacing: 8` so time and date keep a clean gap. `./sync.sh`, `diff -r quickshell ~/.config/quickshell` clean, `qs log` no QML/JS errors | 2026-12-05 |
| Flowstate fast-forward button | done | `hypr/flowstate.sh`: new `skip` command sending SIGUSR2; renderer traps USR2, sets `SKIP_NEXT`, main loop advances one phase (unpauses, plays the phase cue, ends session cleanly if past the last break). `quickshell/FlowstatePanel.qml`: new `⏩ skip` button under pause, visible while running, calls `action("skip")`. Sandboxed run (`FOCUS_SEC=1500 BREAK_SEC=300`, isolated `XDG_STATE_HOME`, renamed copy so the live session was untouched): start `focus 1498` → skip → `break 299` → skip → `focus 1499` → skip → `break 299`; pause then skip → next phase unpaused. `./sync.sh`; `diff -r` clean except live-only kitty extras; `hyprctl configerrors` empty; `qs ipc call bar flowstate` shows `quickshell-flowstate` 380px layer, `close` hides it; `qs log` no QML/JS errors (only pre-existing wallpaper/portal/mpris warnings); live session left untouched | 2026-12-06 |
| Flowstate responsiveness (skip ate clicks, ~1s lag) | done | Root causes: `SKIP_NEXT` was a flag so rapid USR2s collapsed into one advance (lost clicks), the headless `sleep 1` delayed every skip/pause up to a full second, and skip had no optimistic UI unlike every other button. `hypr/flowstate.sh`: skip requests now counted (`SKIP_NEXT++`, consumed as N phase advances incl. clean session-complete past the last break); 1s wait sliced to 10x `sleep 0.1` breaking on skip or pause-toggle. `quickshell/FlowstatePanel.qml`: skip flips phase/doneBlocks/paused optimistically (lastPhase follows so the probe can't double-count); all three buttons dim while pressed for instant tactile feedback. Sandbox (isolated state, renamed copy): 3x USR2 in ms → 3 advances (F->B->F->B); single-skip latency 56ms; pause latency 107ms; skip past final break → `idle 0`, renderer exits. `./sync.sh`; mirror clean except live-only kitty extras; `hyprctl configerrors` empty; panel opens 380px / closes to stub; `qs log` no new errors. Live session untouched throughout | 2026-12-06 |
| Flowstate flip-flop: pause/play fought the probe (ON ITS OWN) | done | Root cause: optimistic UI had no lockout, so a periodic probe landing in the apply window overwrote the just-clicked state with a stale read (paused→playing→paused with zero extra clicks); double-clicking the toggle also pause-then-resumed. `quickshell/FlowstatePanel.qml`: confirmation lockout (`pending` + expected phase/paused, 1500ms truth fallback) so stale reads are ignored until the backend confirms; pause button debounced 600ms like primary; optimistic skip keeps phase/paused flip only (no local done-guess). `hypr/flowstate.sh`: state file is now 4-field `phase seconds run|paused done` (script reports exact completed blocks; `Bar.qml` untouched, `p[2]==="paused"` still holds); panel uses the exact count with legacy 3-field transition-counting fallback so the currently running old-code session keeps its dots. Sandbox: `focus 89 run 0` → skip → `break 60 run 1`; human-spaced rapid skips all counted; past-end skip → `idle 0 run 0`, renderer exits. `./sync.sh`; mirror clean; `hyprctl configerrors` empty; panel opens 380px/closes; `qs log` no new errors; `~/Projects/flowstate/flowstate.sh` re-mirrored (was identical to pre-change HEAD). Live session left running old in-memory code: user must stop/start once for the fast path + exact dots; until then legacy fallback applies. Same-µs synthetic double-signal can still merge (standard-signal limit, unreachable by human clicks) | 2026-12-06 |
| Battery charging indicator in bar (laptops only) | done | `quickshell/Bar.qml` probes `/sys/class/power_supply/BAT*/status` on start and a 5s timer, setting `batteryPresent` and `batteryCharging`; on desktops the glob matches nothing, `batteryPresent` stays false, and the fixed 16px slot before caps lock is `visible: false` (not laid out). On laptops the Canvas battery+bolt icon in accent is visible only while `batteryCharging`. Probe shell snippet tested against real sysfs (BAT0 Charging → `present`/`charging`), a synthetic Charging status file, and an empty dir (no output, exit 0). Live session: `./sync.sh`; `diff -rq quickshell ~/.config/quickshell` clean; single `qs -d` instance; BAT0 went `Charging`, `grim -g "1400,0 200x30"` shows the accent battery+bolt in the bar; `qs ipc call bar close` exit 0; `qs log` no QML/JS errors | 2026-12-17 |
| Hyprland cursor air-drag + shake-to-find (`hypr-dynamic-cursors`) | done (visual shake/tilt UNVERIFIED) | `packages/runtime.packages` adds `gcc make pkgconf git`; `install.sh` clones upstream, selects the commit pinned for the installed Hyprland commit from upstream `hyprpm.toml` (`244cf68…` for Hyprland `11cbc6c…`/0.57.2), builds against the system `hyprland` headers and installs `~/.local/share/reckoner/plugins/dynamic-cursors.so`; `hypr/hyprland.lua` calls `hl.plugin.load(...)` and sets `mode = "tilt"`, `shake.enabled = true` under `if hl.plugin.dynamic_cursors`. `bash -n install.sh` OK; `./install.sh --dry-run` twice exit 0; `./install.sh --no-packages` built the pinned plugin, mirror clean; `hyprctl plugin list` → `Plugin dynamic-cursors by Virt` v0.1; `hyprctl getoption plugin:dynamic_cursors:mode` → `str: tilt` `set: true`; `hyprctl getoption plugin:dynamic_cursors:shake:enabled` → `bool: true` `set: true`; `hyprctl reload` then `hyprctl configerrors` empty; `./sync.sh --dry-run` clean; `diff -r hypr ~/.config/hypr` clean; `qs log` no new QML errors. Actual pointer shaking/tilt rendering not visually exercised (no input injection) | 2026-12-30 |

| 2026-12-10 | hypr | vim-motion focus/move keys, dedupe scratchpad bind, flowstate -> mod+T | `hyprctl reload && hyprctl configerrors` | empty | 2026-12-10 |

## Reckoner DAW (2026-12-30)

Standalone Rust + GPUI app; now lives at `~/Projects/daw` (moved out of `rice`), see `docs/DECISIONS.md` D17 and `~/Projects/daw/README.md`.

| Task | Status | Evidence |
|---|---|---|
| Build release binary | done | `cd ~/Projects/daw && cargo build --release` → exit 0 (`target/release/reckoner-daw`); first build ~10 min / 681 crates, incremental ~9 s |
| Headless tests | done | `cd ~/Projects/daw && cargo test --release` → 13 passed: reversed split/trim, note slicing, record overwrite, distortion bypass/finite, reverb tail decay, all six instruments non-silent/finite/release, engine instrument-note recording + release, engine input capture, engine reversed playback + pause, instrument clips through FX chain, offline mixdown/tail/mute/reverse, WAV header, storage roundtrip |
| Native window + audio open | done | On Wayland: window class `reckoner-daw`, title `Reckoner DAW`; status bar showed `audio ready · pipewire/alsa · input ready` (CPAL output + input streams opened) |
| Reckoner-styled UI | done | `grim` screenshot compared by hand: Gruvbox palette, JetBrains Mono, accent headers, flat borders, right inspector, timeline canvas, mouse piano; keyboard width adjusted to fit 941px tiled window, timeline fills viewport |
| Live instrument take captured | done (partial) | Mouse-driven arm → record → piano keys → stop produced a saved Instrument clip + recorded note JSON, and a selected clip rendered in the timeline with note bars. Late automation clicks had crossed windows; post-fix `.occlude()` piano-overlap isolation and constant-width transport buttons were not re-exercised live |
| Launcher entry | done | `~/Projects/daw/install-daw.sh` → `~/.local/share/applications/reckoner-daw.desktop` (Reckoner DAW), re-installed after the move from `rice`; `update-desktop-database` run |
| Real mic capture / monitoring | UNVERIFIED | Devices open; no live take/monitor audition (shared desktop, feedback risk) |
| Timeline UI gestures / export click / reload UI | UNVERIFIED | Logic + engine covered by tests; mouse operations and UI wiring not exercised end-to-end after the live-session interruption |
| Installer / ISO integration | OPEN | Not wired into `install.sh` or package manifests; local launcher only |

## Themes (2026-12-31)

| Task | Status | Evidence |
|---|---|---|
| `hypr/theme.sh` + `hypr/themes/{gruvbox,catppuccin}.sh` | done | `bash -n hypr/theme.sh sync.sh hypr/flowstate.sh` ok; `hypr/theme.sh list` prints both themes; sandbox (`XDG_CONFIG_HOME`/`XDG_STATE_HOME` under `/tmp/opencode/theme-test`) `--no-reload catppuccin` twice → one `[palettes.theme]` block, catppuccin json/kitty/starship/btop/hypr generated, ascii colors `166;227;161` / `24;24;37`; back to gruvbox → ascii `cmp` identical to repo, starship `cmp` identical to repo; unknown theme exits 1 |
| Live switch + reactive QML recolor | done | `./sync.sh`; `hyprctl reload`; `hyprctl configerrors` empty; `qs ipc call bar theme` → `hyprctl layers` shows `quickshell-theme-switcher` 380x1080; grim captures show panel + desktop switch gruvbox → catppuccin → gruvbox without restarting quickshell; `hyprctl getoption general:col.active_border` → `ff78824b ff3c4125` → `ffcba6f7 ff585b70` → `ff78824b ff3c4125`; `qs log` no new QML errors (pre-existing wallpaper/portal/mpris warnings only) |
| `sync.sh` re-applies active theme | done | `theme.sh catppuccin` then `./sync.sh` exit 0 → kitty bg `#1e1e2e`, starship bg `#1e1e2e`, ascii `166;227;161`, state `catppuccin`; then `theme.sh gruvbox` → `diff -r starship ~/.config/starship` and `diff -r fastfetch ~/.config/fastfetch` clean; only live-only extras remain: `hypr/theme.lua`, `kitty/current-theme.conf`, `btop/themes/theme.theme` plus pre-existing wallpaper/kitty extras |
| Keybind + system menu entry | done (physical keypress UNVERIFIED) | `hyprctl binds -j` → key `G`, modmask 64 → `qs ipc call bar theme`; `qs ipc call bar system` grim shows the `theme` row + hint; `qs ipc call bar close` hides panels |
| kitty / starship config parse | done | `kitty --class theme-selftest /bin/true` exit 0, no config errors; `TERM=xterm-256color starship prompt` exit 0, no stderr; btop theme not opened live (applies on next btop launch) |
| Flowstate ANSI palette | done (visual UNVERIFIED) | hardcoded miasma RGBs → ANSI indexes 8/9/11; `bash -n` ok; copied to `~/Projects/flowstate/flowstate.sh`, `cmp` identical; clock not visually re-run |
| ThemeSwitcher keyboard/click delivery | UNVERIFIED | no input injection on host; IPC open/close and live recolor verified by screenshots |

## Theme wallpapers (2026-12-31)

| Task | Status | Evidence |
|---|---|---|
| Per-theme wallpaper folders (repo + live) | done | `quickshell/wallpapers/{gruvbox,catppuccin,everforest,mono,nord}/`; 9 bundled images moved to `gruvbox/`, `.gitkeep` in the 4 empty dirs; `./sync.sh`; live dirs match repo plus 2 live-only images migrated into live `gruvbox/`; `diff -r quickshell ~/.config/quickshell` shows only those live-only extras (+ pre-existing root png) |
| Two-step WallpaperSwitcher | done (keyboard/click delivery UNVERIFIED) | `qs ipc call bar wallpaper` grim shows theme chooser with 5 rows, swatches, hint `up/down select · enter choose · esc close`; temporary auto-choose test (reverted) showed grid title `wallpaper · reckoner default`, `themes` header action, 11 gruvbox thumbnails (9 repo + 2 live-only), hint `arrows select · enter apply · esc back`; `qs log` no QML errors; `find ~/.config/quickshell/wallpapers/gruvbox` lists the same images |
| Saved wallpaper path migration | done | `~/.local/state/narla-shell/wallpaper` → `.../wallpapers/gruvbox/wall.jpg`; `Wallpaper.qml` fallback → `wallpapers/gruvbox/rockman.png`; quickshell restarted (`pkill -x quickshell; qs -d`), wallpaper still renders (grim), `qs log` only the pre-existing Downloads fallback warning |

## GTK/Qt theming + default apps (2026-12-31)

| Task | Status | Evidence |
|---|---|---|
| Swap GTK file managers for Dolphin | done | `sudo pacman -Rns nautilus` (removed nautilus + deps), `sudo pacman -Rns thunar thunar-volman tumbler xfdesktop`, `sudo pacman -S dolphin` (26.12.0); `rm /usr/local/bin/ski` + desktop/icon; `command -v dolphin` present, `nautilus`/`thunar`/`ski` absent |
| theme.sh GTK + Qt rendering | done | `bash -n hypr/theme.sh`; `theme.sh nord` → `kdeglobals ColorScheme=Reckoner-nord`, Selection BackgroundNormal `136,192,208`; gtk3/4 `colors.css` bg `#2e3440`, accent `#88c0d0`, libadwaita vars in gtk-4.0; Dolphin window screenshot in Nord palette; `theme.sh gruvbox` → `ColorScheme=Reckoner-gruvbox`, Selection `120,130,75`, gtk accent `#78824b`; `plasma-apply-colorscheme --list-schemes` shows `Reckoner-gruvbox (current)` and `Reckoner-nord`; `./sync.sh --dry-run` clean; `./install.sh --dry-run` exit 0 |
| Tracked default applications | done | New repo `mimeapps.list`; `sync.sh` mirrors it to `~/.config/mimeapps.list`; `install.sh` sanity/backup updated; `xdg-mime query default` → inode/directory `org.kde.dolphin.desktop`, zip `org.kde.dolphin.desktop`, image/png/jpeg/webp `feh.desktop`, text/plain+markdown `dev.zed.Zed.desktop`, pdf+http/https `zen.desktop`, video/mp4 `mpv.desktop`, audio/mpeg `audacious.desktop`; gsettings color-scheme `prefer-dark` |
| Launcher sees Dolphin and searches "files" | done | `pkill -x qs; qs -d` restarted Quickshell after the package swap so `DesktopEntries.applications` rescanned (it is read once at shell start); `qs ipc call bar launcher` grim shows the app list; `Launcher.qml` `matches()` now also searches `genericName`/`keywords`/`comment`, so "files" / "file manager" find Dolphin; `qs log` no QML errors; `./sync.sh --dry-run` clean |

## Theme logo + per-theme wallpaper (2027-01-01)

| Task | Status | Evidence |
|---|---|---|
| Arch logo follows theme accent | done | `Bar.qml` uses `QtQuick.Shapes` `PathSvg` with `fillColor: bar.pal.accent` (same path as `arch.svg`); after `./sync.sh`, `qs log` no QML errors; `grim -g "0,0 120x30"` crop shows the logo in Catppuccin mauve accent; visible color changed with theme |
| Per-theme wallpaper memory + live apply | done | `theme.sh` writes `~/.local/state/narla-shell/wallpapers/<theme>`; roundtrip Catppuccin (`degirled.png`) → gruvbox (`wall.jpg`) → Catppuccin restored `degirled.png`; memory now holds `catppuccin=degirled.png`, `gruvbox=wall.jpg`; `grim -g "1150,0 300x25"` bar-background crop identical after roundtrip (`cmp` OK) and different between gruvbox/catppuccin; `qs log` no QML errors (Wallpaper.qml `FileView` watcher) |

## Wallpaper switcher direct open + stars (2027-01-01)

| Task | Status | Evidence |
|---|---|---|
| Open current wallpaper's theme folder directly | done | `qs ipc call bar wallpaper` with current wallpaper `catppuccin/flowering-rain.png` opened title `wallpaper · catppuccin mocha` grid scrolled to `flowering-rain`; after switching to gruvbox with `gruvbox/wall.jpg` opened `wallpaper · reckoner default` grid with `wall` current border; `themes` header action + hint `esc themes` retained; `qs log` no QML errors |
| Ctrl+F stars with persistence | done (keypress itself UNVERIFIED) | seeded `~/.local/state/narla-shell/wallpaper-favorites` with `gruvbox/kiddae.jpg` and `gruvbox/wall.jpg`; reopened panel → both pinned first at top with ★ glyphs (kiddae selected, wall current); `favLoad`/`favSave` mirror Launcher favourites (one path per line, loaded on `open`); test file removed afterwards; no input injection on host for a physical Ctrl+F |

| Star badge visibility + trailing newline | done | Root cause: the ★ was drawn in accent color directly over the tile image (olive accent on dark gruvbox wallpapers was invisible) and `favSave` wrote no trailing newline so the last line could be missed on reload. Fixed: star now sits in an opaque `pal.bg` badge with accent border and `pal.bright` star; `favSave` writes `printf '%s\n'`; existing file normalized; reopened panel shows 3 starred wallpapers (flower, kiddae, wall) pinned first with visible badges (`grim` crop verified); `qs log` clean |

## Wallpaper delete (2027-01-01)

| Task | Status | Evidence |
|---|---|---|
| Ctrl+D deletes selected wallpaper (guarded) | done (keypress itself UNVERIFIED) | `WallpaperSwitcher.qml` guard script tested manually: temp file inside `gruvbox/` removed (exit 0), file outside exit 2 kept, symlink inside exit 2 kept; test files cleaned up; remove-from-favourites + nearest-selection/current-replacement logic wired in `deleteProc.onExited`; hint fits (`arrows select · enter apply · ctrl+f star · ctrl+d del · esc themes`, grim crop checked); `qs log` no QML errors; `./sync.sh --dry-run` clean |

## Zen acctint fix (2027-01-01)

| Task | Status | Evidence |
|---|---|---|
| Zen chrome follows accent instead of neutral/cool grey | done (visual UNVERIFIED until Zen restart) | User screenshot colors sampled: sidebar `#1d2021` (ROW) + active tab `#3c3836` (HOVER); `theme.sh` now emits `color-mix` accent tints (18% sidebar, 32% selected, 24% hover, 12% inputs) and sets `zen.theme.accent-color` in `user.js`; sync regenerated `userChrome.css` (`--zen-navigator-toolbox-background: color-mix(in srgb, #78824b 18%, #282828 82%)`, `--tab-background-color-selected: ... 32% ...`); `user.js` now has stylesheets + accent prefs; `./sync.sh --dry-run` clean; running Zen not restarted (cache untouched) |
| Zen tint darker | done (visual UNVERIFIED until Zen restart) | dark mixes in `theme.sh` → generated `--zen-navigator-toolbox-background: color-mix(in srgb, #78824b 10%, #1d2021 90%)`, `--tab-background-color-selected: ... 20% ...`; `./sync.sh --dry-run` clean; Zen not restarted |

| Nord theme switch now applies its wallpaper | done | Root cause: `find | sort | head -n 1` exit 141 (SIGPIPE) under `set -o pipefail` aborted `theme.sh` before the wallpaper step. Fixed with `sed -n '1p'`; `theme.sh nord` exit 0; state → `nord/Abstract-Nord.png`; `qs ipc call bar wallpaper` grim shows Nord grid with `Abstract-Nord` selected; active theme nord |

| Top bar text/icons fixed white for all themes | done | `Bar.qml` adds `bar.barText: "#ffffff"` and uses it for all bar text + Canvas icon tints (workspaces, media, clock/date, battery/caps/flowstate, clipboard, bell, ram, wifi, vol); logo still `pal.accent`, hover backgrounds/opaque bg still theme; `./sync.sh`; `qs log` no QML errors; grim crop `0,0 1920x30` in Nord contains `#ffffff` pixels (was Nord `#81a1c1`/`#eceff4`) |

| Wallpaper switcher stays open after applying | done | `WallpaperSwitcher.qml` `applyIndex()` no longer calls `closeAllBut("")`; Enter/click applies the wallpaper and leaves the panel open (current-item border updates via `isCurrent`); Esc goes back to themes, another Esc / mod+SHIFT+W closes; `qs log` no QML errors |

| Top bar white except Reckoner Default | done | `theme.json` gains `"id"`, `Theme.qml` `themeId`, `Bar.qml` `barColor()` returns original palette colors only for `gruvbox`, white otherwise; grim bar crops: catppuccin 94–95 `#ffffff` pixels, gruvbox 0; roundtrip cat→gruvbox→cat restored theme and wallpaper via per-theme memory; `qs log` no QML errors |

| Nord window outline darker | done | `nord.sh` `HYPR_ACTIVE=#81a1c1`, `HYPR_ACTIVE_ALT=#5e81ac`; `theme.sh` uses optional HYPR_* vars for `theme.lua`; `./sync.sh`; `hyprctl getoption general:col.active_border` → `ff81a1c1 ff5e81ac 34deg`; shell accent still `#88c0d0` |

| Everforest wallpapers committed | done | Copied 5 live images (mist_forest_1, fog_forest_alt_1, fog_forest_1, foggy_valley_1, polyscape_1) into `quickshell/wallpapers/everforest/`; `./sync.sh` exit 0; repo/live match |
| Kitty opacity toggle (global) | done | `kitty/kitty.conf`: `dynamic_background_opacity yes`, `allow_remote_control socket-only`, `listen_on unix:${XDG_RUNTIME_DIR}/kitty-{kitty_pid}`; `hypr/kitty-opacity.sh` (chmod +x) flips global state and sends `set-background-opacity --all` to every `kitty-*` socket, `launch` uses `-o background_opacity=1.0` when opaque; `hypr/hyprland.lua`: `SUPER+SHIFT+T` toggle, `SUPER+RETURN` calls launch; `bash -n` ok; kitty `load_config` bad_lines 0; two disposable kitty instances both alpha `143→255→143` in one script run; isolated launch mode alpha 255 opaque / 143 transparent; `hyprctl binds` has modmask 65 key T; `hyprctl configerrors` empty; `./sync.sh` exit 0; existing pre-change kitty windows need restart to gain sockets | 2027-01-01 |

## Website five-theme rebuild (2027-01-01)

| Task | Status | Evidence |
|---|---|---|
| Five theme screenshots captured from live session | done | Backed up `~/.local/state/{reckoner,narla-shell}`; on empty workspace 3 ran `hypr/theme.sh <id> --no-reload`, set each theme's wallpaper, opened `qs ipc call bar theme`, `grim`; processed to `website/assets/themes/{gruvbox,catppuccin,everforest,nord,mono}.webp` 1600×900 with ImageMagick; bar media title painted out; restored backup + `hypr/theme.sh catppuccin`, `diff -r` state backups exact, restored wallpaper screenshot verified, workspace returned to 2 |
| Site rebuild with live theme switcher | done | `website/index.html`, `styles.css`, `app.js`, `README.md`; CSS tokens for all 5 themes under `:root[data-theme]`; header chip group + 5 showcase cards apply theme, update hero screenshot/caption/`theme-color`/matrix colors, persist `localStorage` `reckoner-site-theme` (inline restore before CSS); `aria-pressed` + live status; gallery now 13 tabs (Theme switcher); regenerated `assets/og.png` 1200×630; `node --check website/app.js` PASS; no em dashes |
| GitHub emphasis + panel-first layout | done | Sections reordered to hero → `screens` (Panels) → `themes` → `shell` → `btop` → `install`; nav Panels/Themes/Shell/Install/GitHub; theme switcher removed from header and placed as labeled `.theme-controls` bar (5 named chips) above theme cards in Themes section; GitHub added as filled header CTA, primary hero button with mark icon, install-section `.github-banner`, footer accent link; Playwright: order/nav, GitHub links, 5 chips + 5 cards, chip/card click + localStorage persistence, hero swap PASS; no overflow or header overlap 320–1440 px; 0 console/request errors; no-JS/reduced-motion unaffected |
| Complete keybind reference | done | Keybinds section rebuilt into 6 grouped sections: Panels & apps 15, Windows 6, Workspaces 10, Focus & move windows 8, Pointer/media/hardware 14 (= all 53 global binds in `hypr/hyprland.lua` / `hyprctl binds -j` count 53), plus Panel keys 11; 64 `.key-row` total; Playwright 320–1440 px no overflow, 0 console errors; included media/brightness keys, mouse drag/resize, caps lock, kitty opacity, scratchpad send, individual workspace 1–5 binds |
| Browser + responsive + fallback verification | done | Playwright Chromium: all 5 themes switch (`data-theme`, hero src/name/num, meta, 2 aria-pressed buttons per theme, status), card click + reload persistence PASS; 13 gallery tabs, click Theme switcher + Home arrow PASS; no overflow at 320/360/390/460/600/720/768/900/1024/1280/1440 px; 0 console errors, 0 failed requests; JS disabled: 5 cards, 13 tabs, hero loaded, 0 hidden reveals, default gruvbox; reduced-motion: 0 hidden reveals, cursor off, theme switch PASS |
| Production deploy | done | `npx -y wrangler@latest pages deploy . --project-name reckonershell --branch main --commit-dirty=true` → production deployment `8be6fdc4` (`2027-01-01T12:34:10Z`, Cloudflare MCP `pages_get`: `environment: production`, `status: success`), live `https://reckonershell.pages.dev` SHA-256 `d5a67d74…` matches local `website/index.html`, live has 64 key rows and all 6 keybind groups; `/health` 200 |

## README theme screenshots (2027-01-02)

| Task | Status | Evidence |
|---|---|---|
| README lists the five theme captures | done | `README.md` Screenshots gains `### Themes`: full-width Reckoner Default plus 2x2 table Catppuccin Mocha / Everforest / Nord / Mono, using `https://reckonershell.pages.dev/assets/themes/*.webp`; `curl` all 5 URLs → 200; no repo image files added; `git diff README.md` reviewed |
