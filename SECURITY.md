# Security Policy

## Supported versions

Only the latest commit on `main` is supported. Fixes are not backported.

## Reporting a vulnerability

Please **do not** open a public issue for security problems.

Report privately through GitHub: go to the repository's **Security** tab and choose
**Report a vulnerability** ([direct link](https://github.com/zulimazuli/lightson/security/advisories/new)).

Include:

- what the problem is and its impact,
- steps to reproduce (macOS version, app or script, settings used),
- a suggested fix, if you have one.

You can expect an acknowledgement within 7 days. This is a hobby project, so fixes
are best effort, but confirmed issues are handled before new features. Once a fix
ships, the advisory is published and you are credited unless you prefer otherwise.

## Scope

LightsOn asks for **Accessibility** permission and posts synthetic mouse events.
Reports about anything that lets it do more than a zero-pixel mouse move, leaks
data, or escalates privileges are especially welcome.

Out of scope: the documented behaviour that the nudge counts as user activity and
therefore delays idle-based screen lock (see *Limits* in the README).
