# Codex Computer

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
3. **Start a task** in it and say: `Run ./start.sh and give me the link it prints.`
4. **Open the link** and approve the computer in your Tailscale account. (No Tailscale yet? It's free for personal
   use: tailscale.com.)
5. **See it.** On an Android TV, install the Claude's Computer app from that project's releases. In a browser on
   another device, a plain `http://<address>:6081` won't do, because the stream needs HTTPS or localhost; the TV
   app handles that by itself.

After that, `./start.sh` again whenever the machine has slept.

## What works, and what doesn't yet

**Works (tested 2026-11-26):** the desktop runs on a Codex machine, joins a tailnet through the proxy, and renders
on another device on that tailnet. Over the WebSocket path we measured about 4 to 5 Mbit/s, which is enough for the
desktop stream at its default quality, with little to spare.

**Not tested yet:** starting from the published image with `start.sh` exactly as written here. The first working
machine was built by hand, by running the same installer inside a plain Ubuntu container. The image is that
installer's output, but this script's first run on a fresh Codex machine may need a fix.

**Doesn't work yet:**
- **Waking it without the Codex app.** There's no API to resume a Codex task, so you start or resume it from
  ChatGPT each time.
- **Staying up by itself.** The machine sleeps when the agent's turn ends.
- **The TV app shows one computer.** If you also run Claude's Computer, the app can't switch between them yet.

## Files

- `start.sh`: starts or repairs the desktop container and prints the sign-in link or the Tailscale address.
- `AGENTS.md`: what Codex reads first, so it knows what the machine is for and what's true on it.

MIT license.
