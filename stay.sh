#!/bin/bash
# Keeps the machine awake while someone is using the desktop. A Codex machine sleeps when the agent's turn ends, so
# the agent runs this as the last thing in its turn. It repairs anything that stops, and ends when nobody has
# watched the desktop for 15 minutes (IDLE), or after about 25 minutes (AGAIN: run it again).
if [ -z "$DOCKER_HOST" ] && [ -S /run/codex-docker/docker.sock ]; then export DOCKER_HOST=unix:///run/codex-docker/docker.sock; fi
docker exec -e IDLE_LIMIT=${IDLE_LIMIT:-900} -e MAX=${MAX:-1500} ccrd /opt/ccrd/keepawake.sh | tail -1 | sed 's/^REARM.*/AGAIN: still in use/'
