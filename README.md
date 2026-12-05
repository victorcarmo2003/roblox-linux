# roblox-linux

Two small launchers to run Roblox on Linux, packaged for Arch Linux:

| package | runs | through |
|---|---|---|
| `roblox-player` | Roblox's **macOS** client (the desktop player) | [Rosemary](https://github.com/microlift/rosemary) (Stud's branch, with its Roblox fixes) |
| `roblox-studio` | Roblox **Studio for Windows** | [WinBridge](https://github.com/victorcarmo2003/winbridge) |

While AUR registration is closed, the packages come from this project's own
pacman repository (built from the PKGBUILDs in [`aur/`](aur), unsigned for now).
Add it to `/etc/pacman.conf`:

```ini
[roblox-linux]
SigLevel = Optional TrustAll
Server = https://github.com/victorcarmo2003/roblox-linux/releases/download/repo
```

```sh
sudo pacman -Sy roblox-studio roblox-player
```

Or build them yourself: `cd aur/<package> && makepkg -si` (`winbridge-git`
first for Studio).

Both download the client **from Roblox's own servers** on first start and
update it before each start. No Roblox file is shipped here, and the client is
never patched. This project is not affiliated with, endorsed by or supported by
Roblox Corporation; Roblox remains subject to its own terms.

## roblox-player

- Data in `~/.local/share/roblox-player` (client + macOS prefix), logs in `~/.local/state/roblox-player`.
- `roblox-player:` and `roblox:` links from the browser open the experience.
- FastFlags: a JSON object in `~/.config/roblox-player/fflags.json`.
- `ROBLOX_PLAYER_WRAPPER="gamemoderun"` (or `gamescope --`, `prime-run`, ...) runs the client under a wrapper.
- Any `ROSEMARY_*` variable passes through to Rosemary (see its `docs/usage.md`).
- Menus and notifications use Roblox's own icon, taken from the downloaded client.
- Discord Rich Presence: the experience's name and icon, the players in your
  server out of its maximum (public servers), the time in it and a button to its
  page. Create a Discord application named "Roblox" at
  <https://discord.com/developers/applications>, upload
  `~/.local/share/roblox-player/roblox-icon.png` under Rich Presence > Art Assets
  with the key `roblox`, and put `client_id=<Application ID>` in
  `~/.config/roblox-player/presence.conf`. `roblox-player presence on|off|status`
  and `roblox-player privacy full|minimal|hide <placeId>|show <placeId>` change it
  while the game runs; `join_button=yes` adds a button that joins your server.

## roblox-studio

- Data in `~/.local/share/roblox-studio` (Studio + Windows prefix), logs in `~/.local/state/roblox-studio`.
- Sign-in callback (`roblox-studio-auth:`), `roblox-studio:` links and `.rbxl`/`.rbxlx` files open in Studio.
- `roblox-studio --mcp` starts Studio's MCP server (`StudioMCP.exe --stdio`), for AI assistants.

## Bugs

Rendering, input and sound problems in the player are almost always Rosemary's;
in Studio, WinBridge's. Logs from the folders above help.

## License

The launchers are LGPL-2.1-or-later. The `roblox-player` package also builds
and installs Rosemary, which is GPL-3.0.

---

**pt-BR:** dois launchers para rodar o Roblox no Linux: `roblox-player` (cliente
do macOS via Rosemary) e `roblox-studio` (Studio do Windows via WinBridge).
`yay -S roblox-player roblox-studio`. Os dois baixam o cliente dos servidores da
própria Roblox e atualizam a cada início; nada da Roblox é distribuído aqui.
