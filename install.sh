#!/usr/bin/env bash
# Arch Linux Hyprland + Quickshell (glyph + overview) dotfiles installer.
#   ./install.sh                   Check conflicts, install packages + services + symlinks + SDDM theme
#   ./install.sh --check           Dry-run: report missing packages and potential system conflicts only
#   ./install.sh --with telegram   Install with optional extras (telegram, spotify, clash) without prompt
#   ./install.sh --links           Create symlinks only (backs up existing configs)
#   ./install.sh --sddm            Install/update SDDM glyph theme only (requires sudo)
#   ./install.sh --sync-state      Copy live glyph.json & rules.json into config/state/
#   ./install.sh --backup [msg]    Sync state, commit all dotfile changes, and push to GitHub
set -euo pipefail

DOTS="$(cd "$(dirname "$0")" && pwd)"
BACKUP="$HOME/.dots-backup-$(date +%F_%H-%M-%S)"

PACMAN=(
    # Core & build
    base-devel git curl jq python python-pillow
    # Hyprland & session
    hyprland hypridle hyprsunset hyprpicker xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
    sddm quickshell polkit-gnome gnome-keyring geoclue upower xdg-user-dirs
    # Qt6 & multimedia (required by Quickshell glyph, overview, and video wallpapers)
    qt6-5compat qt6-declarative qt6-multimedia qt6-multimedia-ffmpeg qt6-svg qt6-wayland
    # Audio, network, bluetooth
    pipewire pipewire-pulse pipewire-alsa wireplumber networkmanager bluez bluez-utils blueman
    # Utilities, screenshots, video wallpapers, recording
    brightnessctl playerctl wl-clipboard cliphist grim slurp swappy imagemagick libvips libqalculate
    ffmpeg ffmpegthumbnailer gpu-screen-recorder ydotool libnotify trash-cli
    # Terminal & shell
    kitty fish starship fastfetch btop cava eza zoxide direnv
    # Default apps
    firefox thunar pavucontrol planify
    # Fonts, icons, GTK dark base
    ttf-jetbrains-mono-nerd noto-fonts noto-fonts-cjk noto-fonts-emoji papirus-icon-theme adw-gtk-theme
)

AUR=(
    qtengine darkly-bin bibata-cursor-theme-bin
    zen-browser-bin
)

declare -A EXTRA=(
    [telegram]="telegram-desktop"
    [spotify]="spotify-launcher spicetify-cli spicetify-marketplace-bin"
    [clash]="clash-verge-rev-bin"
)

G="config/quickshell/glyph"
LINKS=(
    "config/hypr                                .config/hypr"
    "$G                                         .config/quickshell/glyph"
    "config/quickshell/rice                     .config/quickshell/rice"
    "config/quickshell/overview                 .config/quickshell/overview"
    "config/quickshell/rice/rice                .local/bin/rice"
    "config/hypr/scripts/recorder-toggle        .local/bin/recorder-toggle"
    "config/kitty                               .config/kitty"
    "config/qtengine                            .config/qtengine"
    "$G/term/qtengine.colors                    .config/qtengine.colors"
    "$G/term/starship.toml                      .config/starship.toml"
    "$G/term/fastfetch                          .config/fastfetch"
    "$G/term/btop                               .config/btop"
    "$G/term/cava                               .config/cava"
    "$G/term/gtk-3.0/gtk.css                    .config/gtk-3.0/gtk.css"
    "$G/term/gtk-4.0/gtk.css                    .config/gtk-4.0/gtk.css"
    "config/fish/config.fish                    .config/fish/config.fish"
    "config/fish/functions/fish_greeting.fish   .config/fish/functions/fish_greeting.fish"
    "config/fonts                               .local/share/fonts/glyph"
)

say()  { printf '\e[38;2;215;25;33m●\e[0m %s\n' "$*"; }
warn() { printf '\e[38;2;255;184;108m▲\e[0m %s\n' "$*"; }

SKIP_PPD=0
HAS_OTHER_DM=0

