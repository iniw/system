---
name: implement-change
description: Implements a feature, a bug fix or an issue end to end. Finds how to implement it, agrees on the approach with the user when the choice matters, writes it as incremental commits, tests it against a live environment and repeats reviews, fixing findings until no important problems remain. Use when asked to implement, build, fix or do a feature or issue end to end.
---

# Implementing changes end to end

Follow the steps below in order. Don't stop after a step to ask whether you should continue, unless the step tells you
to ask.

The request decides what you may change. A request to reproduce a bug, run tests, or review code doesn't authorize a
fix, so report what you found and stop. Don't push, open a pull request, or post anything unless the user asks; when
they ask for a pull request, use [`open-pull-request`](../open-pull-request/SKILL.md).

Keep notes, plans, reproduction scripts, and logs outside the repository in one directory per task, and never put
credentials or customer data there.

## 1. Set up an isolated workspace

Before doing anything else, make sure you are in an isolated workspace or worktree dedicated to this task so concurrent
agents and the user's primary checkout don't interfere with each other.

1. Check whether the current directory is already a dedicated workspace or worktree for this task, rather than the
   repository's primary checkout (such as the `default` `jj` workspace or main `git` working tree) or a checkout holding
   unrelated work.
2. If it isn't, create a new workspace or worktree outside the primary checkout (with `jj workspace add` or
   `git worktree add`, starting from the appropriate base revision) and run all subsequent steps inside it without
   modifying the primary checkout, unless the user explicitly asked to work in place.
3. If the change spans several repositories, verify or create an isolated workspace or worktree in each repository
   before working in it.

## 2. Understand the request

1. Read the full request. For a Linear or GitHub issue, read the issue along with its comments, attachments, linked and
   parent issues, and any linked external resources such as Slack threads, because those often hold decisions and
   details that the issue leaves out.
2. Read the code that the change touches to find how the codebase handles similar things today and which existing
   mechanisms, helpers, and extension points already do part of the work.
3. If the request is a bug, reproduce it before changing any code (ideally as a failing regression test) and keep the
   commands, environment, and output. If you can't reproduce it, say so, and don't claim a cause you only found by
   reading the code.

Broad research can run in parallel in separate agents. Ask them for file and line references, and make design decisions
yourself from the code they point to rather than from prose summaries alone.

## 3. Choose the approach

Design the change to fit the code that is already there:

- Reuse existing mechanisms from the codebase, the standard library, and established dependencies rather than designing
  first and writing whatever the design needs. Know why an existing API doesn't fit whenever you don't use it.
- Match the surrounding layering, ownership, error-handling patterns, and naming scheme, and know why you depart from
  them where you do.
- Design for testability as [`designing-tests`](../designing-tests/SKILL.md) describes.
- Check compatibility for external interfaces (CLI flags, configuration, stored data, Kubernetes resources, wire
  formats, public APIs), including mixed versions such as an old client with a new server. Every break needs a
  migration or a reason it needs none. Components always released and deployed together, such as a CLI and the UI server
  it starts, don't need mixed-version compatibility.
- Stay in scope: touch only what the request needs, don't add options, extension points, or abstractions for unstated
  requirements, and report unrelated cleanup or refactors as follow-ups.

If the change spans several repositories, agree on the shared interface and merge or release order before writing code
in either one.

Stop and ask the user before writing code if the request is unclear, the cause of a bug is uncertain, multiple good
approaches exist and the choice matters, compatibility breaks or an interface changes beyond the request, or the user
asked to plan first. When you stop, explain the problem and current code with file and line references, present one to
three approaches with their trade-offs and your recommendation, and ask only questions whose answers change what you do
(each with your recommended default). Otherwise pick the best approach and continue.

If later findings force a change to the agreed behavior, interfaces, or scope, stop and tell the user before continuing.

## 4. Write incremental commits

Split the work into incremental commits: a series of commits that each take the change one step further so a reviewer
can read them one at a time and understand each step from its diff and message. Each commit should only build on earlier
ones, never rewrite or remove what an earlier commit in the series added. Fold fixes back into the commit that
introduced the problem, following the global version-control rules in `AGENTS.md`.

Incremental commits are not atomic commits. You don't need to build or test every intermediate commit; run the full
build, linters, and tests at the tip of each branch instead. Write every commit message with
[`writing-commits-and-pull-requests`](../writing-commits-and-pull-requests/SKILL.md).

## 5. Test against a live environment

Unit tests aren't enough. Run the changed code in a live environment, testing the main case along with error and edge
cases, and repeating the bug reproduction from step 2 if this is a bug fix. For multi-repo changes, test with local
builds of every repository.

If testing finds a bug, fix it in the commit that introduced it, add a regression test in that same commit that fails
without the fix, and re-run the build, linters, and tests at each branch tip. If you lack access or credentials for the
environment, stop and tell the user; never claim untested code works.

## 6. Review the change

1. Review the change with [`review-change`](../review-change/SKILL.md), using the request and agreed approach as
   context.
2. Address real findings with [`address-comments`](../address-comments/SKILL.md). Automatically fix clear in-scope bugs
   and simplifications; pause and ask the user before applying fixes that change behavior, interfaces, or scope, or that
   involve a judgment call.
3. For each bug you fix, add a regression test in the introducing commit that fails without the fix, and repeat the live
   tests from step 5 if behavior changed.
4. Repeat this step with fresh reviewers until no important problems remain, telling the new Presentation reviewer which
   earlier Presentation findings you adjusted so it doesn't undo them. If important problems still appear after a few
   rounds, stop and ask the user what to do.

## 7. Report

Tell the user:

- The workspace or worktree path, if you created one.
- The list of commits, with one line per commit.
- The approach (if chosen without asking) and anything existing users or clients will notice.
- How you tested the change and the results, including anything that failed or couldn't be run.
- Any earlier commits you went back to fix.
- Review findings you didn't fix, and why.
- Follow-ups you noticed but left out of scope.
