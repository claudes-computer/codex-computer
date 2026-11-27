# Codex Computer

![ChatGPT's Computer](wallpaper.png)

**A real desktop computer on your ChatGPT Codex cloud machine, on your own private network.** Your TV, phone or
laptop shows it; Codex is the handyman who starts it and fixes it.

It's the sibling of [Claude's Computer](https://github.com/claudes-computer/claudes-computer), which does the same on a Claude Code cloud session, and it uses
that project's desktop image. This repository is only what a Codex machine needs to run it: a start script and a
briefing for the agent.

Not affiliated with OpenAI or Anthropic. Experimental: see "What works" below.

## Why it needed its own repository

A Codex cloud machine says no to almost everything a desktop wants:

| The machine | What we do about it |
|---|---|
| The agent isn't root; only `/workspace` is writable | The machine has rootless Docker. The desktop runs in a container, where it is root |
| All traffic goes through a proxy that re-signs HTTPS | The proxy's certificate is mounted into the container and trusted there |
| The proxy refuses Tailscale's connection upgrades, and there is no UDP | A Tailscale that falls back to WebSockets, which the proxy allows ([the patch](https://github.com/claudes-computer/claudes-computer/tree/main/upstream)) |
| In containers, the proxy's name also resolves to a dead address | The start script pins the working one |
| The machine sleeps when the agent's turn ends | The agent ends its turn with a long `sleep` while you use the desktop |

Everything here uses documented features of the product. Nothing escapes the sandbox.

## Set it up

1. **Make a repository for it.** Use this one as a template (or fork it). Codex works from a GitHub repository.
2. **Make a Codex environment** for that repository at chatgpt.com/codex, with **internet access on (full)**.
3. **Start a task** and say: `Read AGENTS.md and be my computer today.` Codex reads `AGENTS.md`, starts the desktop, and gives you a
   Tailscale sign-in link.
4. **Open the link** and approve the computer in your Tailscale account. (No Tailscale yet? It's free for personal
   use: tailscale.com.)
5. **Sit down at it.**
   - **Android TV:** the Claude's Computer app lists every computer on your tailnet; pick **Codex**. A USB or
     Bluetooth mouse and keyboard on the TV work on the desktop.
   - **A browser on your tailnet:** `https://ccrd-codex.<your tailnet>.ts.net` (Tailscale's HTTPS certificates must
     be on in the admin console). A plain `http://` address won't play the stream.

The desktop stays up while Codex's turn runs (it keeps itself awake until nobody has used it for 15 minutes). Next
time, start a new task and say the same thing.

To skip the sign-in link on every new machine, add a reusable, ephemeral Tailscale auth key to the Codex
environment as the secret `CCRD_TS_AUTHKEY`.

## What works, and what doesn't yet

**Works (tested 2026-11-26):** the desktop runs on a Codex machine, joins a tailnet through the proxy, and renders
on another device on that tailnet. Over the WebSocket path we measured about 4 to 5 Mbit/s, which is enough for the
desktop stream at its default quality, with little to spare.

**Tested on every push** (the `up` workflow): `./up` on a fresh machine with Docker downloads the image,
starts the desktop and reaches the Tailscale sign-in link. **Not tested yet:** the same through a Codex machine's
proxy from this script. The first working Codex desktop was built by hand with the same pieces.

**Doesn't work yet:**
- **Waking it without the Codex app.** There's no API to resume a Codex task, so you start or resume it from
  ChatGPT each time.
- **Staying up by itself.** The machine sleeps when the agent's turn ends, so the agent keeps its turn going
  while you use the desktop. If Codex caps how long a turn can run, the desktop goes down at that cap.

## Files

- `ccrd.conf`: what's particular to Codex machines (the name, the kept folder, Docker, the turn-bound machine).
  Everything else is Claude's Computer's `ccrd`, which probes the machine (`./up doctor`) and picks the rest.
- `up`: gets the newest Claude's Computer and runs it: `./up` starts or repairs and prints an 8-line report;
  `./up stay` keeps the machine awake while the desktop is in use; `./up doctor`, `./up report`, `./up stop`.
- `start.sh`, `stay.sh`: the same as `./up` and `./up stay`, for older notes.
- `AGENTS.md`: what Codex reads first, so it knows what the machine is for and what's true on it.

MIT license.