preflight() {
    say "checking system for potential package/service conflicts"

    # 1. Power management conflict: power-profiles-daemon vs tlp / tuned-ppd / auto-cpufreq
    for pkg in tlp tlp-rdw tuned tuned-ppd auto-cpufreq; do
        if pacman -Qq "$pkg" &>/dev/null || systemctl is-enabled -q "$pkg.service" 2>/dev/null; then
            warn "detected '$pkg' (conflicts with power-profiles-daemon); skipping power-profiles-daemon"
            SKIP_PPD=1
            break
        fi
    done

    # 2. Audio conflict: pulseaudio vs pipewire-pulse
    if pacman -Qq pulseaudio &>/dev/null; then
        warn "pulseaudio is installed; pacman will prompt to replace it with pipewire-pulse (answer 'y')"
    fi

    # 3. Display manager overlap
    if [ -L /etc/systemd/system/display-manager.service ]; then
        local dm
        dm="$(basename "$(readlink -f /etc/systemd/system/display-manager.service)")"
        if [ "$dm" != "sddm.service" ]; then
            warn "another display manager is already enabled ($dm); will not overwrite it with sddm"
            HAS_OTHER_DM=1
        fi
    fi

    # 4. Notification daemon overlap
    for nd in dunst mako swaync; do
        if pacman -Qq "$nd" &>/dev/null; then
            warn "'$nd' is installed; Quickshell glyph has a built-in notification daemon — disable '$nd' if notifications overlap"
        fi
    done

    # 5. XDG portal overlap
    for portal in xdg-desktop-portal-wlr xdg-desktop-portal-gnome; do
        if pacman -Qq "$portal" &>/dev/null; then
            warn "'$portal' is installed alongside xdg-desktop-portal-hyprland; remove it if screen sharing or file pickers misbehave"
        fi
    done
}

check_only() {
    preflight
    local missing_pac=() missing_aur=() pkg
    local all_pac=("${PACMAN[@]}")
    [ "$SKIP_PPD" -eq 0 ] && all_pac+=("power-profiles-daemon")

    for pkg in "${all_pac[@]}"; do
        pacman -Qq "$pkg" &>/dev/null || missing_pac+=("$pkg")
    done
    for pkg in "${AUR[@]}"; do
        pacman -Qq "$pkg" &>/dev/null || missing_aur+=("$pkg")
    done

    say "missing pacman packages (${#missing_pac[@]}): ${missing_pac[*]:-none}"
    say "missing AUR packages (${#missing_aur[@]}): ${missing_aur[*]:-none}"
}

