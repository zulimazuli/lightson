# Contributing to LightsOn

Thanks for your interest! LightsOn is deliberately small: one shell script and a
dependency-free menu bar app. Contributions that keep it that way are very welcome.

## Before you start

- **Bugs:** open an issue using the bug report template.
- **Features:** open an issue first to discuss it. Features that add dependencies,
  network access, or background services are unlikely to be accepted.
- **Security issues:** do not open an issue. Follow [SECURITY.md](SECURITY.md).

## Development

Requirements: macOS 13+ on Apple silicon and the Xcode Command Line Tools
(`xcode-select --install`). No Xcode project, no package manager.

```bash
make            # build build/LightsOn.app
make run        # build and open it
make icon       # regenerate assets/icon.png after changing Glyph.swift
make clean
```

Layout:

| Path               | What it is                                   |
|--------------------|----------------------------------------------|
| `lightson.sh`      | The standalone script                        |
| `app/Sources/`     | Menu bar app (AppKit, compiled with `swiftc`) |
| `app/Info.plist`   | App bundle metadata                          |
| `tools/icon/`      | Generates the app icon from `Glyph.swift`    |

The app is ad-hoc signed, so after each rebuild macOS treats it as a new app and you
must re-enable it under **System Settings → Privacy & Security → Accessibility**.

## Pull requests

1. Fork, then branch from `main`.
2. Keep changes focused: one fix or feature per PR.
3. Make sure these pass (CI runs them too):
   ```bash
   make clean all
   shellcheck lightson.sh
   ```
4. Test by hand: start/stop, idle nudge after the idle limit, and Launch at Login
   if you touched it.
5. Update `README.md` when behaviour or options change.
6. Write commit messages in the imperative mood ("Add …", "Fix …").

By contributing, you agree that your contributions are licensed under the
[MIT License](LICENSE).

## Code of conduct

This project follows the [Code of Conduct](CODE_OF_CONDUCT.md). Be kind.
