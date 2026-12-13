---
name: writing-commits-and-pull-requests
description: What to write in commit messages and in pull request titles and descriptions, and how to format them, for example the subject line, line lengths and pull request templates. Use each time you write or change a commit message (for example with `git commit`, `jj describe` or `jj commit`) or a pull request title or description, or when you check commit messages before a pull request.
---

# Writing commits and pull requests

## Content

- Keep it short: write only what the reader can't work out from the diff. Skip the body if the subject says everything,
  never repeat the title, and don't list every changed file, function, or test.
- Explain the change in order: the problem and root cause (past tense for old behavior, with a concrete case) and who it
  affects; the fix (present tense for new behavior, not imperative); why this approach over simpler alternatives when
  non-obvious; and any costs, trade-offs, or compatibility/migration impact for existing users and clients.
- Briefly explain any part of the diff a reader would otherwise question, state explicit non-goals when a reader might
  expect them, write "No behavior change." for pure refactors, and for preparatory commits describe what the system does
  now plus one closing line on what builds on it.
- Cite public commit hashes (never local-only commits or jj change IDs) and issues when relevant, and say what each link
  shows instead of leaving a bare link.
- Never reference session-only context (plans, notes, discussions with the user, private scratch directories, or unshown
  earlier iterations): state the actual reason and rejected alternatives directly.
- Evidence: describe test environments generically (not private cluster names), include concrete before/after results
  and note when a new test fails without the fix, report costs and neutral results alongside improvements, and skip
  mechanical checks (building, linting, existing tests passing).

## Commit messages

- Subject: `category: imperative specific claim`, 72 characters or fewer, no trailing period. Avoid vague verbs (`fix`,
  `refactor`, `improve`, `update`). Use the unit, crate, or service as the category (combine with `+` when spanning
  areas; avoid `treewide` unless genuinely treewide). Follow the repository's convention instead if it differs (such as
  Conventional Commits).
- Body: prose wrapped at 72 characters. Use markdown tables, lists, or code blocks only where prose doesn't fit,
  introducing each with context.

## Pull requests

- Title: same format as a commit subject (reuse the commit subject for single-commit PRs).
- Body: unwrapped markdown explaining the change as a whole rather than listing commits one by one. For stacked PRs,
  state at the start which slice this PR covers and what remains.
- Template: find and fill the repository's (or org `.github`'s) pull request template, keeping checklists intact (tick
  only what is true), removing author instructions and HTML comments, and writing changelog entries with
  [`writing-changelogs`](../writing-changelogs/SKILL.md). Without a template, use headings (such as Problem, Solution,
  Testing) only when longer than a few short paragraphs.
- For interface changes, show a short usage example near the top. Link resolved issues and cross-repo PRs with merge or
  release order.
- Summarize testing in one short line per check with its result, putting reproducible commands, code, configs, and
  relevant output in `<details>` blocks (mention failed or skipped checks only if they should block merge).
- Link mentioned files, functions, or symbols with GitHub permalinks using the code name as link text (base commit for
  unchanged code, head commit for added or changed code).
