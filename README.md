# Reckoner

A complete desktop shell built with Quickshell, made for Hyprland.

> The only shell that truly gets out of your way.

**Website:** <https://reckonershell.pages.dev>

## Screenshots

![Reckoner desktop with the media panel open beside the rockman wallpaper](https://reckonershell.pages.dev/assets/screens/media.webp)

| | |
|---|---|
| **App launcher** — search, favourites, `SUPER + SPACE`<br>![App launcher panel](https://reckonershell.pages.dev/assets/screens/app-launcher.webp) | **Notifications** — history, dismiss, clear<br>![Notification history panel](https://reckonershell.pages.dev/assets/screens/notifications.webp) |
| **Clipboard** — text and images, delete or clear<br>![Clipboard history panel](https://reckonershell.pages.dev/assets/screens/clipboard.webp) | **Calendar** — month view, arrow-key navigation<br>![Calendar panel](https://reckonershell.pages.dev/assets/screens/calendar.webp) |
| **Focus session** — 25 minutes, pause or stop<br>![Focus session panel](https://reckonershell.pages.dev/assets/screens/focus.webp) | **Audio** — devices, volume, per-app streams<br>![Audio panel](https://reckonershell.pages.dev/assets/screens/audio.webp) |
| **Wi-Fi** — networks, signal, connect<br>![Wi-Fi panel](https://reckonershell.pages.dev/assets/screens/wifi.webp) | **Emoji** — search, preview, copy<br>![Emoji picker panel](https://reckonershell.pages.dev/assets/screens/emoji.webp) |
| **System monitor** — CPU, RAM, disk, temperature<br>![System monitor panel](https://reckonershell.pages.dev/assets/screens/system-monitor.webp) | **Power menu** — logout, reboot, suspend, power off<br>![System menu panel](https://reckonershell.pages.dev/assets/screens/power-menu.webp) |
| **Wallpaper** — thumbnails, `Enter` applies<br>![Wallpaper switcher panel](https://reckonershell.pages.dev/assets/screens/wallpaper.webp) | **btop++** — full desktop<br>![btop++ across the Reckoner desktop](https://reckonershell.pages.dev/assets/screens/btop.webp) |

### Themes

![Reckoner desktop in the Reckoner Default theme with the theme switcher open over the rockman wallpaper](https://reckonershell.pages.dev/assets/themes/gruvbox.webp)

| | |
|---|---|
| **Catppuccin Mocha** — soft pastels on deep indigo<br>![Reckoner desktop in the Catppuccin Mocha theme](https://reckonershell.pages.dev/assets/themes/catppuccin.webp) | **Everforest** — forest greens and warm parchment<br>![Reckoner desktop in the Everforest theme](https://reckonershell.pages.dev/assets/themes/everforest.webp) |
| **Nord** — arctic blues and cool slate<br>![Reckoner desktop in the Nord theme](https://reckonershell.pages.dev/assets/themes/nord.webp) | **Mono** — black, white and shades of grey<br>![Reckoner desktop in the Mono theme](https://reckonershell.pages.dev/assets/themes/mono.webp) |

## Included

- **Hyprland** — Lua config, Dwindle tiling, keybinds, window rules, media keys
- **Quickshell** — gruvbox bar, right-edge panels (launcher, system menu, clipboard, calendar, wifi, audio, notifications, media, wallpaper switcher, theme switcher), wallpaper
- **Themes** — Reckoner Default (gruvbox), Catppuccin Mocha, Everforest, Nord, Mono; switch with `SUPER + G` or `~/.config/hypr/theme.sh <name>` (palettes in `hypr/themes/`; per-theme wallpapers in `~/.config/quickshell/wallpapers/<theme>/`). Themes also recolor kitty, starship, btop, fastfetch, Hyprland borders, the bar logo, GTK 3/4 apps (`gtk-3.0/4.0/colors.css`) and Qt/KDE apps via a generated KDE color scheme. Switching theme also restores that theme's last-used wallpaper
- **Defaults** — Dolphin file manager, Zen browser, Zed editor, feh images, mpv video, audacious audio (tracked in `mimeapps.list`)
- **Kitty** — Reckoner Default theme, 25% transparency, transparent TUI backgrounds
- **btop** — Gruvbox config for terminal resource monitoring
- **fastfetch** — mascot ASCII logo (custom half-block render) and system info
- **Starship** — gruvbox prompt (works in any shell; fish setup below)

## Layout

```text
hypr/       Hyprland config, helper scripts, theme.sh and themes/
quickshell/ Bar, right-edge panels, launcher, and theme
kitty/      Kitty config and theme
starship/   Starship prompt config
btop/       btop config
fastfetch/  fastfetch config and ASCII mascot
mimeapps.list  default applications (synced to ~/.config)
systemd/    cliphist clipboard-history user service
```

## Install

Arch Linux only, from the repo root:

```bash
./install.sh                 # packages + configs + cliphist service
./install.sh --dry-run       # preview every action, change nothing
./install.sh --no-packages   # skip pacman (configs only)
```

The installer installs the runtime packages (all official repos — Hyprland,
Quickshell, kitty, NetworkManager, PipeWire/WirePlumber, cliphist,
wl-clipboard, libnotify, playerctl, brightnessctl, hyprshot/grim/slurp,
noctalia, JetBrains Mono fonts), backs up any existing configs to
`~/.local/state/rice-backup/`, mirrors `hypr/ quickshell/ kitty/` via
`./sync.sh` (live-only files like `emoji-favorites.txt` are preserved), and
enables the `cliphist` user service. Then log into a Hyprland session.

## Starship (any shell)

The prompt config is synced to `~/.config/starship/starship.toml`. Activate it in
your shell init, e.g. fish (`~/.config/fish/config.fish`):

```fish
starship init fish | source
```

or zsh / bash: `eval "$(starship init zsh)"` / `eval "$(starship init bash)"`.

## Main keybinds

- `SUPER + RETURN` — Kitty
- `SUPER + SPACE` — toggle the Quickshell app launcher (`Ctrl + F` inside pins/unpins the selected app)
- `SUPER + ESCAPE` — toggle the Quickshell system menu
- `SUPER + E` — emoji picker
- `SUPER + C` — clipboard history
- `SUPER + M` — calendar, `SUPER + N` — notifications, `SUPER + W` — wifi, `SUPER + A` — audio
- `SUPER + G` — theme switcher
- `SUPER + 1..5` — switch workspace
- `SUPER + SHIFT + 1..5` — move window to workspace
- `PRINT` — toggle screenshot region selector
- `SUPER + .` — dismiss all notifications

Application launchers (browser, editor, files, music) are deliberately not
bound out of the box. Add your own in `~/.config/hypr/hyprland.lua`.

## Reckoner OS (alpha)

`making.sh` is a full-disk installer that runs from the Arch live ISO and ends
in a bootable Reckoner OS system: UEFI, systemd-boot, 2 GiB ESP + ext4 root,
one user, NetworkManager, `ly`, fish, Hyprland and Quickshell.

```bash
./making.sh --dry-run   # preview the plan, change nothing
sudo ./making.sh        # from the Arch live ISO (already root)
```

To build the live ISO:

```bash
sudo pacman -S --needed archiso qemu-full edk2-ovmf
sudo mkarchiso -v -w /var/tmp/reckoner-work -o out/ archiso/reckoner
```

The ISO autostarts the installer on tty1 (`reckoner-install` to run it again).
It is an **alpha**: test in a disposable VM, not on a disk you care about.

## Website

Live at <https://reckonershell.pages.dev>. All screenshots above come from the site.

The landing page lives in `website/` — static HTML/CSS/JS, no build step:

```bash
python3 -m http.server -d website 8000
```

## License

MIT. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
