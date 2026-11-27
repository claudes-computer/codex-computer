#!/bin/bash
# Starts (or repairs) the desktop on a Codex cloud machine. Run it from the Codex agent's shell. The agent isn't
# root there, but the machine has rootless Docker, and inside a container we are.
#   ./start.sh     start or repair, then print the computer's Tailscale address, or the sign-in link the first time
# The Tailscale identity lives under /workspace, so restarting the container keeps the same computer. The desktop's
# home folder is a Docker volume: a plain folder from this machine shows up owned by the wrong user in the container
# (rootless Docker), and the desktop session can't start in it.
if [ -z "$DOCKER_HOST" ] && [ -S /run/codex-docker/docker.sock ]; then export DOCKER_HOST=unix:///run/codex-docker/docker.sock; fi
IMAGE=${CCRD_IMAGE:-ghcr.io/claudes-computer/claudes-computer}
W=${CCRD_WORKSPACE:-/workspace}
NAME=${CCRD_NAME:-codex}            # shows on the tailnet as ccrd-codex, and as "Codex" in the TV app's list
# Codex machines reach the internet through a proxy named "proxy" that re-signs HTTPS.
PROXY=${HTTPS_PROXY:-${https_proxy:-}}
[ -z "$PROXY" ] && getent hosts proxy >/dev/null 2>&1 && PROXY=http://proxy:8080
CA=$(ls /usr/local/share/ca-certificates/*proxy*.crt 2>/dev/null | head -1)
PROXY_IP=""
if [ -n "$PROXY" ]; then   # inside containers the proxy's name can also resolve to a dead address: pin this one
  h=${PROXY#*://}; h=${h%%[:/]*}; PROXY_IP=$(getent hosts "$h" | awk '{print $1; exit}')
fi
TS="docker exec ccrd /opt/ccrd/tailscale --socket=/opt/ccrd/ts.sock"

if docker ps --format '{{.Names}}' | grep -qx ccrd; then
  echo "Already running; repairing."
  docker exec ccrd /opt/ccrd/desktop-on.sh 2>&1 | tail -1
else
  docker rm -f ccrd >/dev/null 2>&1
  mkdir -p "$W/ccrd-state"
  echo "Getting the desktop (the first time this downloads a few GB)..."
  docker pull -q "$IMAGE" >/dev/null || { echo "Couldn't download $IMAGE"; exit 1; }
  docker run -d --name ccrd --shm-size=2g \
    -v "$W/ccrd-state:/state" -v ccrd-home:/home/desk \
    ${CA:+-v "$CA:/usr/local/share/ca-certificates/sandbox-proxy.crt:ro"} \
    ${PROXY:+-e HTTPS_PROXY="$PROXY" -e https_proxy="$PROXY" -e NO_PROXY=localhost,127.0.0.1} \
    ${PROXY_IP:+-e CCRD_PROXY_IP="$PROXY_IP"} \
    ${PROXY:+-e TS_CONTROL_WEBSOCKET=1 -e TS_DERP_WEBSOCKET=1} \
    -e CCRD_NAME="$NAME" ${CCRD_TZ:+-e CCRD_TZ="$CCRD_TZ"} ${CCRD_TS_AUTHKEY:+-e CCRD_TS_AUTHKEY="$CCRD_TS_AUTHKEY"} \
    "$IMAGE" >/dev/null || exit 1
  echo "Started. Waiting for it to come up (a minute or two)..."
fi
for i in $(seq 1 60); do
  if $TS status >/dev/null 2>&1; then
    echo "READY: on Tailscale as $($TS status --self --json 2>/dev/null | sed -n 's/.*"DNSName": *"\([^"]*\)\.".*/\1/p' | head -1) ($($TS ip -4 2>/dev/null))"
    exit 0
  fi
  link=$(docker logs ccrd 2>&1 | grep -o 'https://login.tailscale.com/[^ ]*' | tail -1)
  [ -n "$link" ] && { echo "SIGN IN: $link"; exit 0; }
  sleep 5
done
echo "NOT UP after 5 minutes. Last lines of its log:"; docker logs ccrd 2>&1 | tail -20
exit 1
