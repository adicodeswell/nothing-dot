# nothing-dot — Arch Linux Hyprland + Quickshell Dotfiles

Personal Arch Linux desktop rice built on **Hyprland (Lua)** + **Quickshell (`glyph` shell & `overview` switcher)** + **Kitty** + **Fish** + **Starship** + **SDDM**, featuring custom shortcuts, a minimal pill top bar, Nothing OS-inspired dot-matrix shaders for both static and live `.mp4` wallpapers, and a one-command installer & backup workflow.

![Desktop Live Wallpaper](screenshots/desktop.gif)

> Full visual tour in **[FEATURES.md](FEATURES.md)** and exhaustive binding list in **[KEYBINDS.md](KEYBINDS.md)**.

---

## Highlights & Customizations

- **Minimal Auto-Hide Top Bar ([`Bar.qml`](config/quickshell/glyph/bar/Bar.qml))**:
  - Seamless monochrome pill design with hover-reveal and borderless lock/auto-hide toggle (`barLocked`).
  - Left pill button linked directly to **`Super + \``** (`special:music` / Spotify): shows solid pill when Spotify is visible, translucent occupied pill when running in the background (bright icon when playing), and toggles/launches `spotify-launcher` on click.
  - Live workspace app icons and occupied-workspace scroll cycling (`e-1` / `e+1`).
- **Custom Home Screen ([`Home.qml`](config/quickshell/glyph/home/Home.qml))**:
  - Compact Doto clock (`160px`) and 4-row scaled Bento widget grid (`buds`, `cpu`, `ram`, `system`, `player`, `cat`, `gpu`, `weather`, `disk`).
- **Filtered Static & Live Video Wallpapers (`Super + Shift + W`)**:
  - Supports `.jpg`, `.jpeg`, `.png`, `.webp`, and live `.mp4`/`.webm`/`.mkv`/`.mov` wallpapers via `QtMultimedia` (`QT_MEDIA_BACKEND=ffmpeg`), `ffmpegthumbnailer`, and `crop-video.py`.
  - Real-time GLSL fragment shader ([`wall.frag`](config/quickshell/glyph/components/shaders/wall.frag)) applies **`dots`**, **`vivid`**, **`mono`**, **`color`**, **dot pitch**, and **brightness (`light`)** uniformly to both static images and playing `.mp4` videos.
- **Workspace Overview (`Super + Tab`)**: Self-contained `quickshell/overview` daemon + [`overview-toggle.sh`](config/hypr/scripts/overview-toggle.sh).
- **Bundled Screen Recorder (`recorder-toggle`)**: Screen/region recording keybinds powered by [`recorder-toggle`](config/hypr/scripts/recorder-toggle) + `gpu-screen-recorder`.
- **Conflict-Aware Installer & One-Command Backup ([`install.sh`](install.sh))**: Preflight system conflict detection, automatic backups, and `--backup` to sync live UI state (`glyph.json`, `rules.json`) + commit + push to GitHub.

---

## Shortcuts

All shortcuts live in [`config/hypr/variables.lua`](config/hypr/variables.lua) and [`config/hypr/hyprland/keybinds.lua`](config/hypr/hyprland/keybinds.lua).

### Overlays & Shell

| Shortcut | Action |
| :--- | :--- |
| `Super` (tap) | App Launcher |
| `Super + Tab` | Workspace Overview |
| `Super + Space` | Bottom Deck Dashboard |
| `Super + Shift + W` | Wallpaper Picker (`Tab`: mode, `↑↓`: dot size, `Shift+↑↓`: light) |
| `Super + I` | Shell Settings |
| `Super + N` / `Super + A` | Quick Settings |
| `Super + V` | Clipboard History (`cliphist`) |
| `Super + .` (Period) | Charms (Emoji / Kaomoji / Symbols) |
| `Super + P` | VPN Panel (Clash Verge) |
| `Super + L` | Lock Screen (`Super + Alt + L` to force-restore lock) |
| `Super + Escape` / `Ctrl + Alt + Delete` | Power / Session Menu |

