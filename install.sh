#!/usr/bin/env bash
# pinxie installer: puts the Pixel Room rice on an Arch Linux machine.
#
#   ./install.sh               install everything
#   ./install.sh --dry-run     only show what it would do (changes nothing)
#   ./install.sh --no-packages skip installing packages
#   ./install.sh --extras      also install the apps the rice themes (Spotify + spicetify, Zen, Obsidian, LocalSend)
#
# Any file it would replace is copied first to ~/.local/state/pinxie-backup/<date-time>/,
# so you can always go back.
set -euo pipefail

DRY=0 PKGS=1 EXTRAS=0
for a in "$@"; do
    case $a in
        --dry-run) DRY=1 ;;
        --no-packages) PKGS=0 ;;
        --extras) EXTRAS=1 ;;
        -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
        *) echo "unknown option: $a (try --help)"; exit 1 ;;
    esac
done

SRC="$(cd "$(dirname "$0")" && pwd)/pixel-room"
BACKUP="$HOME/.local/state/pinxie-backup/$(date +%Y%m%d-%H%M%S)"
COPIED=()                                   # every file put in place, so their paths can be fixed for this user

pink() { printf '\e[38;2;255;143;177m%s\e[0m\n' "$*"; }
say()  { printf '  %s\n' "$*"; }
run()  { if (( DRY )); then printf '  [dry run] %s\n' "$*"; else "$@"; fi; }

[ -d "$SRC" ] || { echo "can't find $SRC: run this from the pinxie folder"; exit 1; }
command -v pacman >/dev/null || { echo "this installer is for Arch Linux (pacman)"; exit 1; }
(( EUID != 0 )) || { echo "run it as your normal user, not with sudo (it asks for your password when needed)"; exit 1; }

pink "✿ pinxie installer$( (( DRY )) && echo ' (dry run: nothing will change)')"

# ---------- 1. packages ----------
OFFICIAL=(
    hyprland uwsm xdg-desktop-portal-hyprland quickshell
    qt6-multimedia-ffmpeg qt6-shadertools qt6-5compat qt6-svg qt6-wayland
    kitty fuzzel fastfetch grim slurp satty wl-clipboard cliphist wf-recorder
    jq imagemagick ffmpeg zbar tesseract tesseract-data-eng zenity
    libnotify playerctl brightnessctl cava rclone xdg-utils
    pipewire pipewire-pulse wireplumber rtkit
    networkmanager power-profiles-daemon bluez-utils upower
    python python-gobject python-pykakasi python-pip
    noto-fonts noto-fonts-cjk matugen
)
AUR=(ttf-twemoji)
(( EXTRAS )) && { OFFICIAL+=(obsidian); AUR+=(spotify spicetify-cli zen-browser-bin localsend-bin); }
if grep -qi asus /sys/class/dmi/id/sys_vendor 2>/dev/null; then OFFICIAL+=(asusctl); ASUS=1; else ASUS=0; fi

if (( PKGS )); then
    pink "1. packages"
    run sudo pacman -S --needed --noconfirm "${OFFICIAL[@]}"
    if ! command -v yay >/dev/null; then
        say "installing yay (for the AUR packages)"
        run sudo pacman -S --needed --noconfirm git base-devel
        if (( ! DRY )); then
            t=$(mktemp -d); git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$t/yay-bin"
            (cd "$t/yay-bin" && makepkg -si --noconfirm); rm -rf "$t"
        else say "[dry run] build yay-bin from the AUR"; fi
    fi
    run yay -S --needed --noconfirm "${AUR[@]}"
else
    pink "1. packages: skipped"
fi

