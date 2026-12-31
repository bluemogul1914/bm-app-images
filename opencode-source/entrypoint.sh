#!/usr/bin/env bash
set -euo pipefail

mkdir -p "${OPENCHAMBER_DATA_DIR:-/data}"
echo "[entrypoint] opencode $(opencode --version 2>/dev/null || echo '?') on ${OPENCODE_HOST}:${OPENCODE_PORT}"

# bind 0.0.0.0 so the Traefik router can reach the API; openchamber still connects to 127.0.0.1
opencode serve --port "${OPENCODE_PORT}" --hostname "${OPENCODE_BIND:-0.0.0.0}" &
OC_PID=$!

tcp_ready() {
  node -e "const s=require('net').connect(${OPENCODE_PORT},'${OPENCODE_HOST}');s.on('connect',()=>{s.end();process.exit(0)});s.on('error',()=>process.exit(1))" 2>/dev/null
}

for i in $(seq 1 90); do
  if tcp_ready; then echo "[entrypoint] opencode api ready after ${i}s"; break; fi
  if ! kill -0 "$OC_PID" 2>/dev/null; then echo "[entrypoint] opencode serve exited early"; wait "$OC_PID"; exit 1; fi
  sleep 1
done
tcp_ready || { echo "[entrypoint] opencode api never became ready"; exit 1; }

echo "[entrypoint] openchamber on 0.0.0.0:3002"
exec openchamber serve --foreground --port 3002
