<p align="center"><img src="assets/icon.png" width="128" alt="LightsOn icon"></p>

# LightsOn

[![CI](https://github.com/zulimazuli/lightson/actions/workflows/ci.yml/badge.svg)](https://github.com/zulimazuli/lightson/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

LightsOn is a macOS menu bar app that keeps your Mac awake and keeps you showing as active in Slack, Teams and similar apps. Click the window icon in the menu bar to turn the lights on, click it again to turn them off.

It is a small native app: a few hundred lines of Swift on AppKit and IOKit, no dependencies, no background helpers, and a binary of about 115 KB. It sits idle until your Mac does, so it costs next to nothing to leave running.

## How it works

While the lights are on, LightsOn holds the same power assertions as `caffeinate -di`, so neither the display nor the system goes to sleep. The assertions belong to the app, so macOS releases them as soon as it quits or crashes.

Keeping the Mac awake isn't enough to stay *Active*, though. Chat apps look at the system idle timer, and that keeps counting even under `caffeinate`. So once a minute LightsOn checks the timer, and after three idle minutes it moves the cursor one pixel and straight back. You won't see it, but the idle timer resets.

It sends no keystrokes, never takes focus, and does nothing while you're using the Mac.

## Using it

The window in the menu bar is lit while LightsOn keeps your Mac awake and dark when it's paused.

| On the window icon                   | What happens                       |
|--------------------------------------|------------------------------------|
| Click                                | Turn the lights on or off          |
| Right-click or Control-click         | Open the menu                      |

The menu has:

- **Lights On / Lights Off** (⌘S), same as clicking the icon
- **Turn Off After**, to turn the lights off after 5 minutes to 5 hours. Picking a time also turns the lights on, and the menu shows when they will go off. **Never** clears the timer, and so does turning the lights off or on yourself.
- **Launch at Login**
- **Lights On When Opened**, on by default
- **Amber Icon When On**, to show the lit window in amber instead of white
- **Quit LightsOn** (⌘Q)

The one-pixel mouse move needs Accessibility permission, and macOS asks for it on first start. Until you grant it, the menu shows **Allow Idle Nudge…** and LightsOn only keeps the Mac awake.

The idle limit (180 s) and check interval (60 s) can be changed from the terminal:

```bash
defaults write com.zulimazuli.lightson idleLimit -float 120
defaults write com.zulimazuli.lightson interval -float 30
```

Keep the idle limit plus the interval under your chat app's Away threshold, which is usually 5 minutes.

## Running it on your Mac

LightsOn is built for **Apple silicon only** (M1 and later). Intel Macs are not supported.

You need macOS 13 or later and the Xcode Command Line Tools (`xcode-select --install`). There's no Xcode project; the Makefile calls `swiftc` directly.

```bash
git clone https://github.com/zulimazuli/lightson.git && cd lightson && make install
```

This builds `LightsOn.app` from source, copies it to `~/Applications` and opens it. Because the app is built on your own Mac, macOS doesn't quarantine it and Gatekeeper doesn't block it, so no Developer ID signing is needed.

If you have an Apple Development certificate (sign in with your Apple ID under Xcode → Settings → Accounts), the Makefile signs with it and macOS keeps the Accessibility permission across rebuilds. Otherwise the app is ad-hoc signed, and macOS treats every rebuild as a new app. The old entry can stay switched on in **System Settings → Privacy & Security → Accessibility** while the nudge is silently dropped, so after reinstalling, remove LightsOn there and add it again.

Other targets: `make run` opens the app from `build/`, `make uninstall` removes it, `make clean` deletes the build.

If your menu bar is crowded, macOS may hide the icon behind the overflow chevron.

## The script

[`lightson.sh`](lightson.sh) does the same thing from a terminal, with `caffeinate` and the same one-pixel nudge. Grant Accessibility to your terminal app, then:

```bash
./lightson.sh
```

Ctrl+C stops it, and `caffeinate` stops with it. Tune it with `IDLE_LIMIT` and `INTERVAL`, for example `IDLE_LIMIT=120 INTERVAL=30 ./lightson.sh`.

## Limits

- A locked screen still shows you as Away.
- A closed lid on battery still sleeps.
- The nudge counts as real activity, so idle-based auto-lock won't kick in. Follow your organisation's screen-lock policy.

## Contributing

Issues and pull requests are welcome; see [CONTRIBUTING.md](CONTRIBUTING.md). Report security issues privately as described in [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE) © zulimazuli
