---
name: implement-change
description: Implements a feature, a bug fix or an issue end to end. Finds how to implement it, agrees on the approach with the user when the choice matters, writes it as incremental commits, tests it against a live environment and repeats reviews, fixing findings until no important problems remain. Use when asked to implement, build, fix or do a feature or issue end to end.
---

# Implementing changes end to end

Work through the steps in order without stopping to ask whether to continue unless a step requires alignment.

The request decides what you may change: requests to reproduce a bug, run tests, or review code don't authorize fixes.
Don't push, open a pull request (use [`open-pull-request`](../open-pull-request/SKILL.md) when asked), or post
externally unless asked. Keep task notes, reproduction scripts, and logs outside the repository, and never put
credentials or customer data there.

## 1. Understand the request

- Read the full request: for Linear or GitHub issues, read the issue, comments, attachments, linked and parent issues,
  and any linked external threads (such as Slack).
- Read the surrounding code to find existing mechanisms, helpers, libraries, and conventions to reuse.
- For bugs, reproduce the bug before changing code (ideally as a failing regression test) and keep the commands,
  environment, and output. If you can't reproduce it, say so and don't claim an unverified cause.

## 2. Choose the approach

Design around existing mechanisms, standard libraries, and established dependencies, matching surrounding layering,
ownership, error handling, and naming. Design for testability per [`designing-tests`](../designing-tests/SKILL.md),
check backward and mixed-version compatibility for external interfaces (CLI flags, config, stored data, wire formats,
public APIs, Kubernetes resources), and stay strictly in scope (report unrelated cleanup as follow-ups). For multi-repo
changes, agree on shared interfaces and merge/release order before editing either repo.

Pause and align with the user before writing code when the request is unclear, the bug's cause is uncertain, multiple
meaningful approaches exist, compatibility breaks, an interface changes beyond the request, or the user asked to plan
first. Present the problem and current code with file and line references, 1 to 3 approaches with tradeoffs and a
recommendation, and only questions whose answers change what you do (each with your recommended default). Otherwise pick
the best approach and continue.

Stop again if later findings force a change to agreed behavior, interfaces, or scope.

## 3. Write incremental commits

Split the work into incremental commits — a reviewable sequence where each commit builds on the previous ones and never
rewrites or removes what an earlier commit in the series added. Fold fixes back into the commit that introduced the
issue (subject to the pushed-history rule in the global guidelines).

Incremental commits are not atomic: you don't need to build or test every intermediate commit; run the full build,
linters, and tests at the tip of each branch instead. Write every commit message with
[`writing-commits-and-pull-requests`](../writing-commits-and-pull-requests/SKILL.md).

## 4. Test against a live environment

Unit tests aren't enough. Run the changed code in a live environment, testing main, error, and edge cases, and
re-running the bug reproduction from step 1. For multi-repo changes, test with local builds of every repository.

If a check finds a bug, fix it in the introducing commit, add a regression test in that commit that fails without the
fix, and re-run checks at each branch tip. If you lack access or credentials for the environment, stop and tell the
user; never claim untested code works.

## 5. Review and address

1. Run [`review-change`](../review-change/SKILL.md) using the request and agreed approach as context.
2. Address real findings with [`address-comments`](../address-comments/SKILL.md). Automatically fix clear in-scope bugs
   and simplifications; pause and ask the user before applying fixes that change behavior, interfaces, or scope, or
   involve a judgment call.
3. Add a regression test in the introducing commit for each fixed bug, and re-run live tests from step 4 if behavior
   changed.
4. Repeat with fresh reviewers until no important problems remain, telling the new Presentation reviewer which
   Presentation findings you already adjusted so it doesn't undo them. If important problems still appear after a few
   rounds, stop and ask the user.

## 6. Report

Summarize: the list of commits (one line each), the chosen approach and any user-visible changes, how you tested and the
results (including anything unrun or failed), any earlier commits you revised, unaddressed review findings with reasons,
and out-of-scope follow-ups.
