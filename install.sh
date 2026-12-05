#!/bin/sh
# SPDX-License-Identifier: LGPL-2.1-or-later
# roblox-linux installer for Arch Linux and its derivatives (CachyOS, EndeavourOS,
# Manjaro...).
#
#   curl -fsSL https://victorcarmo2003.github.io/roblox-linux/install.sh | sh
#       the base: this project's pacman repository, WinBridge, a keyring for
#       browser logins and, under Hyprland, window rules for Roblox
#   curl -fsSL https://victorcarmo2003.github.io/roblox-linux/install.sh | sh -s player
#       Roblox (the player), and the base if it is not there yet
#   curl -fsSL https://victorcarmo2003.github.io/roblox-linux/install.sh | sh -s studio
#       Roblox Studio, and the base if it is not there yet
#   ... | sh -s remove      takes out what this script added (not your Roblox data)
#
# Packages afterwards come and update with the rest of the system
# (`sudo pacman -Syu`, or yay/paru). Asks for your password only for pacman.
set -eu

REPO=roblox-linux
SERVER='https://victorcarmo2003.github.io/roblox-linux/$arch'
# Discord applications for Rich Presence (an Application ID is public).
DISCORD_PLAYER_ID=
DISCORD_STUDIO_ID=

say() { printf '\033[1;34m::\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*" >&2; }
die() { printf '\033[1;31m!!\033[0m %s\n' "$*" >&2; exit 1; }

[ "$(id -u)" != 0 ] || die "run this as your own user, not root; it asks for sudo when it needs it"
command -v pacman >/dev/null 2>&1 || die "this installer is for Arch Linux and derivatives (pacman not found)"
[ "$(uname -m)" = x86_64 ] || die "only x86_64 is supported"
sudo=sudo
command -v sudo >/dev/null 2>&1 || { command -v doas >/dev/null 2>&1 && sudo=doas; } || die "sudo not found"

config=${XDG_CONFIG_HOME:-$HOME/.config}
data=${XDG_DATA_HOME:-$HOME/.local/share}
mark="# added by roblox-linux install.sh"

repo_present() { grep -q "^\[$REPO\]" /etc/pacman.conf; }

add_repo() {
    if repo_present; then
        say "pacman repository [$REPO] already configured"
    else
        say "adding the [$REPO] pacman repository to /etc/pacman.conf"
        # Unsigned for now: pacman checks the files come whole, not who built them.
        printf '\n%s\n[%s]\nSigLevel = Optional TrustAll\nServer = %s\n' "$mark" "$REPO" "$SERVER" |
            $sudo tee -a /etc/pacman.conf >/dev/null
    fi
    $sudo pacman -Sy
}

install_pkgs() {   # packages...
    $sudo pacman -S --needed --noconfirm "$@"
}

keyring() {
    # Studio signs in through the browser, and browsers and Electron apps keep
    # logins in the Secret Service. Outside Plasma and GNOME nothing usually
    # provides it, so every restart forgets the login.
    if busctl --user status org.freedesktop.secrets >/dev/null 2>&1 ||
        busctl --user call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus \
            ListActivatableNames 2>/dev/null | grep -qF '"org.freedesktop.secrets"'; then
        say "keyring: a Secret Service is already there"
        return 0
    fi
    if [ ! -x /usr/bin/ksecretd ] && ! command -v gnome-keyring-daemon >/dev/null 2>&1; then
        say "keyring: installing gnome-keyring (keeps browser and Studio logins)"
        install_pkgs gnome-keyring
    fi
    if [ -x /usr/lib/winbridge/tools/chaveiro.sh ]; then
        /usr/lib/winbridge/tools/chaveiro.sh || true
    fi
}

hyprland() {
    hypr=$config/hypr
    [ -d "$hypr" ] || return 0
    command -v Hyprland >/dev/null 2>&1 || command -v hyprland >/dev/null 2>&1 || return 0
    if [ -f "$hypr/hyprland.lua" ]; then
        file=$hypr/roblox-linux.lua
        cat >"$file" <<'EOF'
-- roblox-linux: Roblox windows solid (no transparency or blur over the game)
-- and the KWallet unlocked with the login password where the login manager
-- leaves it waiting. Written by roblox-linux install.sh; `install.sh remove`
-- takes it out.
for _, class in ipairs({ "^roblox-player$", "^robloxstudiobeta\\.exe$", "^winbridge$" }) do
    pcall(hl.window_rule, { match = { class = class }, opaque = true })
end
if io.open("/usr/lib/pam_kwallet_init") then
    hl.on("hyprland.start", function() hl.exec_cmd("/usr/lib/pam_kwallet_init") end)
end
EOF
        line="pcall(dofile, os.getenv(\"HOME\") .. \"/.config/hypr/roblox-linux.lua\") $mark"
        main=$hypr/hyprland.lua
    else
        file=$hypr/roblox-linux.conf
        cat >"$file" <<'EOF'
# roblox-linux: Roblox windows solid (no transparency or blur over the game),
# and the KWallet unlocked with the login password where the login manager
# leaves it waiting. Written by roblox-linux install.sh; `install.sh remove`
# takes it out.
windowrule = opaque, class:^(roblox-player|robloxstudiobeta\.exe|winbridge)$
exec-once = [ -x /usr/lib/pam_kwallet_init ] && /usr/lib/pam_kwallet_init
EOF
        line="source = ~/.config/hypr/roblox-linux.conf $mark"
        main=$hypr/hyprland.conf
    fi
    [ -f "$main" ] || return 0
    grep -qF "$mark" "$main" || printf '\n%s\n' "$line" >>"$main"
    say "Hyprland: Roblox windows stay solid ($file)"
}

presence() {   # conf-file client-id
    [ -n "$2" ] || return 0
    [ -f "$1" ] && return 0
    mkdir -p "$(dirname "$1")"
    printf 'client_id=%s\nenabled=yes\nprivacy=full\n' "$2" >"$1"
    say "Discord Rich Presence on ($1)"
}

base() {
    add_repo
    say "installing WinBridge"
    install_pkgs winbridge-git
    keyring
    hyprland
}

player() {
    repo_present || base
    say "installing Roblox"
    install_pkgs roblox-player
    presence "$config/roblox-player/presence.conf" "$DISCORD_PLAYER_ID"
    say "done: open \"Roblox\" from the app menu, or run roblox-player."
    say "The first start downloads the client from Roblox (about 150 MB)."
}

studio() {
    repo_present || base
    say "installing Roblox Studio"
    install_pkgs roblox-studio
    presence "$config/winbridge/studio-presence.conf" "$DISCORD_STUDIO_ID"
    say "done: open \"Roblox Studio\" from the app menu, or run roblox-studio."
    say "The first start downloads Studio from Roblox; sign in through your browser."
}

remove() {
    if repo_present; then
        installed=$(pacman -Qq roblox-player roblox-studio winbridge-git 2>/dev/null || true)
        # shellcheck disable=SC2086
        [ -z "$installed" ] || $sudo pacman -Rns --noconfirm $installed
        $sudo sed -i "/^$mark\$/,/^Server = /d" /etc/pacman.conf
        say "removed the packages and the [$REPO] repository"
    fi
    for f in "$config/hypr/hyprland.lua" "$config/hypr/hyprland.conf"; do
        [ -f "$f" ] && sed -i "/$mark/d" "$f"
    done
    rm -f "$config/hypr/roblox-linux.lua" "$config/hypr/roblox-linux.conf"
    say "Your Roblox data stays in $data/roblox-player and $data/roblox-studio; delete them yourself if you want."
}

case ${1:-base} in
    base) base; say "base installed. Next: ... | sh -s player   or   ... | sh -s studio" ;;
    player) player ;;
    studio) studio ;;
    all) base; player; studio ;;
    remove) remove ;;
    *) die "usage: install.sh [base|player|studio|all|remove]" ;;
esac
