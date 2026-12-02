# stayup

**Keep your Mac awake — and looking busy.**

`stayup` is a tiny, dependency-free shell script for macOS. It keeps the system awake for long-running jobs (builds, downloads, AI agents) and stops chat apps from flipping you to *Away* while you step away.

- ☕ **Awake** — runs `caffeinate` for as long as the script lives.
- 🖱️ **Active** — after a few idle minutes, posts an invisible zero-pixel mouse move that resets the macOS idle timer.
- 🤫 **Unobtrusive** — no focus stealing, no keystrokes, and it does nothing while you're actually using the Mac.

> Plain `caffeinate` (or apps built on it) keeps the Mac awake, but the idle timer keeps ticking. `stayup` resets it.

## Usage

```bash
git clone git@github.com:zulimazuli/stayup.git
cd stayup
./stayup.sh
```

Press **Ctrl+C** to stop. `caffeinate` exits with it.

### First run: grant Accessibility

Posting the mouse nudge needs Accessibility permission for the app you run it from (Terminal, iTerm, Ghostty, …):

**System Settings → Privacy & Security → Accessibility** → enable your terminal.

### Tuning

| Variable     | Default | Meaning                                   |
|--------------|---------|-------------------------------------------|
| `IDLE_LIMIT` | `180`   | Seconds of inactivity before a nudge      |
| `INTERVAL`   | `60`    | How often the idle timer is checked (s)   |

```bash
IDLE_LIMIT=120 INTERVAL=30 ./stayup.sh
```

Worst-case idle time is `IDLE_LIMIT + INTERVAL` (240 s by default) — keep it under your apps' Away threshold, typically 5 minutes.

### Run it in the background

```bash
nohup ./stayup.sh >/dev/null 2>&1 &
```

```bash
pkill -f stayup.sh
```

### Put it on your PATH

```bash
ln -s "$PWD/stayup.sh" ~/.local/bin/stayup
```

## Limits

- A **locked screen** still shows you as Away.
- A **closed lid on battery** still sleeps.
- The nudge counts as real activity, so idle-based auto-lock won't trigger. Respect your organisation's screen-lock policy.
