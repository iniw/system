---
name: writing-changelogs
description: What to write in a changelog entry so that users understand what changed for them. Use each time you write or change a changelog entry, such as a towncrier fragment or a line in `CHANGELOG.md`, and when you review one.
---

# Writing changelogs

Follow the project's changelog format and rules (such as towncrier fragments in `changelog.d/` or entries in
`CHANGELOG.md`).

- Write for programmers from the user's perspective: name the commands, flags, settings, and errors they see, never
  internal functions, syscalls, or components.
- Vary phrasing across entries in the same release, and skip changes with no user-visible effect (such as internal
  refactors).
- Fixes: state what works for the user or what no longer fails, with concrete triggers.
- Additions: briefly state what it is, how to use it, and what it enables (skip what programmers already know). Don't
  use "now" for something introduced in the same release.
- Changes: state old and new behavior, why it changed, what users must do (migration or opt-out flag), and what it
  enables.

| Avoid | Prefer |
| --- | --- |
| Fixed a race in the config watcher. | `tool` reloads the config file when it changes, without a restart. |
| Added `ExportFormat::Csv`. | Added CSV export via `tool export --format csv`, so spreadsheets can open results directly. |
| Changed the default log level. | `tool run` now logs only warnings and errors by default to avoid filling disks on busy servers; pass `--log-level info` for per-request logs. |