### Apps & Special Workspaces (Scratchpads)

| Shortcut | Action |
| :--- | :--- |
| `Super + Return` / `Super + KP_Enter` | Terminal (`kitty` + `fish`) |
| `Super + W` | Browser (`firefox`) |
| `Super + Shift + K` | Editor (`code`) |
| `Super + E` | File Manager (`thunar`) |
| `Ctrl + Alt + V` | Audio Settings (`pavucontrol`) |
| `Super + \`` (grave) | Toggle **Spotify** (`special:music` — clears stale locks automatically) |
| `Super + M` | Toggle **WhatsApp** (`special:communication` in Firefox) |
| `Super + R` | Toggle **Planify** (`special:todo`) |
| `Super + S` | Toggle general scratchpad (`special:special`) |
| `Ctrl + Shift + Escape` | Toggle System Monitor (`btop` in `special:sysmon`) |

### Windows & Workspaces

| Shortcut | Action |
| :--- | :--- |
| `Super + Q` | Close active window |
| `Super + F` | Fullscreen |
| `Super + D` | Bordered / maximized fullscreen |
| `Super + Alt + Space` | Toggle floating |
| `Super + Shift + P` | Pin floating window |
| `Super + Alt + \` | Picture-in-Picture |
| `Super + Arrow Keys` | Move focus (`Super + Shift + Arrows` to move, `Super + Alt + Arrows` to resize) |
| `Super + Z` / `Super + X` | Drag / Resize window (`Super + LMB/RMB` also works) |
| `Ctrl + Super + \` | Center floating window (`+ Alt` to resize 55% × 70% & center) |
| `Super + 1..0` | Switch to workspace `1..10` (`Super + Shift + 1..0` moves window) |
| `Super + Scroll` / `Super + Page_Up/Down` | Cycle occupied workspaces (`e-1` / `e+1`) |
| `Super + Comma` / `Super + U` | Toggle group / Ungroup (`Alt + Tab` cycles group) |

### Screenshots, Recording & Hardware

| Shortcut | Action |
| :--- | :--- |
| `Print` / `Super + Shift + S` | Interactive screenshot (copy to clipboard) |
| `Ctrl + Super + Shift + S` | Interactive screenshot (save to file) |
| `Super + Alt + R` | Record screen with audio (`Ctrl + Alt + R` without audio) |
| `Super + Shift + Alt + R` | Record selected region |
| `Super + Shift + C` | Color picker (`hyprpicker -a`) |
| `Super + Shift + U` | Kill clicked window (`hyprctl kill`) |
| `XF86AudioRaiseVolume / LowerVolume / Mute` | Volume up to 150% & mute (`Super + Shift + M` also mutes) |
| `XF86MonBrightnessUp / Down` | Display brightness |

---

## Static Wallpapers

All **34 static wallpapers** (plus **7 live `.mp4` loops** in [`wallpapers/`](wallpapers/)) are bundled and copied automatically to `~/Pictures/Wallpapers/` by `install.sh`. Press `Super + Shift + W` to browse and preview any wallpaper with `dots`, `vivid`, `mono`, or `color` filters.

### Artwork & Illustrations

<table>
  <tr>
    <td align="center" width="33%"><img src="wallpapers/naive-inkgirl.png" alt="naive-inkgirl"/><br/><sub><code>naive-inkgirl.png</code></sub></td>
    <td align="center" width="33%"><img src="wallpapers/naive-lofi_cat.png" alt="naive-lofi_cat"/><br/><sub><code>naive-lofi_cat.png</code></sub></td>
    <td align="center" width="33%"><img src="wallpapers/blapples-animewall.png" alt="blapples-animewall"/><br/><sub><code>blapples-animewall.png</code></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="wallpapers/aurora-cabin-snowfall-3840x2160.png" alt="aurora-cabin-snowfall"/><br/><sub><code>aurora-cabin-snowfall-3840x2160.png</code></sub></td>
    <td align="center"><img src="wallpapers/ancient-mac-vs-knight-6.png" alt="ancient-mac-vs-knight-6"/><br/><sub><code>ancient-mac-vs-knight-6.png</code></sub></td>
    <td align="center"><img src="wallpapers/ancient-mac-vs-knight-7.png" alt="ancient-mac-vs-knight-7"/><br/><sub><code>ancient-mac-vs-knight-7.png</code></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="wallpapers/NoteGPT_Image_20260626013433%282%29.png" alt="NoteGPT_Image"/><br/><sub><code>NoteGPT_Image_20260626013433(2).png</code></sub></td>
    <td align="center"><img src="wallpapers/Firefly%281%29.jpg" alt="Firefly"/><br/><sub><code>Firefly(1).jpg</code></sub></td>
    <td align="center"><img src="wallpapers/75rzti45kcih1.jpeg" alt="75rzti45kcih1"/><br/><sub><code>75rzti45kcih1.jpeg</code></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="wallpapers/765d4ab84d3609432554d5ef5e0df07a.jpg" alt="765d4ab84d3609432554d5ef5e0df07a"/><br/><sub><code>765d4ab84d3609432554d5ef5e0df07a.jpg</code></sub></td>
    <td align="center"><img src="wallpapers/wallpaperflare.com_wallpaper.jpg" alt="wallpaperflare"/><br/><sub><code>wallpaperflare.com_wallpaper.jpg</code></sub></td>
    <td align="center"><img src="wallpapers/wallhaven-3kxgm9.png" alt="wallhaven-3kxgm9"/><br/><sub><code>wallhaven-3kxgm9.png</code></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="wallpapers/wallhaven-3q7ewv.png" alt="wallhaven-3q7ewv"/><br/><sub><code>wallhaven-3q7ewv.png</code></sub></td>
    <td align="center"><img src="wallpapers/wallhaven-6lexq6.png" alt="wallhaven-6lexq6"/><br/><sub><code>wallhaven-6lexq6.png</code></sub></td>
    <td align="center"><img src="wallpapers/wallhaven-k78ww6.png" alt="wallhaven-k78ww6"/><br/><sub><code>wallhaven-k78ww6.png</code></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="wallpapers/wallhaven-mlrl3y.jpg" alt="wallhaven-mlrl3y"/><br/><sub><code>wallhaven-mlrl3y.jpg</code></sub></td>
    <td align="center"><img src="wallpapers/wallhaven-vgj98p.jpg" alt="wallhaven-vgj98p"/><br/><sub><code>wallhaven-vgj98p.jpg</code></sub></td>
    <td align="center"><img src="wallpapers/wallhaven-y89dyg.jpg" alt="wallhaven-y89dyg"/><br/><sub><code>wallhaven-y89dyg.jpg</code></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="wallpapers/wallhaven-yjl8mk.jpg" alt="wallhaven-yjl8mk"/><br/><sub><code>wallhaven-yjl8mk.jpg</code></sub></td>
    <td align="center"><img src="wallpapers/wallhaven-zme9mw.png" alt="wallhaven-zme9mw"/><br/><sub><code>wallhaven-zme9mw.png</code></sub></td>
    <td></td>
  </tr>
</table>

### Theme-Matched Minimalist Wallpapers

<table>
  <tr>
    <td align="center" width="33%"><img src="wallpapers/05.%20Graphite%20Mono.png" alt="05. Graphite Mono"/><br/><sub><code>05. Graphite Mono.png</code></sub></td>
    <td align="center" width="33%"><img src="wallpapers/06.%20Graphite%20Mono.png" alt="06. Graphite Mono"/><br/><sub><code>06. Graphite Mono.png</code></sub></td>
    <td align="center" width="33%"><img src="wallpapers/08.%20Graphite%20Mono.jpg" alt="08. Graphite Mono"/><br/><sub><code>08. Graphite Mono.jpg</code></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="wallpapers/28.%20Graphite%20Mono.jpg" alt="28. Graphite Mono"/><br/><sub><code>28. Graphite Mono.jpg</code></sub></td>
    <td align="center"><img src="wallpapers/01.%20Dracula.png" alt="01. Dracula"/><br/><sub><code>01. Dracula.png</code></sub></td>
    <td align="center"><img src="wallpapers/03.%20Dracula.png" alt="03. Dracula"/><br/><sub><code>03. Dracula.png</code></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="wallpapers/05.%20Dracula.png" alt="05. Dracula"/><br/><sub><code>05. Dracula.png</code></sub></td>
    <td align="center"><img src="wallpapers/01.%20Monokai.jpg" alt="01. Monokai"/><br/><sub><code>01. Monokai.jpg</code></sub></td>
    <td align="center"><img src="wallpapers/03.%20Monokai.jpg" alt="03. Monokai"/><br/><sub><code>03. Monokai.jpg</code></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="wallpapers/04.%20Monokai.png" alt="04. Monokai"/><br/><sub><code>04. Monokai.png</code></sub></td>
    <td align="center"><img src="wallpapers/01.%20Scarlet%20Night.jpg" alt="01. Scarlet Night"/><br/><sub><code>01. Scarlet Night.jpg</code></sub></td>
    <td align="center"><img src="wallpapers/03.%20Scarlet%20Night.png" alt="03. Scarlet Night"/><br/><sub><code>03. Scarlet Night.png</code></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="wallpapers/01.%20Quiet%20Sun.png" alt="01. Quiet Sun"/><br/><sub><code>01. Quiet Sun.png</code></sub></td>
    <td align="center"><img src="wallpapers/11.%20Ros%C3%A9%20Pine.jpg" alt="11. Rosé Pine"/><br/><sub><code>11. Rosé Pine.jpg</code></sub></td>
    <td></td>
  </tr>
</table>

---

## Quick Install & Backup (Arch Linux)

```bash
git clone git@github.com:adicodeswell/nothing-dot.git ~/nothing-dot
cd ~/nothing-dot

