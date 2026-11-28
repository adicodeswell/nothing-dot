# Keybindings Reference

All keybindings are defined in [`config/hypr/variables.lua`](config/hypr/variables.lua) and [`config/hypr/hyprland/keybinds.lua`](config/hypr/hyprland/keybinds.lua).

## Shell & Overlays
| Keybind | Action |
| :--- | :--- |
| `Super` (tap) | App Launcher |
| `Super + Tab` | Workspace Overview (`overview` daemon) |
| `Super + Space` | Bottom Deck Dashboard (`Altar`) |
| `Super + I` | Shell Settings (`Prefs`) |
| `Super + N` | Quick Settings (`Ward`) |
| `Super + A` | Quick Settings toggle |
| `Super + Shift + W` | Wallpaper Changer (static & `.mp4` live wallpapers + filters) |
| `Super + V` | Clipboard History |
| `Super + .` (Period) | Charms (Emoji / Kaomoji / Symbols) |
| `Super + P` | VPN Panel (Clash Verge) |
| `Super + Escape` / `Ctrl + Alt + Delete` | Power / Session Menu |
| `Super + L` | Lock Screen |
| `Super + Alt + L` | Force-restore Lock Screen |

## Workspaces & Navigation
| Keybind | Action |
| :--- | :--- |
| `Super + 1..0` | Switch to workspace `1..10` |
| `Super + Mouse Scroll` | Cycle through occupied workspaces (`e-1` / `e+1`) |
| `Super + Page_Up / Page_Down` | Cycle through occupied workspaces (`e-1` / `e+1`) |
| `Ctrl + Super + Mouse Scroll` | Switch workspace group (`-10` / `+10`) |
| `Super + Shift + 1..0` | Move active window to workspace `1..10` |
| `Super + Alt + Mouse Scroll` | Move active window to workspace `-1` / `+1` |
| `Super + Alt + Page_Up / Page_Down` | Move active window to workspace `-1` / `+1` |

## Special Workspaces (Scratchpads)
| Keybind | Action |
| :--- | :--- |
| `Super + S` | Toggle general scratchpad |
| `Super + \`` (grave) | Toggle Music workspace (`spotify-launcher`) |
| `Super + M` | Toggle Communication workspace (`WhatsApp` in Firefox) |
| `Super + R` | Toggle Todo workspace (`planify`) |
| `Ctrl + Shift + Escape` | Toggle System Monitor (`btop`) |

## Window Management
| Keybind | Action |
| :--- | :--- |
| `Super + Q` | Close active window |
| `Super + F` | Fullscreen |
| `Super + D` | Bordered / maximized fullscreen |
| `Super + Alt + Space` | Toggle floating |
| `Super + Shift + P` | Pin floating window |
| `Super + Alt + \` | Picture-in-Picture |
| `Super + Left-Click` / `Super + Shift + Left-Click` / `Super + X` / `Super + Z` | Resize / Move window |
| `Super + Right-Click` | Resize window |
| `Ctrl + Super + \` | Center floating window |
| `Ctrl + Super + Alt + \` | Resize floating window to 55% × 70% & center |
| `Super + Arrow Keys` | Move focus |
| `Super + Shift + Arrow Keys` | Move window |
| `Super + Alt + Arrow Keys` | Resize active window |

## Applications
| Keybind | Action |
| :--- | :--- |
| `Super + Return` / `Super + KP_Enter` | Terminal (`kitty` + `fish`) |
| `Super + W` | Browser (`firefox`) |
| `Super + Shift + K` | Editor (`code`) |
| `Super + E` | File Manager (`thunar`) |
| `Ctrl + Alt + V` | Audio Settings (`pavucontrol`) |

## Screenshots, Recording & Hardware
| Keybind | Action |
| :--- | :--- |
| `Print` / `Super + Shift + S` | Screenshot (interactive, copy to clipboard) |
| `Ctrl + Super + Shift + S` | Screenshot (save to file) |
| `Super + Alt + R` | Screen record (with audio) |
| `Ctrl + Alt + R` | Screen record (no audio) |
| `Super + Shift + Alt + R` | Screen record region |
| `Super + Shift + C` | Color picker (`hyprpicker -a`) |
| `Super + Shift + U` | Kill clicked window (`hyprctl kill`) |
| `XF86MonBrightnessUp / Down` | Screen brightness |
| `XF86AudioRaiseVolume / LowerVolume / Mute` / `Super + Shift + M` | Volume (up to 150%) & mute |
| `Lid Switch` (close / open) | Lock on close / DPMS on open |
