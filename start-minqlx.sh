#!/bin/bash
# Launch qzeroded with minqlx preloaded. Runs as the unprivileged server user (from ich777's start-server.sh).
# Redis (minqlx's database) runs privately inside the container on a Unix socket only - no network port.
cd "${SERVER_DIR}" || exit 1
if [ "${MINQLX:-true}" != "true" ]; then
  exec ./run_server_x64.sh "$@"
fi
cp -f /opt/minqlx/minqlxtended.x64.so /opt/minqlx/minqlxtended.zip .
rm -f minqlx.x64.so minqlx.zip
mkdir -p minqlxtended-plugins redis
# Stock plugins are refreshed from the image on every start; extra plugins you add are left alone.
cp -rf /opt/minqlx/minqlxtended-plugins/. minqlxtended-plugins/
SOCK="${SERVER_DIR}/redis/redis.sock"
rm -f "$SOCK"
redis-server --port 0 --unixsocket "$SOCK" --unixsocketperm 700 --dir "${SERVER_DIR}/redis" \
  --save 300 1 --appendonly no --daemonize yes --logfile "${SERVER_DIR}/redis/redis.log"
for _ in $(seq 1 50); do [ -S "$SOCK" ] && break; sleep 0.1; done
echo "---minqlxtended: redis on ${SOCK}, plugins: ${QLX_PLUGINS:-default}---"
export PYTHONHOME=/opt/python PYTHONDONTWRITEBYTECODE=1
export LD_LIBRARY_PATH="./linux64:/opt/python/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export LD_PRELOAD="./minqlxtended.x64.so"
ARGS="+set qlx_database Redis +set qlx_redisAddress $SOCK +set qlx_redisUnixSocket 1 +set qlx_logs 2"
[ -n "${QLX_OWNER}" ] && ARGS="$ARGS +set qlx_owner ${QLX_OWNER}"
# shellcheck disable=SC2086
if [ -n "${QLX_PLUGINS}" ]; then
  exec ./qzeroded.x64 +set zmq_stats_enable 1 $ARGS +set qlx_plugins "${QLX_PLUGINS}" "$@"
fi
exec ./qzeroded.x64 +set zmq_stats_enable 1 $ARGS "$@"
