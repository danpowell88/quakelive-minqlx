# ich777's Quake Live dedicated server image (SteamCMD auto-update) plus minqlx and the standard minqlx-plugins.
# minqlx (last upstream change 2023) breaks on Python >= 3.12 (thread-state changes), so it is built and run against
# a private Python 3.11 under /opt/python that only qzeroded uses; the base image's own packages are untouched.
FROM python:3.11-slim-bookworm AS build
RUN apt-get update && \
    apt-get install -y --no-install-recommends git ca-certificates build-essential && \
    rm -rf /var/lib/apt/lists/*
RUN git clone https://github.com/MinoMino/minqlx /src/minqlx && cd /src/minqlx && make && \
    git clone --depth 1 https://github.com/MinoMino/minqlx-plugins /src/plugins && \
    rm -rf /src/plugins/.git /src/plugins/.github /src/plugins/tests && \
    pip install --no-cache-dir redis hiredis requests pyzmq && \
    rm -rf /usr/local/lib/python3.11/test /usr/local/lib/python3.11/ensurepip /usr/local/lib/python3.11/idlelib

FROM ghcr.io/ich777/steamcmd:quakelive
LABEL org.opencontainers.image.title="Quake Live dedicated server with minqlx" \
      org.opencontainers.image.source="https://github.com/danpowell88/quakelive-minqlx"
RUN apt-get update && \
    apt-get install -y --no-install-recommends redis-server && \
    rm -rf /var/lib/apt/lists/*
COPY --from=build /usr/local/lib /opt/python/lib
COPY --from=build /usr/local/bin/python3.11 /opt/python/bin/python3.11
COPY --from=build /src/minqlx/bin/minqlx.x64.so /src/minqlx/bin/minqlx.zip /opt/minqlx/
COPY --from=build /src/plugins/ /opt/minqlx/minqlx-plugins/
COPY start-minqlx.sh /opt/minqlx/start-minqlx.sh
# Replace only the final launch line of ich777's start-server.sh; SteamCMD update logic stays as is.
RUN chmod 755 /opt/minqlx/start-minqlx.sh && \
    sed -i 's#^${SERVER_DIR}/run_server_x64.sh ${GAME_PARAMS}#exec /opt/minqlx/start-minqlx.sh ${GAME_PARAMS}#' /opt/scripts/start-server.sh && \
    grep -q start-minqlx /opt/scripts/start-server.sh
ENV MINQLX=true \
    QLX_OWNER="" \
    QLX_PLUGINS="plugin_manager, essentials, motd, permission, ban, silence, clan, names, raw, balance, workshop"
