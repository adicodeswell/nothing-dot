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
| `Super + Shift + W` | Wallpaper Changer (static & `.mp4` live wallpapers) |
| `Super + V` | Clipboard History |
| `Super + .` (Period) | Charms (Emoji / Kaomoji / Symbols) |
| `Super + P` | VPN Panel (Clash Verge) |
| `Super + Escape` / `Ctrl + Alt + Delete` | Power / Session Menu |
| `Super + L` | Lock Screen |

## Workspaces & Navigation
| Keybind | Action |
| :--- | :--- |
| `Super + 1..0` | Switch to workspace `1..10` (press again to toggle previous) |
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
| `Super + M` | Toggle Music workspace (`spotify-launcher`) |
| `Super + D` | Toggle Communication workspace (`Telegram`) |
| `Super + R` | Toggle Todo workspace |

## Window Management
| Keybind | Action |
| :--- | :--- |
| `Super + Q` | Close active window |
| `Super + F` | Fullscreen |
| `Super + Alt + F` | Bordered fullscreen |
| `Super + Alt + Space` | Toggle floating |
| `Super + Left-Click` / `Super + Shift + Left-Click` | Drag / Resize window |
| `Super + Right-Click` | Resize window |
| `Ctrl + Super + \` | Center floating window |
| `Ctrl + Super + Alt + \` | Resize floating window to 55% × 70% |
| `Super + Arrow Keys` | Move focus |
| `Super + Alt + Arrow Keys` | Resize active window |

## Applications
| Keybind | Action |
| :--- | :--- |
| `Super + Return` / `Super + KP_Enter` | Terminal (`kitty` + `fish`) |
| `Super + Shift + B` | Browser (`zen-browser`) |
| `Super + Shift + T` | File Manager (`thunar`) |
| `Ctrl + Alt + V` | Audio Settings (`pavucontrol`) |

## Screenshots, Recording & Hardware
| Keybind | Action |
| :--- | :--- |
| `Print` / `Super + Shift + S` | Screenshot (interactive, copy to clipboard) |
| `Ctrl + Super + Shift + S` | Screenshot (save to file) |
| `Super + Alt + R` | Screen record (with audio) |
| `Ctrl + Alt + R` | Screen record (no audio) |
| `Super + Shift + Alt + R` | Screen record region |
| `XF86MonBrightnessUp / Down` | Screen brightness |
| `XF86AudioRaiseVolume / LowerVolume / Mute` | Volume & mute |
| `Lid Switch` (close / open) | Lock on close / DPMS on open |
