#!/bin/bash
# Launch qzeroded with minqlx preloaded. Runs as the unprivileged server user (from ich777's start-server.sh).
# Redis (minqlx's database) runs privately inside the container on a Unix socket only - no network port.
cd "${SERVER_DIR}" || exit 1
if [ "${MINQLX:-true}" != "true" ]; then
  exec ./run_server_x64.sh "$@"
fi
cp -f /opt/minqlx/minqlx.x64.so /opt/minqlx/minqlx.zip .
mkdir -p minqlx-plugins redis
# Stock plugins are refreshed from the image on every start; extra plugins you add are left alone.
cp -rf /opt/minqlx/minqlx-plugins/. minqlx-plugins/
SOCK="${SERVER_DIR}/redis/redis.sock"
rm -f "$SOCK"
redis-server --port 0 --unixsocket "$SOCK" --unixsocketperm 700 --dir "${SERVER_DIR}/redis" \
  --save 300 1 --appendonly no --daemonize yes --logfile "${SERVER_DIR}/redis/redis.log"
for _ in $(seq 1 50); do [ -S "$SOCK" ] && break; sleep 0.1; done
echo "---minqlx: redis on ${SOCK}, plugins: ${QLX_PLUGINS}---"
export PYTHONHOME=/opt/python PYTHONDONTWRITEBYTECODE=1
export LD_LIBRARY_PATH="./linux64:/opt/python/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export LD_PRELOAD="./minqlx.x64.so"
exec ./qzeroded.x64 +set qlx_database Redis +set qlx_redisAddress "$SOCK" +set qlx_redisUnixSocket 1 \
  +set qlx_plugins "${QLX_PLUGINS}" +set qlx_owner "${QLX_OWNER}" "$@"
