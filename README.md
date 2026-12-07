<div align="center">

<img src="https://upload.wikimedia.org/wikipedia/commons/f/f2/Roblox_%282025%29_%28App_Icon%29.svg" width="96" alt="Roblox">
&nbsp;&nbsp;&nbsp;&nbsp;
<img src="https://upload.wikimedia.org/wikipedia/commons/e/ee/Roblox_Studio_icon_2025.svg" width="96" alt="Roblox Studio">

# roblox-linux

**Roblox and Roblox Studio on Linux, installed and updated with pacman.**

[Install](#install) · [Roblox](#roblox-player) · [Roblox Studio](#roblox-studio) · [How it works](#how-it-works) · [Português](#português)

</div>

| | Package | Runs | Through |
|:---:|---|---|---|
| <img src="https://upload.wikimedia.org/wikipedia/commons/f/f2/Roblox_%282025%29_%28App_Icon%29.svg" width="32"> | `roblox-player` | Roblox's **macOS** client (the desktop player) | [Rosemary](https://github.com/victorcarmo2003/rosemary) (with Stud's Roblox fixes and our performance work) |
| <img src="https://upload.wikimedia.org/wikipedia/commons/e/ee/Roblox_Studio_icon_2025.svg" width="32"> | `roblox-studio` | Roblox **Studio for Windows** | [WinBridge](https://github.com/victorcarmo2003/winbridge) |

## Install

Arch Linux and derivatives (CachyOS, EndeavourOS, Manjaro...), x86_64, with a
Vulkan driver. First add the repository:

```sh
curl -fsSL https://victorcarmo2003.github.io/roblox-linux/install.sh | sh
```

Then install either or both:

```sh
sudo pacman -S roblox-player
sudo pacman -S roblox-studio
```

`yay` and `paru` work the same, and both update with the rest of the system
(`sudo pacman -Syu`).

<details>
<summary>What the script does, or adding the repository by hand</summary>

[`install.sh`](install.sh) appends this to `/etc/pacman.conf` and runs
`pacman -Sy`; you can do the same yourself:

```ini
[roblox-linux]
SigLevel = Optional TrustAll
Server = https://victorcarmo2003.github.io/roblox-linux/$arch
```

Under Hyprland it also adds a rule that keeps Roblox windows solid (no
transparency or blur over the game). The packages are built from the PKGBUILDs
in [`aur/`](aur) and are not signed yet. To take everything out again (your
Roblox data stays):

```sh
curl -fsSL https://victorcarmo2003.github.io/roblox-linux/install.sh | sh -s remove
```

Or build the packages yourself: `cd aur/<package> && makepkg -si`
(`winbridge-git` first for Studio).
</details>

Both download the client **from Roblox's own servers** on first start and
update it before each start. No Roblox file is shipped here and the client is
never modified.

## <img src="https://upload.wikimedia.org/wikipedia/commons/f/f2/Roblox_%282025%29_%28App_Icon%29.svg" width="24"> roblox-player

Open **Roblox** from the app menu, or join an experience from the website.

- `roblox-player:` and `roblox:` links from the browser open the experience.
- Uncapped frame rate, no tearing (mailbox), Linux window decorations, and
  Ctrl+C / Ctrl+V for copy and paste.
- **Discord Rich Presence**: the experience's name and icon, the players in your
  server (public servers), the time in it and a button to its page. Create a
  Discord application named "Roblox" at
  <https://discord.com/developers/applications>, upload
  `~/.local/share/roblox-player/roblox-icon.png` under Rich Presence > Art Assets
  with the key `roblox`, and put `client_id=<Application ID>` in
  `~/.config/roblox-player/presence.conf`.
  - `roblox-player presence on|off|status`
  - `roblox-player privacy on|off|hide <placeId>|show <placeId>`: `on` shows only
    "Roblox" and the time (no game, icon or players), `off` shows everything.
  - `join_button=yes` in the file adds a button that joins your server.
- Settings in `~/.config/roblox-player/config` (frame cap, VSync mode, wrapper
  such as `gamemoderun` or `gamescope --`); FastFlags as a JSON object in
  `~/.config/roblox-player/fflags.json`.
- Data in `~/.local/share/roblox-player`, logs in `~/.local/state/roblox-player`.

## <img src="https://upload.wikimedia.org/wikipedia/commons/e/ee/Roblox_Studio_icon_2025.svg" width="24"> roblox-studio

Open **Roblox Studio** from the app menu and sign in through your browser.

- `roblox-studio:` links, the sign-in callback and `.rbxl` / `.rbxlx` files
  open in Studio.
- On first start it makes sure your session has a keyring, so the browser
  keeps your Roblox login across restarts.
- **Discord Rich Presence** with the place's name, icon and time: put
  `client_id=<Application ID>` in `~/.config/winbridge/studio-presence.conf`.
  `roblox-studio presence on|off` and `roblox-studio privacy ...` as above.
- `roblox-studio --mcp` starts Studio's MCP server for AI assistants.
- **Frame rate**: uncapped by default. `~/.config/roblox-studio/config` sets
  `ROBLOX_STUDIO_FPS` (0 = uncapped, or a number), and
  `~/.config/roblox-studio/fflags.json` adds or overrides Studio FastFlags
  (written to `ClientAppSettings.json` in the prefix). Like the official client,
  Studio lowers the rate while its window is in the background.
- Data in `~/.local/share/roblox-studio`, logs in `~/.local/state/roblox-studio`.

## How it works

`roblox-player` runs the unmodified macOS client on
[Rosemary](https://github.com/microlift/rosemary), which translates macOS
system calls and Metal to Linux and Vulkan. `roblox-studio` runs the unmodified
Windows Studio on [WinBridge](https://github.com/victorcarmo2003/winbridge), a
Windows compatibility layer written from scratch in C and assembly (not Wine),
with [DXVK](https://github.com/doitsujin/dxvk) for Direct3D.

Rendering, input and sound problems in the player are almost always Rosemary's;
in Studio, WinBridge's. [Open an issue](https://github.com/victorcarmo2003/roblox-linux/issues)
with the logs from the folders above.

## License

The launchers are LGPL-2.1-or-later. The `roblox-player` package also builds
and installs Rosemary, which is GPL-3.0.

This project is not affiliated with, endorsed by or supported by Roblox
Corporation. Roblox, Roblox Studio and their logos are trademarks of Roblox
Corporation, shown here only to identify the software these launchers start;
Roblox remains subject to its own terms. Icons from Wikimedia Commons.

---

## Português

Roblox e Roblox Studio no Linux, instalados e atualizados pelo pacman.

```sh
curl -fsSL https://victorcarmo2003.github.io/roblox-linux/install.sh | sh
sudo pacman -S roblox-player     # Roblox
sudo pacman -S roblox-studio     # Roblox Studio
```

O primeiro comando adiciona o repositório ao pacman; os outros dois instalam
cada um (com `yay` ou `paru` também). Os dois baixam o cliente dos servidores
da própria Roblox e atualizam a cada início; nada da Roblox é distribuído aqui.

O FPS do Studio vem ilimitado: `~/.config/roblox-studio/config` ajusta
`ROBLOX_STUDIO_FPS` (0 = ilimitado) e `~/.config/roblox-studio/fflags.json`
adiciona FastFlags. Em segundo plano o Studio reduz a taxa, como o cliente
oficial.
