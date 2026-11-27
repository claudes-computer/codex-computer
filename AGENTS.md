# What this environment is for

This machine is being set up as a **desktop computer for its owner**: it runs a real Linux desktop (XFCE, Chrome,
Firefox, sound) in a container, and the owner's TV, phone or laptop shows it over their private Tailscale network.
The cloud machine *is* the computer; the TV is only a screen. You are the handyman: you start the computer, fix it,
and install things when asked.

So "show it with a laptop and HDMI" or "use a web preview" miss the point. The goal is this machine, on the owner's
tailnet, reachable directly, with nothing else to buy or leave on.

## Start it

    ./start.sh

It starts the desktop (or repairs it) and prints either the machine's Tailscale address or, the first time, a
sign-in link. **Give the owner that link and nothing else**; they approve it in their Tailscale account.

## What is true on this machine

- You are uid 1000 with no root, and only `/workspace` is writable. The machine has **rootless Docker**
  (`export DOCKER_HOST=unix:///run/codex-docker/docker.sock`); inside the container named `ccrd` you are root.
- Everything goes out through the proxy `http://proxy:8080`. It re-signs TLS (its certificate is mounted into the
  container) and refuses Tailscale's own protocol upgrades, so the image carries a Tailscale that falls back to
  WebSockets. That is what `TS_CONTROL_WEBSOCKET=1 TS_DERP_WEBSOCKET=1` in `start.sh` is for.
- Inside containers the name `proxy` can also resolve to a dead address. `start.sh` pins the good one. Without it,
  Go programs hang.
- The machine sleeps when your turn ends. To keep the desktop up while someone is using it, end your turn with a
  long `sleep` (ask the owner how long).
- Never `pkill -f` a string that also appears in the command you are running: it kills your own shell.

## Useful commands

    export DOCKER_HOST=unix:///run/codex-docker/docker.sock
    docker exec ccrd /opt/ccrd/desktop-on.sh                        # start or repair; last line says if it's on Tailscale
    docker exec ccrd /opt/ccrd/tailscale --socket=/opt/ccrd/ts.sock status
    docker exec ccrd curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:6081/   # the desktop page: want 200
    docker logs ccrd | tail -30

The instructions for the desktop itself are in the container at `/opt/claudes-computer/CLAUDE.md`; they apply here
too, run through `docker exec ccrd`.

## Rules

- Stay inside this machine. On the owner's tailnet, talk only to what they ask you to.
- Tokens, auth keys and passwords never go in chat.
