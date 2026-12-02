<p align="center"><img src="assets/icon.png" width="128" alt="LightsOn icon"></p>

# LightsOn

[![CI](https://github.com/zulimazuli/lightson/actions/workflows/ci.yml/badge.svg)](https://github.com/zulimazuli/lightson/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**Keep your Mac awake — and looking busy.**

`LightsOn` is a tiny, dependency-free macOS menu bar app (plus a shell script). It keeps the system awake for long-running jobs (builds, downloads, AI agents) and stops chat apps from flipping you to *Away* while you step away.

- ☕ **Awake** — runs `caffeinate` for as long as the script lives.
- 🖱️ **Active** — after a few idle minutes, posts an invisible zero-pixel mouse move that resets the macOS idle timer.
- 🤫 **Unobtrusive** — no focus stealing, no keystrokes, and it does nothing while you're actually using the Mac.

> Plain `caffeinate` (or apps built on it) keeps the Mac awake, but the idle timer keeps ticking. `LightsOn` resets it.

## Menu bar app

A native, ~100 KB menu bar app that does the same thing without a terminal.

```bash
make install    # builds build/LightsOn.app, copies it to ~/Applications, opens it
```

The window in the menu bar shows the state: **lit** while it keeps your Mac awake, **dark** when paused.

| Action on the window icon     | What it does                                         |
|-------------------------------|------------------------------------------------------|
| **Click**                     | Turns the lights on or off (keep awake / pause)      |
| **Right-click** or **Control-click** | Opens the menu with settings                  |

Hover the icon for a reminder of the current state and the clicks.

The menu has:

- **Lights On / Lights Off** (⌘S) — same as clicking the icon
- **Launch at Login** — open LightsOn when you log in
- **Lights On When Opened** — turn the lights on as soon as the app opens (on by default)
- **Amber Icon When On** — show the lit window in amber instead of white (off by default)
- **Quit LightsOn** (⌘Q)

On first start macOS asks for **Accessibility** permission, which the idle nudge needs. Until it's granted, the menu shows **Allow Idle Nudge…** and the app only keeps the Mac awake.

> The app is ad-hoc signed, so every rebuild looks like a new app to macOS. After `make install`, re-enable LightsOn under Accessibility (remove the old entry if needed).
>
> Crowded menu bar? macOS may tuck the window icon behind the overflow chevron.

Other targets: `make run` (open from `build/`), `make uninstall`, `make clean`. Idle limit and check interval can be changed with `defaults write com.zulimazuli.lightson idleLimit -float 120` (and `interval`).

## Script

```bash
git clone https://github.com/zulimazuli/lightson.git
cd lightson
./lightson.sh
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
IDLE_LIMIT=120 INTERVAL=30 ./lightson.sh
```

Worst-case idle time is `IDLE_LIMIT + INTERVAL` (240 s by default) — keep it under your apps' Away threshold, typically 5 minutes.

### Run it in the background

```bash
nohup ./lightson.sh >/dev/null 2>&1 &
```

```bash
pkill -f lightson.sh
```

### Put it on your PATH

```bash
ln -s "$PWD/lightson.sh" ~/.local/bin/lightson
```

## Limits

- A **locked screen** still shows you as Away.
- A **closed lid on battery** still sleeps.
- The nudge counts as real activity, so idle-based auto-lock won't trigger. Respect your organisation's screen-lock policy.

## Requirements

macOS 13 or later. The menu bar app builds for Apple silicon and needs the Xcode Command Line Tools (`xcode-select --install`).

## Contributing

Issues and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md). Report security issues privately as described in [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE) © zulimazuli
