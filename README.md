# roblox-linux

Two small launchers to run Roblox on Linux, packaged for the AUR:

| package | runs | through |
|---|---|---|
| `roblox-player` | Roblox's **macOS** client (the desktop player) | [Rosemary](https://github.com/microlift/rosemary) (Stud's branch, with its Roblox fixes) |
| `roblox-studio` | Roblox **Studio for Windows** | [WinBridge](https://github.com/victorcarmo2003/winbridge) |

```sh
yay -S roblox-player
yay -S roblox-studio
```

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
