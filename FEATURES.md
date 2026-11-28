# Features Showcase

A visual tour of the desktop environment and custom modifications.

## Desktop & Auto-Hide Top Bar
- Custom `Bar.qml` with hover-reveal, lock toggle (`barLocked`), `WlrLayer.Overlay`, smooth cubic-bezier animation, and dynamic input masking.

![Desktop](screenshots/desktop.png)

## Wallpaper Changer (Static + Live `.mp4` Wallpapers)
- Triggered with `Super + Shift + W`.
- Supports `.jpg`, `.jpeg`, `.png`, `.webp`, and live video wallpapers (`.mp4`, `.webm`, `.mkv`, `.mov`) via `ffmpegthumbnailer` + `crop-video.py` + `QT_MEDIA_BACKEND=ffmpeg`.
- Includes 14 pre-bundled wallpapers in `wallpapers/` installed to `~/Pictures/Wallpapers/`.

![Wallpaper Changer](screenshots/wallpapers.png)

## Workspace Overview (`Super + Tab`)
- Powered by the `quickshell/overview` daemon and `overview-toggle.sh` IPC script.

![Workspace Overview](screenshots/overview.png)

## App Launcher (`Super`)
![App Launcher](screenshots/launcher.png)

## Bottom Deck Dashboard (`Super + Space`)
![Deck Dashboard](screenshots/deck.png)

## Quick Settings (`Super + N`)
![Quick Settings](screenshots/quick.png)

## Shell Settings (`Super + I`)
![Settings](screenshots/settings.png)

## Clipboard History (`Super + V`)
![Clipboard](screenshots/clipboard.png)

## Charms: Emoji, Kaomoji & Symbols (`Super + .`)
![Charms](screenshots/charms.png)

## Power & Session Menu (`Super + Escape`)
![Power Menu](screenshots/power.png)
