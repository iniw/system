---
name: writing-changelogs
description: What to write in a changelog entry so that users understand what changed for them. Use each time you write or change a changelog entry, such as a towncrier fragment or a line in `CHANGELOG.md`, and when you review one.
---

# Writing changelogs

Users read a changelog entry alongside the other entries of the same release, so each entry should tell a user what
changed for them in their own words and read well next to the rest. Before writing an entry, follow the project's
changelog format and rules (such as towncrier fragments in `changelog.d/` or entries in `CHANGELOG.md`).

The readers are programmers, so use the precise technical terms they use, such as "set" for a flag and "exits with an
error" for a command that fails, rather than vague paraphrases such as "is given" or "keeps going". Name the commands,
flags, settings, and errors users see, never internal functions, system calls, or components. Vary the wording across
entries of a release, and skip changes with no user-visible effect such as internal refactors.

## Fixes

Write a fix as what works for the user or what no longer fails, with concrete triggers so users can tell whether it
affected them.

## Additions

Introduce an addition briefly, then say how to use it and what it enables, skipping what programmers already know. Avoid
"now" for something introduced in the same release, because "now" implies it existed before.

## Changes

State the old and new behavior, why it changed, what users must do (such as a migration or opt-out flag), and what it
enables.

| Avoid | Prefer |
| --- | --- |
| Fixed a race in the config watcher. | `tool` reloads the config file when it changes, without a restart. |
| Added `ExportFormat::Csv`. | Added CSV export via `tool export --format csv`, so spreadsheets can open results directly. |
| Changed the default log level. | `tool run` logs only warnings and errors by default to avoid filling disks on busy servers; set `--log-level info` to log every request again. |
