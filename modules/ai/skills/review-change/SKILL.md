---
name: review-change
description: Reviews a local change or a GitHub pull request with adversarial reviewers, each a separate agent with a fresh context, then checks that each finding is real. Use when asked to review a pull request or a local change, and each time before you start an agent to review a change.
---

# Reviewing changes

Follow the steps below in order. Don't modify the user's working copy, commits, pull request, or shared external state,
and don't push or post anything on GitHub unless asked. Use your GitHub and Linear tools for work on GitHub and Linear.

## 1. Gather context

Reviewers need to know what the change must do so that they can recognize wrong behavior.

For a pull request, read its title, description, linked issues (including Linear issues), CI checks, and existing
comments and review threads. Don't report a problem that a comment already reports; if you find out more about it, such
as wider causes or effects, report the new information and say which comment it builds on.

For a local change, gather what the change must do from the user's request, any linked issue, and the agreed approach if
there is one.

## 2. Prepare the review checkout

Reviewers must read the full code, not only the diff.

For a pull request, fetch the pull request without touching the user's working copy, because the user may have work in
it, so that each reviewer can create its own isolated workspace or worktree from `$head`. For a local change, use its
revision range from the base branch to the last commit and its head commit `$head`.

## 3. Start the reviewers

Start one fresh-context reviewer per applicable category in [Categories](#categories), all in parallel, at high
reasoning effort, with an explicit top-tier model:

- Claude Code: Fable 5.2 (`claude-fable-5-2`).
- Codex: GPT-6.2 Astra (`gpt-6.2-astra`).
- Antigravity: Use `inherit` as the model selector.

Keep review agents alive after the review so that [`address-comments`](../address-comments/SKILL.md) can assign them
fixes for what they found.

Give each reviewer only the facts about the change, never your reasons for thinking it is correct, because those reasons
make reviewers likely to agree with you. Pass each reviewer:

- The revision range, `$head`, and what the change must do. For a local change with an agreed approach, tell reviewers
  to also report where the approach itself is flawed.
- For a pull request, the problems that existing comments already report.
- The text of its category from [Categories](#categories), adapted to the change.
- The skills that apply to the code, by name and path, with the instruction to read them before starting. Always include
  [`designing-tests`](../designing-tests/SKILL.md) and the skill for each language of the change, such as
  [`writing-rust`](../writing-rust/SKILL.md). Include [`writing-changelogs`](../writing-changelogs/SKILL.md) when the
  change touches a changelog entry, and
  [`writing-commits-and-pull-requests`](../writing-commits-and-pull-requests/SKILL.md) for Presentation.

Each reviewer should read surrounding code as well as the diff, examine the change adversarially within its own
category, skip problems that existing PR comments already cover unless it adds new findings, and say so if it finds no
problems rather than inventing issues.

Encourage each reviewer to experiment actively in isolation. It should create its own isolated workspace or worktree at
`$head` outside the user's working copy, and use isolated runtime resources such as unique ports, databases, Kubernetes
namespaces, and temporary directories. It should freely build, run, benchmark, inspect logs or UI, and write temporary
tests or reproductions to probe edge cases, without touching shared external state, the user's working copy, the
commits, or the pull request. When done, it should remove its checkout; in `jj`, abandon any temporary commits made in
the workspace before running `jj workspace remove`, because removing a workspace doesn't drop its commits.

For each finding, report its location (file, line, and commit), the problem with a concrete case, the
[evidence](#evidence) or a note that it comes from reading the code alone, whether it is important or minor, and a
possible fix. Also list the major checks that found no problem along with their evidence, skipping small checks such as
a passing build.

### Evidence

Confirm findings with reproducible hard evidence whenever practical, such as a failing test, a minimal reproduction with
its output, a benchmark, logs, or a screenshot. Hard evidence lets the author or addressing agent act on a finding
without re-running it from scratch. When hard evidence isn't practical, such as for a design issue or a race condition
that can't be reproduced reliably, say so clearly.

Whenever a reviewer runs something to produce evidence or check the change, it must include enough to repeat the check:
the full code and file path of any test or script it wrote (since its checkout is removed afterward), the commands and
environment setup in order, and the relevant excerpt of the output.

### Categories

Adapt each category to the kind of change, and skip categories that don't apply (such as for documentation).

#### Bugs

Find concrete cases where the code doesn't do what it should, or breaks callers, compatibility, concurrency, resources,
security, or tests. A bug is only real if a specific input or state produces a wrong result, so don't report a bug
without a concrete case.

#### Design, readability and simplicity

Check that the code is easy to read, understand, and change. Ask how much code could be removed while keeping the same
behavior, and look for scope creep, dead or duplicate code, hand-rolled replacements for existing project, library, or
standard-library APIs, poor abstractions, types, or control flow, and violations of `designing-tests` or language
conventions. Target root causes in the design with concrete better code rather than personal style preferences.

#### Performance

Check that the code does no avoidable work and uses suitable algorithms, data structures, cache locality, I/O, and async
patterns, with no needless allocations, copies, or unbounded memory growth. Report all work that could be avoided or
made faster, even when the effect is small, with an estimate of the impact.

#### Presentation

Only use this category for your or the user's changes, not someone else's pull request. Judge how easily a reader can
follow the change through its names, comments, docs, messages, commit messages (`writing-commits-and-pull-requests`),
and incremental commit splits. Judge severity by what it costs the reader, and show the rewritten text or better commit
split for each finding.

## 4. Check the findings

Trust findings backed by reproducible hard evidence without re-running them from scratch, while inspecting the evidence
itself to make sure it actually proves the claim (for example, that a failing test isn't buggy or hitting a different
issue). For findings without hard evidence, check each one adversarially against the code without assuming the reviewer
is right.

Keep findings that turn out not to be real so the report can list them with why, and keep all evidence for the report
and for pull request comments.

## 5. Report

Tell the user:

- For a pull request, the CI checks that fail, if any.
- The real findings, most important first, each with its location (file, line, and commit), the problem, how it was
  confirmed, and a possible fix.
- The major checks that found no problem.
- The findings that aren't real, and why.

## 6. Post the review

Only do this step for a pull request, and only if the user asks you to post the review.

Post all accepted findings as one line-level review (use the GitHub API when `gh pr review` can't attach line comments).
Approve if there are no findings or only minor ones, request changes for blocking findings, or comment if unsure.

Put only findings that aren't about specific lines of code in the review body. Never summarize the inline comments or
tell the author what they already know, such as failing CI checks or checks that found no problem. If there are no
non-line findings, leave the body empty.

Write comments directly and factually, so every sentence says something about the code:

- Start with the problem, without greeting, praising, or thanking the author, and don't summarize what the PR does.
- Avoid words that shrink or inflate a problem such as "just", "small", or "critical"; describe its effect instead.
- State uncertainty explicitly when a finding wasn't confirmed with hard evidence; state confirmed findings directly.
- Make each comment about one issue only, stating the problem, the case that shows it, and a possible fix concisely.
- Include the reproducible evidence (wrapping long code or output in `<details>`), and link each file, function, or
  symbol you mention with a GitHub permalink using the code name as link text (base commit for unchanged code, head
  commit for added or changed code).

## 7. Address the findings

This step applies only when the change belongs to you or the user and the review found real problems. Offer to address
the findings with [`address-comments`](../address-comments/SKILL.md) and wait for confirmation, unless the user or an
enclosing workflow has already authorized you to proceed.
