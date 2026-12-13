---
name: open-pull-request
description: Creates a pull request from the current change and makes sure that CI passes. If asked, it then watches the pull request and addresses new review comments. Use when asked to open, create, maintain or watch a pull request.
---

# Opening and managing pull requests

Use GitHub and Linear tools for all work on GitHub and Linear. Follow
[`writing-commits-and-pull-requests`](../writing-commits-and-pull-requests/SKILL.md) for every commit message, PR title,
and PR description, and follow the global version-control rule on never rewriting or force-pushing pushed PR commits
without asking.

## 1. Prepare and create the pull request

- Review the commits of the change and fix any commit messages that don't follow
  [`writing-commits-and-pull-requests`](../writing-commits-and-pull-requests/SKILL.md) before pushing.
- For a Linear issue, use Linear's suggested `branchName` (renaming an existing branch rather than creating a
  duplicate).
- Push the branch and open the PR with the title and description written per
  [`writing-commits-and-pull-requests`](../writing-commits-and-pull-requests/SKILL.md).
- For stacked PRs, open one PR per slice from bottom to top, using each lower branch as the base of the next. Keep work
  on the current slice; only after it is reviewed and settled, bring lower-branch updates into higher branches by
  merging (ask the user before rebasing, since rebasing requires a force push).

## 2. Make sure CI passes

- Wait for CI checks to finish in one blocking wait (discarding progress output) rather than polling status in a loop.
- If a check fails due to the change, fix it in a new commit and push without force (for stacked PRs, fix in the lower
  PR that introduced the failure and merge it up), then wait for CI again.
- If a failure is unrelated to the change (flaky test or CI outage), report it to the user and leave the code alone.

## 3. Watch the pull request

Only do this if the user asked you to watch or maintain the PR; otherwise stop once the PR is open and CI passes.

Watch for new review comments, track which ones you have already handled so each is addressed once, address them with
[`address-comments`](../address-comments/SKILL.md), and re-verify CI until the PR is merged, closed, or the user tells
you to stop.
