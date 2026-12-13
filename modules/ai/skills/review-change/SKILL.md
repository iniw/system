---
name: review-change
description: Reviews a local change or a GitHub pull request with parallel adversarial reviewers, then verifies unconfirmed findings. Use when asked to review a pull request or local change, and before starting review agents.
---

# Reviewing changes

Don't modify the user's working copy, commits, PR, or shared external state, and don't push or post on GitHub unless
asked. Use GitHub and Linear tools for PRs and issues.

## 1. Context and checkout

- Gather what the change must do (request, agreed approach, PR description, linked issues, CI status) and existing PR
  comments so reviewers don't duplicate them unless adding new information.
- For a local change, use its revision range and `$head`.
- For a pull request, fetch the PR without touching the user's working copy so each reviewer can branch its own isolated
  workspace from `$head`.

## 2. Run adversarial reviewers

Start one fresh-context reviewer per applicable category in parallel, at high reasoning effort, with an explicit
top-tier model:

- Claude Code: Fable 5.2 (`claude-fable-5-2`).
- Codex: GPT-6.2 Astra (`gpt-6.2-astra`).
- Antigravity: `self` subagents with the `pro` model.

Keep review agents alive after the review so [`address-comments`](../address-comments/SKILL.md) can assign them fixes
for what they found.

Give each reviewer only the facts (revision range, `$head`, requirements/agreed approach, existing PR comments, its
category charter below, and applicable skills by name and path: always [`designing-tests`](../designing-tests/SKILL.md),
the language skill such as [`writing-rust`](../writing-rust/SKILL.md),
[`writing-changelogs`](../writing-changelogs/SKILL.md) if touched, and
[`writing-commits-and-pull-requests`](../writing-commits-and-pull-requests/SKILL.md) for Presentation). Never pass your
own rationale for why the change is correct.

Each reviewer must:

- Read surrounding code, not just the diff, and examine the change adversarially within its own category (including
  whether an agreed approach is flawed). Say so if it finds nothing rather than inventing issues.
- Experiment actively in isolation: work in its own isolated workspace or worktree at `$head` (outside the user's
  working copy; remove it when done) and use isolated runtime resources (unique ports, databases, Kubernetes namespaces,
  temp dirs). Actively build, run, benchmark, inspect logs or UI, and write temporary tests or repros to probe edge
  cases, without touching shared external state, the user's working copy, commits, or the PR.
- Back findings with reproducible hard evidence (failing test, minimal repro, benchmark, logs) whenever practical,
  including the code, commands, and relevant output needed to repeat it. Otherwise mark the finding as unconfirmed
  code-reading.
- Report per finding: location (file, line, commit), concrete case, evidence or unconfirmed note, severity (`important`
  or `minor`), and a proposed fix. Also note major checks that passed cleanly.

### Categories

Skip categories that don't fit the change (such as docs), and adapt them for non-application code.

#### Bugs

Concrete failures where behavior disagrees with requirements or breaks callers, compatibility, concurrency, resources,
security, or tests. Every finding needs a specific failing input or state.

#### Design and simplicity

Scope creep, dead or duplicate code, reinvented stdlib, library, or project APIs, poor abstractions, types, or control
flow, or violations of `designing-tests` and language conventions. Ask what can be deleted without changing behavior;
fix root causes with concrete better code, not personal style.

#### Performance

Avoidable work, poor algorithms, data structures, cache locality, I/O, or async patterns, needless allocations or
copies, and unbounded memory. Report even small wins with an impact estimate.

#### Presentation

Only for your or the user's changes. Judge reader effort across names, comments, docs, messages, commit messages
(`writing-commits-and-pull-requests`), and clean incremental commit splits. Judge severity by cost to the reader and
show the improved text or split.

## 3. Verify and report

Trust findings backed by reproducible hard evidence; adversarially verify unconfirmed claims against the code before
accepting them.

Report to the user: failing CI checks (PRs), real findings ordered by importance (location, problem,
confirmation/evidence, fix), major passing checks, and rejected findings with why.

## 4. Post review

Only for pull requests, and only when asked. Post all accepted findings as one line-level review (use the GitHub API if
`gh pr review` can't attach line comments). Leave the review body empty unless there are non-line findings. Approve if
there are no or only minor findings, request changes for blocking ones, or comment if unsure.

Keep comments direct and factual: start with the problem, avoid praise, greetings, PR summaries, or
minimizing/amplifying words ("just", "small", "critical"), and state uncertainty explicitly when unconfirmed. Put one
issue per comment, include reproducible evidence (in `<details>` if long), and link mentioned code with GitHub
permalinks (base commit for unchanged code, head commit for changed code).

## 5. Address findings

Only when the review finds real problems on your or the user's change. Hand off to
[`address-comments`](../address-comments/SKILL.md), confirming which findings to fix first unless already authorized to
proceed.
