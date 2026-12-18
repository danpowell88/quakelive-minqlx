# quakelive-minqlx

[ich777's Quake Live dedicated server image](https://github.com/ich777/docker-steamcmd-server/tree/quakelive) (SteamCMD install and auto-update) plus [minqlx](https://github.com/tjone270/minqlxtended), built from source, and the standard [minqlx-plugins](https://github.com/tjone270/minqlxtended-plugins).

- minqlx is preloaded into `qzeroded.x64` by `start-minqlx.sh`, which replaces only the final launch line of ich777's `start-server.sh`.
- minqlx's last upstream change is from 2023 and it crashes on Python 3.12+, so it runs on a private Python 3.11 in `/opt/python` (from `python:3.11-slim-bookworm`), used only by the game server.
- minqlx's Redis database runs **inside the container on a Unix socket only** (no TCP port), stored in `serverfiles/redis/`.
- Default plugins: `plugin_manager, essentials, motd, permission, ban, silence, clan, names, raw, balance, workshop` (the `irc` plugin is left out: it uses `asyncio.coroutine`, removed in Python 3.11).
- Stock plugins are refreshed from the image on each start; extra plugins you drop into `serverfiles/minqlx-plugins/` are kept.

All of ich777's variables still apply (`GAME_ID=349090`, `GAME_PARAMS`, `UID`, `GID`, ...). Extra variables:

| Variable | Default | Purpose |
|---|---|---|
| `MINQLX` | `true` | `false` runs the plain server |
| `QLX_OWNER` | | Your 64-bit SteamID (owner gets full minqlx permissions) |
| `QLX_PLUGINS` | see above | Comma-separated plugin list |

GitHub Actions builds `ghcr.io/danpowell88/quakelive-minqlx:latest` on every push and weekly (which also picks up base image updates).