extras() {
    local w; EXT=()
    if [ -z "${WITH+x}" ]; then
        say "anything else to install? space-separated, Enter for none"
        for w in "${!EXTRA[@]}"; do printf '  %-9s %s\n' "$w" "${EXTRA[$w]}"; done
        read -rp "  > " WITH || true
    fi
    for w in ${WITH//,/ }; do
        [ -n "${EXTRA[$w]-}" ] || { echo "no such extra: $w (available: ${!EXTRA[*]})"; exit 1; }
        EXT+=(${EXTRA[$w]})
    done
}

packages() {
    say "pacman"
    local pa
    pa=$(pacman -Qq pulseaudio-{bluetooth,jack,lirc,rtp,zeroconf,equalizer,equalizer-ladspa} 2>/dev/null || true)
    [ -z "$pa" ] || sudo pacman -R "$pa"

    local install_pac=("${PACMAN[@]}")
    [ "$SKIP_PPD" -eq 0 ] && install_pac+=("power-profiles-daemon")

    sudo pacman -Syu --needed "${install_pac[@]}"

    if ! command -v yay >/dev/null; then
        say "yay"
        local tmp; tmp="$(mktemp -d)"
        git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
        (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
        rm -rf "$tmp"
    fi

    say "aur"
    yay -S --needed --noconfirm "${AUR[@]}" || warn "aur: some packages failed, see above"
    [ ${#EXT[@]} -eq 0 ] || yay -S --needed --noconfirm "${EXT[@]}" || warn "extras: some packages failed, see above"
}

services() {
    say "services"
    sudo systemctl enable NetworkManager bluetooth
    if [ "$SKIP_PPD" -eq 0 ] && pacman -Qq power-profiles-daemon &>/dev/null; then
        sudo systemctl enable power-profiles-daemon
    fi
    if [ "$HAS_OTHER_DM" -eq 0 ]; then
        systemctl is-enabled -q display-manager.service 2>/dev/null || sudo systemctl enable sddm
    fi
    systemctl --user enable pipewire-pulse.socket wireplumber ydotool
    sudo usermod -aG video "$USER"
    echo 'KERNEL=="uinput", SUBSYSTEM=="misc", TAG+="uaccess", OPTIONS+="static_node=uinput"' \
        | sudo tee /etc/udev/rules.d/70-glyph-uinput.rules >/dev/null
    xdg-user-dirs-update
}

links() {
    say "symlinks (old files -> $BACKUP)"
    chmod +x "$DOTS/config/hypr/scripts/overview-toggle.sh" \
             "$DOTS/config/hypr/scripts/recorder-toggle" \
             "$DOTS/config/quickshell/rice/rice" \
             "$DOTS/config/quickshell/glyph/wall/crop-video.py" 2>/dev/null || true

    local src dst
    for l in "${LINKS[@]}"; do
        read -r src dst <<<"$l"
        src="$DOTS/$src" dst="$HOME/$dst"
        [ "$(readlink "$dst" 2>/dev/null || true)" = "$src" ] && continue
        if [ -e "$dst" ] || [ -L "$dst" ]; then
            mkdir -p "$BACKUP/$(dirname "${dst#"$HOME"/}")"
            mv "$dst" "$BACKUP/${dst#"$HOME"/}"
        fi
        mkdir -p "$(dirname "$dst")"
        ln -s "$src" "$dst"
        echo "  $dst"
    done
    local state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/rice"
    mkdir -p "$HOME/.config/demonshot" "$state_dir"
    echo glyph > "$state_dir/shell"
    if [ -f "$DOTS/config/state/glyph.json" ] && [ ! -e "$state_dir/glyph.json" ]; then
        sed "s|/home/adicodes|$HOME|g" "$DOTS/config/state/glyph.json" > "$state_dir/glyph.json"
    fi
    if [ -f "$DOTS/config/state/rules.json" ] && [ ! -e "$HOME/.config/demonshot/rules.json" ]; then
        cp -n "$DOTS/config/state/rules.json" "$HOME/.config/demonshot/rules.json"
    fi
    mkdir -p "$HOME/Pictures/Wallpapers"
    if [ -d "$DOTS/wallpapers" ]; then
        say "installing wallpapers into $HOME/Pictures/Wallpapers (skipping existing)"
        cp -n "$DOTS/wallpapers/"* "$HOME/Pictures/Wallpapers/" 2>/dev/null || true
    fi
    fc-cache -f >/dev/null
    command -v gsettings >/dev/null || return 0
    gsettings set org.gnome.desktop.interface color-scheme prefer-dark || true
    gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark || true
}

greeter() {
    say "sddm: glyph theme"
    [ -d /usr/share/sddm/themes ] || { warn "sddm isn't installed, skipping the theme"; return 0; }
    sudo rm -rf /usr/share/sddm/themes/glyph
    sudo cp -rT "$DOTS/config/sddm/glyph" /usr/share/sddm/themes/glyph
    sudo rm -f /usr/share/sddm/themes/glyph/fonts
    sudo cp -rT "$DOTS/config/fonts" /usr/share/sddm/themes/glyph/fonts
    sudo chmod -R a+rX /usr/share/sddm/themes/glyph
    sudo mkdir -p /etc/sddm.conf.d
    printf '[Theme]\nCurrent=glyph\n\n[General]\nInputMethod=\n' | sudo tee /etc/sddm.conf.d/zz-glyph.conf >/dev/null
    if grep -qsE '^\s*Current=' /etc/sddm.conf 2>/dev/null && ! grep -qsE '^\s*Current=glyph\s*$' /etc/sddm.conf; then
        warn "/etc/sddm.conf sets its own theme and overrides conf.d: set Current=glyph there"
    fi
}

sync_state() {
    local state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/rice"
    mkdir -p "$DOTS/config/state"
    [ -f "$state_dir/glyph.json" ] && cp -a "$state_dir/glyph.json" "$DOTS/config/state/glyph.json"
    [ -f "$HOME/.config/demonshot/rules.json" ] && cp -a "$HOME/.config/demonshot/rules.json" "$DOTS/config/state/rules.json"
    say "synced live state into $DOTS/config/state/"
}

backup_repo() {
    sync_state
    local msg="${1:-backup: $(date +%F_%H-%M)}"
    git -C "$DOTS" add -A
    if git -C "$DOTS" diff --cached --quiet; then
        say "no changes to commit"
    else
        git -C "$DOTS" commit -m "$msg"
    fi
    git -C "$DOTS" push
    say "dotfiles backed up to remote"
}

[ "$EUID" -eq 0 ] && { echo "run as your user, not root: sudo asks when it needs to"; exit 1; }

case "${1:-}" in
    --check) command -v pacman >/dev/null || { echo "--check requires Arch Linux (pacman)"; exit 1; }
        check_only ;;
    --links) links ;;
    --sddm) greeter ;;
    --sync-state) sync_state ;;
    --backup) backup_repo "${2:-}" ;;
    ""|--with) command -v pacman >/dev/null || { echo "packages install on Arch only; on another distro: $0 --links"; exit 1; }
        [ "${1:-}" = --with ] && WITH="${*:2}"
        preflight; extras; packages; services; links; greeter
        [[ " ${WITH//,/ } " == *" spotify "* ]] && say "spotify: launch it, log in, then run spicetify config custom_apps marketplace && spicetify backup apply"
        say "done. reboot and pick Hyprland in sddm" ;;
    *) echo "usage: $0 [--check | --with telegram,spotify,clash | --links | --sddm | --sync-state | --backup [msg]]"; exit 1 ;;
esac
