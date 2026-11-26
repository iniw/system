---
name: writing-changelogs
description: What to write in a changelog entry so that users understand what changed for them. Use each time you write or change a changelog entry, such as a towncrier fragment or a line in `CHANGELOG.md`, and when you review one.
---

# Writing changelogs

Users read a changelog entry, and they read it together with the other entries of the same release. So each entry
should tell a user what changed for them, in the words that they use, and should read correctly next to the other
entries.

The readers are programmers, so use the technical terms that programmers use, such as "set" for a flag and "exits
with an error" for a command that fails, rather than vague paraphrases, such as "is given" or "keeps going". Write only
what the reader doesn't already know.

Before you write an entry, find how the project adds one, such as a towncrier fragment in `changelog.d/` or a section
in `CHANGELOG.md`, and follow its format and its rules about which changes need an entry.

## Fixes

Write a fix as what works for the user after it, in the user's words, such as the command that they run, the flag
that they set and the error that they saw. Many fixes fit the shape "X no longer Y", but vary the wording across the
entries of a release, so that they don't all read the same. Avoid the function, the system call or the internal
component that caused the problem, because the user never sees those, and avoid an entry so vague that users can't
tell whether it affected them. For example:

| Avoid                                           | Prefer                                                                                     |
| ----------------------------------------------- | ------------------------------------------------------------------------------------------ |
| Fixed a race in the config watcher.             | `tool` reloads the config file when it changes, without a restart.                         |
| Fixed a panic in `parse_duration`.              | `tool run` accepts `--timeout` values that combine units, such as `1h30m`, which used to crash it. |
| Handle `EAGAIN` from `recv` in the sync worker. | `tool sync` no longer exits with "Resource temporarily unavailable" on a slow network.     |
| Fixed a bug with large files.                   | `tool upload` no longer times out on files larger than 2 GB.                               |
| Fixed `--output` to do what it documents.       | `tool export` respects `--output` when `--format json` is set.                             |

## Additions

Introduce an addition with a short summary of what it is, and then say:

1. How to use it, such as the command, the flag or the setting.
2. What it does, unless the summary already makes that clear.
3. What it enables, such as a task that users couldn't do before.

Skip a part that users of such a feature already know, such as what a proxy does or how to load a shell completion
script. Avoid the internal name of what was added, and vary the wording across the entries of a release, as for
fixes. For example:

| Avoid                                                | Prefer                                                                              |
| ---------------------------------------------------- | ----------------------------------------------------------------------------------- |
| Added `ExportFormat::Csv`.                           | Added CSV export: pass `--format csv` to `tool export` to use it. Spreadsheets can then open the results directly, without a conversion step. |
| Added support for proxies.                           | `tool sync` can connect through a proxy: set it with `--proxy` or with the `HTTPS_PROXY` environment variable. This lets `tool sync` run on networks that only allow outgoing traffic through a proxy. |
| Implemented retries in the HTTP client.              | Uploads retry when the connection drops: the new `upload.retries` setting sets the number of attempts, 3 by default. Large uploads over an unstable connection then finish without a manual restart. |
| Added a completions subcommand.                      | Added shell completions: `tool completions <shell>` prints a completion script for bash, zsh or fish. |
| Refactored the output module to allow other formats. | No entry, because users see no change.                                              |

Avoid "now" for something that is new in the same release, because "now" tells the reader that it existed before. For
example, if `tool export` and its `--format` flag are both new in this release, introduce `tool export` as a new
command and `--format` as part of how to use it, rather than writing "`tool export` now supports `--format`".

## Changes

A change to existing behavior can break what users rely on, so its entry should tell them enough to decide what to do
about it. Say:

1. What changed, as the old and the new behavior.
2. Why it changed, such as the problem that the old behavior caused.
3. What users must do, if anything, such as a flag that restores the old behavior, or a setting to rename.
4. What it enables, if anything.

For example:

| Avoid                                  | Prefer                                                                                          |
| -------------------------------------- | ----------------------------------------------------------------------------------------------- |
| Changed the default log level.         | `tool run` logs only warnings and errors by default, rather than every request, because the request logs filled the disks of busy servers. Set `--log-level info` to log every request again. |
| Renamed `sync.dir` to `sync.root`.     | The `sync.dir` setting is renamed to `sync.root`, because it holds the root of the tree to sync rather than a single directory. `tool` still reads `sync.dir` but prints a deprecation warning that names the new setting. |
| Switched the cache to SQLite.          | `tool` keeps its cache in one SQLite file, `~/.cache/tool/cache.db`, rather than in one file per entry. A cache with many entries no longer runs out of inodes, and the startup time no longer grows with the number of entries, which makes `tool` start much faster with a large cache. The old cache directory, `~/.cache/tool/entries/`, can be deleted. |
