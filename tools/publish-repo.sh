#!/bin/sh
# SPDX-License-Identifier: LGPL-2.1-or-later
# Build the packages in aur/ and publish them as a pacman repository on this
# project's GitHub Pages (branch gh-pages):
#
#   https://victorcarmo2003.github.io/roblox-linux/install.sh
#   https://victorcarmo2003.github.io/roblox-linux/x86_64/roblox-linux.db ...
#
#   tools/publish-repo.sh [package...]    default: every package in aur/
#
# Run from a clean checkout whose tag v<pkgver> is already pushed (the PKGBUILDs
# build from it). Keeps only the newest build of each package. Needs makepkg,
# repo-add and the packages' makedepends installed.
set -eu

here=$(cd "$(dirname "$0")/.." && pwd)
work=${WORK:-$here/.repo-build}
site=$work/site
arch=x86_64
db=roblox-linux

[ $# -gt 0 ] || set -- winbridge-git roblox-player roblox-studio

mkdir -p "$work"
rm -rf "$site"
git -C "$here" fetch -q origin gh-pages 2>/dev/null || true
if git -C "$here" rev-parse -q --verify origin/gh-pages >/dev/null; then
    git -C "$here" worktree add -f "$site" origin/gh-pages -B gh-pages >/dev/null
else
    git -C "$here" worktree add -f --detach "$site" >/dev/null
    git -C "$site" checkout -q --orphan gh-pages
    git -C "$site" rm -rqf .
fi
mkdir -p "$site/$arch"

for pkg in "$@"; do
    echo "== $pkg"
    rm -rf "${work:?}/$pkg"
    cp -r "$here/aur/$pkg" "$work/$pkg"
    (cd "$work/$pkg" && PKGDEST="$work/out" makepkg -fd --noconfirm --cleanbuild)
    for f in "$work/out/$pkg"-[0-9r]*.pkg.tar.zst; do
        [ -f "$f" ] || continue
        rm -f "$site/$arch/$pkg"-[0-9r]*.pkg.tar.zst
        cp "$f" "$site/$arch/"
        repo-add -q -R "$site/$arch/$db.db.tar.gz" "$site/$arch/$(basename "$f")"
    done
done

# GitHub Pages serves no symlinks: real copies of the database files.
for x in db files; do
    if [ -L "$site/$arch/$db.$x" ]; then
        rm "$site/$arch/$db.$x"
        cp "$site/$arch/$db.$x.tar.gz" "$site/$arch/$db.$x"
    fi
done
cp "$here/install.sh" "$site/install.sh"
touch "$site/.nojekyll"
cat >"$site/index.html" <<'EOF'
<!doctype html><meta charset="utf-8"><title>roblox-linux</title>
<style>body{font:16px/1.5 system-ui,sans-serif;max-width:46em;margin:3em auto;padding:0 1em}pre{background:#f3f3f3;padding:.8em;overflow:auto}</style>
<h1>roblox-linux</h1>
<p>Roblox and Roblox Studio on Arch Linux and derivatives. The clients are downloaded from Roblox's own servers; nothing from Roblox is hosted here. Not affiliated with Roblox Corporation.</p>
<p>Roblox (the player):</p>
<pre>curl -fsSL https://victorcarmo2003.github.io/roblox-linux/install.sh | sh -s player</pre>
<p>Roblox Studio:</p>
<pre>curl -fsSL https://victorcarmo2003.github.io/roblox-linux/install.sh | sh -s studio</pre>
<p>Only the base (pacman repository, WinBridge, keyring, Hyprland rules):</p>
<pre>curl -fsSL https://victorcarmo2003.github.io/roblox-linux/install.sh | sh</pre>
<p>Source and documentation: <a href="https://github.com/victorcarmo2003/roblox-linux">github.com/victorcarmo2003/roblox-linux</a></p>
EOF

git -C "$site" add -A
if git -C "$site" diff --cached --quiet; then
    echo "nothing changed"
else
    git -C "$site" commit -q -m "repo: $*"
    git -C "$site" push -q origin gh-pages
    echo "published: https://victorcarmo2003.github.io/roblox-linux/"
fi
git -C "$here" worktree remove --force "$site"
