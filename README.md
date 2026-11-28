# nothing-dot — Arch Linux Hyprland + Quickshell Dotfiles

A complete, customized Arch Linux desktop configuration built on Hyprland (Lua) + Quickshell (`glyph` shell + `overview` workspace switcher) + Kitty + Fish + Starship + SDDM, packaged with a conflict-aware installer and pre-bundled static & live `.mp4` wallpapers.

![Desktop Live Wallpaper](screenshots/desktop.gif)

> See **[FEATURES.md](FEATURES.md)** for full-size screenshots of every overlay and **[KEYBINDS.md](KEYBINDS.md)** for the complete keybindings table.

---

## Quick Install (Arch Linux)

```bash
git clone git@github.com:adicodeswell/nothing-dot.git ~/nothing-dot
cd ~/nothing-dot

# 1. Recommended: Dry-run check for missing packages and potential system conflicts
./install.sh --check

# 2. Full install (packages, services, symlinks, wallpapers, SDDM theme)
./install.sh
```

Other installer modes:
- `./install.sh --with telegram,spotify,clash` — install with optional extras non-interactively
- `./install.sh --links` — create symlinks & install wallpapers/default state only (backs up existing configs to `~/.dots-backup-<timestamp>/`)
- `./install.sh --sddm` — install/update only the SDDM `glyph` login theme
- `./install.sh --sync-state` — sync live `glyph.json` & `rules.json` into `config/state/`
- `./install.sh --backup [msg]` — sync live state, commit all changes, and push to GitHub

---

## Highlights & Customizations

- **Auto-Hide / Lockable Top Bar (`Bar.qml`)**: Hover-reveal with `barLocked` toggle, `WlrLayer.Overlay`, smooth animations, and dynamic input masking.
- **Super Key App Launcher (`Super` tap)**: Summons the app launcher & search overlay cleanly from anywhere.
- **Workspace Overview (`Super + Tab`)**: Self-contained `quickshell/overview` daemon + `overview-toggle.sh` IPC toggle.
- **Occupied Workspace Cycling (`Super + Mouse Scroll` / `Super + Page_Up/Page_Down`)**: Uses native Hyprland `e-1` / `e+1` dispatchers.
- **Live Video & Static Wallpapers (`Super + Shift + W`)**: Supports `.mp4`, `.webm`, `.mkv`, `.mov`, and images via `crop-video.py`, `ffmpegthumbnailer`, and `QT_MEDIA_BACKEND=ffmpeg`. Includes 14 wallpapers in `wallpapers/` copied to `~/Pictures/Wallpapers/` (`cp -n`).
- **Terminal & Shell**: `kitty` (`shell fish`), `starship`, `fastfetch`, `btop`, `cava`, `qtengine`, GTK 3/4 dark CSS, `JetBrainsMono Nerd Font`, and `sddm` `glyph` theme.

---

## Feature Previews

| App Launcher (`Super` tap) | Wallpaper Changer (`Super + Shift + W`) |
| :---: | :---: |
| ![App Launcher](screenshots/launcher.png) | ![Wallpapers](screenshots/wallpapers.png) |

| Workspace Overview (`Super + Tab`) | Bottom Deck (`Super + Space`) |
| :---: | :---: |
| ![Overview](screenshots/overview.png) | ![Deck](screenshots/deck.png) |

| Quick Settings (`Super + N`) | Shell Settings (`Super + I`) |
| :---: | :---: |
| ![Quick Settings](screenshots/quick.png) | ![Settings](screenshots/settings.png) |

| Clipboard History (`Super + V`) | Charms (`Super + .`) |
| :---: | :---: |
| ![Clipboard](screenshots/clipboard.png) | ![Charms](screenshots/charms.png) |

---

## Dependencies & Conflict Prevention

`install.sh` runs a preflight check (`--check`) before installing to prevent package/service overlaps that could break an existing Arch setup:

1. **Power Management (`power-profiles-daemon` vs `tlp` / `tuned` / `auto-cpufreq`)**:
   - Skips `power-profiles-daemon` if `tlp`, `tuned`, `tuned-ppd`, or `auto-cpufreq` is already installed or enabled.
2. **Audio (`pipewire-pulse` vs `pulseaudio`)**:
   - Removes conflicting `pulseaudio-*` modules before installing `pipewire-pulse` + `wireplumber`. Answer `y` if `pacman` prompts to replace `pulseaudio`.
3. **Display Manager (`sddm` vs `gdm` / `lightdm` / `ly` / `greetd`)**:
   - If another display manager is already enabled, `install.sh` will **not** overwrite `/etc/systemd/system/display-manager.service`.
4. **Notification Daemons (`dunst` / `mako` / `swaync`)**:
   - Quickshell `glyph` provides its own notification daemon. `install.sh` warns if `dunst`, `mako`, or `swaync` is installed so they don't overlap.
5. **XDG Desktop Portals**:
   - Uses `xdg-desktop-portal-hyprland` + `xdg-desktop-portal-gtk` and warns if `xdg-desktop-portal-wlr` or `xdg-desktop-portal-gnome` is present.
6. **Qt6 Multimedia & Video Wallpapers**:
   - Includes `qt6-multimedia`, `qt6-multimedia-ffmpeg`, `ffmpeg`, `ffmpegthumbnailer`, and `python-pillow`.
7. **Safe Config Backups**:
   - Existing files/directories in `~/.config` are moved to `~/.dots-backup-<date>/` before symlinking.
