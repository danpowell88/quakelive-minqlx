# ich777's Quake Live dedicated server image (SteamCMD auto-update) plus minqlxtended (the maintained minqlx fork,
# github.com/tjone270/minqlxtended) and its standard plugins. minqlxtended links libpython directly and needs
# Python >= 3.12, so it is built and run against a private Python 3.12 under /opt/python that only qzeroded uses.
# (The original MinoMino minqlx crashes with RLock SystemErrors on current Pythons.)
FROM python:3.12-slim-bookworm AS build
RUN apt-get update && \
    apt-get install -y --no-install-recommends git ca-certificates build-essential && \
    rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 https://github.com/tjone270/minqlxtended /src/minqlxtended && cd /src/minqlxtended && \
    make PYTHON=python3.12 PYTHON_CONFIG=python3.12-config && ls -la bin && \
    git clone --depth 1 https://github.com/tjone270/minqlxtended-plugins /src/plugins && \
    pip install --no-cache-dir -r /src/plugins/requirements.txt && \
    rm -rf /src/plugins/.git /src/plugins/.github && \
    rm -rf /usr/local/lib/python3.12/test /usr/local/lib/python3.12/ensurepip /usr/local/lib/python3.12/idlelib

FROM ghcr.io/ich777/steamcmd:quakelive
LABEL org.opencontainers.image.title="Quake Live dedicated server with minqlxtended" \
      org.opencontainers.image.source="https://github.com/danpowell88/quakelive-minqlx"
RUN apt-get update && \
    apt-get install -y --no-install-recommends redis-server && \
    rm -rf /var/lib/apt/lists/*
COPY --from=build /usr/local/lib /opt/python/lib
COPY --from=build /usr/local/bin/python3.12 /opt/python/bin/python3.12
COPY --from=build /src/minqlxtended/bin/minqlxtended.x64.so /src/minqlxtended/bin/minqlxtended.zip /opt/minqlx/
COPY --from=build /src/plugins/ /opt/minqlx/minqlxtended-plugins/
COPY start-minqlx.sh /opt/minqlx/start-minqlx.sh
# Replace only the final launch line of ich777's start-server.sh; SteamCMD update logic stays as is.
RUN chmod 755 /opt/minqlx/start-minqlx.sh && \
    sed -i 's#^${SERVER_DIR}/run_server_x64.sh ${GAME_PARAMS}#exec /opt/minqlx/start-minqlx.sh ${GAME_PARAMS}#' /opt/scripts/start-server.sh && \
    grep -q start-minqlx /opt/scripts/start-server.sh
ENV MINQLX=true \
    QLX_OWNER="" \
    QLX_PLUGINS=""
