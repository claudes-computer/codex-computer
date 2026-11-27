#!/bin/bash
# Starts (or restarts) the desktop on a Codex cloud machine. Run it from the Codex agent's shell, not as root:
# the agent isn't root there, but the machine has rootless Docker, and inside a container we are.
#   ./start.sh            start or repair, then print the Tailscale state (or the sign-in link the first time)
# State that must survive (the Tailscale identity, the desktop's home folder) lives under /workspace.
export DOCKER_HOST=${DOCKER_HOST:-unix:///run/codex-docker/docker.sock}
IMAGE=${CCRD_IMAGE:-ghcr.io/claudes-computer/claudes-computer}
W=${CCRD_WORKSPACE:-/workspace}
PROXY=${HTTPS_PROXY:-http://proxy:8080}
CA=$(ls /usr/local/share/ca-certificates/*proxy*.crt 2>/dev/null | head -1)
# Inside containers the proxy's name can also resolve to a dead address; pin the one this machine uses.
h=${PROXY#*://}; h=${h%%[:/]*}
PROXY_IP=$(getent hosts "$h" | awk '{print $1; exit}')

if docker ps --format '{{.Names}}' | grep -qx ccrd; then
  docker exec ccrd /opt/ccrd/desktop-on.sh | tail -1
else
  docker rm -f ccrd >/dev/null 2>&1
  mkdir -p "$W/ccrd-state" "$W/ccrd-home"
  docker run -d --name ccrd --shm-size=2g \
    -v "$W/ccrd-state:/state" -v "$W/ccrd-home:/home/desk" \
    ${CA:+-v "$CA:/usr/local/share/ca-certificates/sandbox-proxy.crt:ro"} \
    -e HTTPS_PROXY="$PROXY" -e https_proxy="$PROXY" -e NO_PROXY=localhost,127.0.0.1 \
    ${PROXY_IP:+-e CCRD_PROXY_IP="$PROXY_IP"} \
    -e TS_CONTROL_WEBSOCKET=1 -e TS_DERP_WEBSOCKET=1 \
    -e CCRD_NAME="${CCRD_NAME:-chatgpt}" ${CCRD_TZ:+-e CCRD_TZ="$CCRD_TZ"} \
    "$IMAGE" >/dev/null || exit 1
  echo "Started. First start takes a minute or two."
fi
# The sign-in link (first time only) is in the container's log.
for i in $(seq 1 30); do
  link=$(docker logs ccrd 2>&1 | grep -o 'https://login.tailscale.com/[^ ]*' | tail -1)
  docker exec ccrd /opt/ccrd/tailscale --socket=/opt/ccrd/ts.sock status >/dev/null 2>&1 && { echo "On Tailscale:"; docker exec ccrd /opt/ccrd/tailscale --socket=/opt/ccrd/ts.sock ip -4; exit 0; }
  [ -n "$link" ] && { echo "Sign in to Tailscale here: $link"; exit 0; }
  sleep 5
done
echo "Not up yet. Look at: docker logs ccrd | tail -30"
