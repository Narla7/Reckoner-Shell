# Reckoner website

Static one-page site for Reckoner. No build step, no framework, no external
requests.

```bash
python3 -m http.server 8000
# http://localhost:8000  (run this from the site directory)
```

## What is here

```text
index.html        hero, theme showcase, screenshot gallery, shell, install
styles.css        five palettes (theme tokens), layout, responsive frames, reduced motion
app.js            site theme switcher, matrix rain, glitches, cursor, gallery, copy, scroll
health            plain-text endpoint for the preview health check
assets/
  themes/         clean 1600x900 WebP captures, one per theme, ThemeSwitcher open
  screens/        clean 1600x900 WebP screenshots of the twelve panels
  og.png          social preview card
  arch.svg        favicon / mark
  fonts/          JetBrains Mono woff2 (OFL, see OFL.txt)
```

## Themes

The site ships the same five themes as the desktop (`hypr/themes/*.sh`):
Reckoner Default (gruvbox), Catppuccin Mocha, Everforest, Nord, and Mono. The
palette tokens live in `styles.css` under `:root` and `:root[data-theme="..."]`;
the theme switcher bar and the theme cards in the Themes section (placed after
the panel gallery) apply a theme by setting `data-theme` on `<html>`. GitHub is
emphasized in the header CTA, the primary hero action, and the install section
banner.

- The chosen theme is saved in `localStorage` under `reckoner-site-theme` and
  restored before the stylesheet loads to avoid a flash.
- Switching updates the page palette, the hero screenshot and caption, the
  matrix-rain colors, and `<meta name="theme-color">`.
- Theme chips are buttons in a labelled group (`aria-pressed` reflects the
  active theme); the showcase cards are buttons with the same state, and a
  screen-reader status line announces changes.
- With JavaScript disabled the page renders Reckoner Default; no content is
  hidden.

## Screenshots

The gallery shows all thirteen panels; the theme showcase shows the same live
1920x1080 session captured in each theme with `ThemeSwitcher.qml` open and a
different theme wallpaper. Captures were downscaled to 1600x900 WebP.

- The twelve panel shots in `assets/screens/` are cleaned of the OpenCode
  window and have personal data redacted (Wi-Fi names, clipboard URLs).
- The theme captures in `assets/themes/` show only the desktop, bar, wallpaper,
  and theme switcher; the media title in the bar was painted out.

Content reveals once as it enters the viewport. Screenshot changes are
preloaded, and the panel index scrolls horizontally on small screens. A
throttled matrix canvas, short heading glitches, and scanlines decorate the
existing sections. Fine pointers get a square cursor, ASCII trail, action
labels, and magnetic buttons. The rain is static and the cursor and other
motion are removed under `prefers-reduced-motion`.

The shell is v1.0.0. Reckoner OS is marked "coming soon" with a contributors
link; no OS build or ISO details are published on the site yet.

Deploy the contents of this directory (in the main repo, `website/`) to any static host; `index.html` is the entry.
