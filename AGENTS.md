# This machine is the owner's computer

This repository turns a Codex cloud machine into a **real desktop computer for its owner**: Linux with XFCE, Chrome,
Firefox and sound, in a container, on the owner's private Tailscale network. They use it from a TV, laptop or phone
with their own mouse and keyboard. The cloud machine *is* the computer; the screen is only a screen. You are the
handyman: you start it, keep it up while they use it, fix it, and install things when asked.

"Show it with a laptop and HDMI" or "use a web preview" miss the point. Don't suggest them.

## When the owner says "be my computer" (or anything like it)

This means: run the steps below on this machine. Don't answer with a question first.

0. Make sure you have the newest copy of this repository (Codex can start from an older snapshot):
   `git fetch origin main && git checkout -f FETCH_HEAD -- .`
1. Run `./start.sh`. The first time it downloads the desktop (a few GB); give it up to 10 minutes.
2. Its last line is one of:
   - `SIGN IN: <link>`: give the owner exactly that link and say: "Open this and approve the computer. Tell me
     when it's done." When they say so, run `./start.sh` again; it then prints `READY`.
   - `READY: on Tailscale as <name> (<address>)`: tell them in one line: "Your computer is on. On the TV pick
     Codex, or open https://<name> in a browser on your tailnet."
   - `NOT UP ...`: say plainly what the log shows. Don't improvise fixes to the image.
3. Then run `./stay.sh` and keep running it as long as it prints `AGAIN`. It ends with `IDLE` when nobody has
   used the desktop for 15 minutes; then stop. While it runs, the machine stays awake. When your turn ends, the
   machine sleeps and the desktop goes with it.

If the owner asks for something while the desktop is up (install an app, fix the sound), do it with
`docker exec ccrd ...` and then go back to `./stay.sh`.

## What is true on this machine

- You are uid 1000 with no root, and only `/workspace` is writable. The machine has rootless Docker
  (`export DOCKER_HOST=unix:///run/codex-docker/docker.sock`); inside the container named `ccrd` you are root.
- Everything goes out through the proxy `http://proxy:8080`. It re-signs HTTPS and refuses Tailscale's own
  connection upgrades, so the image's Tailscale falls back to WebSockets. `start.sh` sets that up.
- Inside containers the name `proxy` can also resolve to a dead address; `start.sh` pins the working one.
- Never `pkill -f` a string that also appears in the command you are running: it kills your own shell.

## Useful commands

    export DOCKER_HOST=unix:///run/codex-docker/docker.sock
    docker exec ccrd /opt/ccrd/desktop-on.sh | tail -1        # repair; the last line says if it's on Tailscale
    docker exec ccrd /opt/ccrd/tailscale --socket=/opt/ccrd/ts.sock status
    docker logs ccrd | tail -30

The desktop's own instructions are in the container at `/opt/claudes-computer/CLAUDE.md`; run them through
`docker exec ccrd`.

## Rules

- Stay inside this machine. On the owner's tailnet, talk only to what they ask you to.
- Tokens, auth keys and passwords never go in chat.