# 1. Dry-run check for missing packages and potential system conflicts
./install.sh --check

# 2. Full install (packages, services, symlinks, wallpapers, default state, SDDM theme)
./install.sh
```

Other installer & backup commands:

```bash
./install.sh --with telegram,spotify,clash  # install optional extras non-interactively
./install.sh --links                        # symlinks + wallpapers + default state only
./install.sh --sddm                         # install/update SDDM glyph login theme
./install.sh --sync-state                   # copy live glyph.json & rules.json into config/state/
./install.sh --backup "update config"       # sync state, commit all changes, and push to GitHub
```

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

`install.sh` runs a preflight check (`--check`) before installing to prevent package/service overlaps on existing Arch setups:

1. **Power Management (`power-profiles-daemon` vs `tlp` / `tuned` / `auto-cpufreq`)**: Skips `power-profiles-daemon` if a conflicting daemon is installed or enabled.
2. **Audio (`pipewire-pulse` vs `pulseaudio`)**: Removes conflicting `pulseaudio-*` modules before installing `pipewire-pulse` + `wireplumber`.
3. **Display Manager (`sddm` vs `gdm` / `lightdm` / `ly` / `greetd`)**: Leaves any already-enabled display manager untouched.
4. **Notification Daemons (`dunst` / `mako` / `swaync`)**: Warns if another notification daemon is installed (Quickshell `glyph` provides its own).
5. **XDG Desktop Portals**: Uses `xdg-desktop-portal-hyprland` + `xdg-desktop-portal-gtk` and warns if overlapping portals are present.
6. **Qt6 Multimedia & Video Wallpapers**: Installs `qt6-multimedia`, `qt6-multimedia-ffmpeg`, `ffmpeg`, `ffmpegthumbnailer`, and `python-pillow`.
7. **Safe Config Backups**: Existing files in `~/.config` are moved to `~/.dots-backup-<date>/` before symlinking.