# ---------- 2. files ----------
pink "2. files (anything replaced is backed up to $BACKUP)"
put() {   # put SRC_DIR DEST_DIR: copy a folder's files into place, backing up what they replace
    local from=$1 to=$2 f rel n=0 r=0
    while IFS= read -r -d '' f; do            # files and links (the cursor theme is mostly links)
        rel=${f#"$from"/}; n=$((n + 1))
        if [ -e "$to/$rel" ] && ! cmp -s "$f" "$to/$rel"; then
            r=$((r + 1))
            if (( ! DRY )); then
                mkdir -p "$BACKUP/${to#"$HOME"/}/$(dirname "$rel")"
                cp -a "$to/$rel" "$BACKUP/${to#"$HOME"/}/$rel"
            fi
        fi
        if (( ! DRY )); then mkdir -p "$to/$(dirname "$rel")"; cp -a "$f" "$to/$rel"; fi
        COPIED+=("$to/$rel")
    done < <(find "$from" \( -type f -o -type l \) -print0)
    say "$(basename "$from") → ${to/#$HOME/\~}  ($n files$( (( r )) && echo ", $r replaced and backed up"))$( (( DRY )) && echo '  [dry run]')"
}
put "$SRC/quickshell" "$HOME/.config/quickshell"
put "$SRC/hypr"       "$HOME/.config/hypr"
put "$SRC/bin"        "$HOME/.local/bin"
put "$SRC/cute"       "$HOME/.config/cute"
put "$SRC/systemd"    "$HOME/.config/systemd/user"
put "$SRC/kitty"      "$HOME/.config/kitty"
put "$SRC/fonts"      "$HOME/.local/share/fonts"
put "$SRC/share"      "$HOME/.local/share"
for f in "$SRC"/bin/*; do run chmod +x "$HOME/.local/bin/$(basename "$f")"; done
run chmod +x "$HOME/.local/share/cute-cam/shot.sh" "$HOME/.local/share/cute-paint/satty"

# the files were written for the user "chiezu": point them at this user instead
if [ "$HOME" != /home/chiezu ] || [ "$USER" != chiezu ]; then
    for f in "${COPIED[@]}"; do
        if (( DRY )); then grep -qsI /home/chiezu "$f" && say "[dry run] fix the home folder in ${f/#$HOME/\~}"
        else grep -qsI /home/chiezu "$f" && sed -i "s|/home/chiezu|$HOME|g" "$f"; fi
    done
fi
run fc-cache -f >/dev/null

# ---------- 3. system bits (asks for your password) ----------
pink "3. system bits"
say "Burrow's drive helper: open USB sticks without a password"
run sudo install -Dm755 "$SRC/quickshell/burrow/system/burrow-drive" /usr/local/bin/burrow-drive
if (( DRY )); then say "[dry run] install the polkit rule for $USER"
else sed "s/\"chiezu\"/\"$USER\"/; s/only for chiezu/only for $USER/" "$SRC/quickshell/burrow/system/49-burrow-drives.rules" |
        sudo install -Dm644 /dev/stdin /etc/polkit-1/rules.d/49-burrow-drives.rules; fi

# ---------- 4. lyrics romaji (Python libraries) ----------
pink "4. lyrics romaji"
if [ -x "$HOME/.config/quickshell/.venv/bin/python" ]; then say "already set up"
else
    run python -m venv "$HOME/.config/quickshell/.venv"
    run "$HOME/.config/quickshell/.venv/bin/pip" install -q pykakasi cutlet unidic-lite
fi

# ---------- 5. services ----------
pink "5. services"
run systemctl --user daemon-reload
run systemctl --user enable --now cute-romaji.service
run systemctl --user enable --now cute-showcase.service
if (( ASUS )); then run systemctl --user enable --now kbd-palette.service
else say "not an ASUS laptop: skipping the keyboard colour service"; fi

# ---------- 6. what's left for you ----------
pink "6. almost done! a few things only you can do:"
W="$HOME/Pictures/Wallpapers"
for v in wallpaper-wallsflow-com.mp4 kirby-1-wallsflow-com.mp4; do
    [ -f "$W/$v" ] || say "• download the wallpaper $v into $W (see the README)"
done
[ -f "$HOME/.config/cute/place.json" ] || say "• for the real sun and weather: echo '{\"lat\": YOUR_LAT, \"lon\": YOUR_LON}' > ~/.config/cute/place.json"
fc-list | grep -qi "Pixelon UI" || say "• install the Pixelon pixel font (not included: it's someone else's font, see the README)"
say "• check ~/.config/hypr/config/monitors.lua matches your screen (it's set up for a 2880x1800 laptop at scale 2)"
say "• want your keys on screen in showcase mode (super r)? run: sudo $SRC/cute-keys/install.sh"
say "• log out and pick Hyprland (uwsm) at the login screen"
(( DRY )) && pink "dry run finished: nothing was changed." || pink "✿ done! welcome to the pixel room."
