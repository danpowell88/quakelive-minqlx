# quakelive-minqlx

[ich777's Quake Live dedicated server image](https://github.com/ich777/docker-steamcmd-server/tree/quakelive) (SteamCMD install and auto-update) plus [minqlxtended](https://github.com/tjone270/minqlxtended) - the maintained fork of MinoMino's minqlx - built from source, with the [minqlxtended plugins](https://github.com/tjone270/minqlxtended-plugins).

- minqlxtended is preloaded into `qzeroded.x64` by `start-minqlx.sh`, which replaces only the final launch line of ich777's `start-server.sh`.
- minqlxtended links libpython directly and needs Python 3.12+, so it runs on a private Python 3.12 in `/opt/python` (from `python:3.12-slim-bookworm`), used only by the game server. (The original minqlx raises `RLock` SystemErrors on current Python versions, which is why this image switched.)
- The Redis database runs **inside the container on a Unix socket only** (no TCP port), stored in `serverfiles/redis/`.
- Plugins: minqlxtended's defaults unless `QLX_PLUGINS` is set (e.g. add `balance, queue, afk, votelimiter`). Plugins written for the old minqlx need porting (see minqlxtended's Upgrading wiki).
- Stock plugins are refreshed from the image on each start; extra plugins you drop into `serverfiles/minqlxtended-plugins/` are kept.

All of ich777's variables still apply (`GAME_ID=349090`, `GAME_PARAMS`, `UID`, `GID`, ...). Extra variables:

| Variable | Default | Purpose |
|---|---|---|
| `MINQLX` | `true` | `false` runs the plain server |
| `QLX_OWNER` | | Your 64-bit SteamID (owner gets full minqlx permissions) |
| `QLX_PLUGINS` | (minqlxtended defaults) | Comma-separated plugin list |

GitHub Actions builds `ghcr.io/danpowell88/quakelive-minqlx:latest` on every push and weekly (which also picks up base image updates).
