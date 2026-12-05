#!/bin/sh
# SPDX-License-Identifier: LGPL-2.1-or-later
# Adds the roblox-linux pacman repository (Arch Linux and derivatives: CachyOS,
# EndeavourOS, Manjaro...):
#
#   curl -fsSL https://victorcarmo2003.github.io/roblox-linux/install.sh | sh
#
# then install with pacman (or yay/paru), and update with the rest of the system:
#
#   sudo pacman -S roblox-player
#   sudo pacman -S roblox-studio
#
# What it does: appends [roblox-linux] to /etc/pacman.conf and syncs it (asks for
# your password), and under Hyprland adds a rule that keeps Roblox windows solid
# (~/.config/hypr/roblox-linux.*). `... | sh -s remove` takes both out again,
# with the packages, but not your Roblox data.
set -eu

REPO=roblox-linux
SERVER='https://victorcarmo2003.github.io/roblox-linux/$arch'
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
tag="added by roblox-linux install.sh"
mark="# $tag"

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
        line="pcall(dofile, os.getenv(\"HOME\") .. \"/.config/hypr/roblox-linux.lua\") -- $tag"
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
    grep -qF "$tag" "$main" || printf '\n%s\n' "$line" >>"$main"
    say "Hyprland: Roblox windows stay solid ($file)"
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
        [ -f "$f" ] && sed -i "/$tag/d" "$f"
    done
    rm -f "$config/hypr/roblox-linux.lua" "$config/hypr/roblox-linux.conf"
    say "Your Roblox data stays in $data/roblox-player and $data/roblox-studio; delete them yourself if you want."
}

case ${1:-} in
    "")
        add_repo
        hyprland
        say "done. Install with:  sudo pacman -S roblox-player   and/or   sudo pacman -S roblox-studio"
        ;;
    remove) remove ;;
    *) die "usage: install.sh [remove]" ;;
esac
