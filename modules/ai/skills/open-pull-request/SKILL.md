---
name: open-pull-request
description: Creates a pull request from the current change and makes sure that CI passes. If asked, it then watches the pull request and addresses new review comments. Use when asked to open, create, maintain or watch a pull request.
---

# Opening and managing pull requests

Follow the steps below in order. Use your GitHub and Linear tools for work on GitHub and Linear, follow
[`writing-commits-and-pull-requests`](../writing-commits-and-pull-requests/SKILL.md) for every commit message, PR title,
and PR description, and follow the global version-control rule in `AGENTS.md` on never rewriting or force-pushing pushed
pull request commits without asking.

## 1. Prepare and create the pull request

1. Check the commits of the change and fix any commit messages that don't follow
   [`writing-commits-and-pull-requests`](../writing-commits-and-pull-requests/SKILL.md) before pushing.
2. Choose the branch name. For a Linear issue, use the `branchName` that Linear suggests, renaming an existing branch
   rather than creating a second one.
3. Push the branch and create the pull request with the title and description written per
   [`writing-commits-and-pull-requests`](../writing-commits-and-pull-requests/SKILL.md).

If the user asks for stacked pull requests, open one pull request per part of the stack from bottom to top, using each
lower branch as the base of the next and the repository's main branch as the base of the bottom part. Keep work on the
current pull request; only after it is done and reviewed, bring updates from lower branches into higher ones by merging.
Ask the user before rebasing a pushed stack, because rebasing needs a force push.

## 2. Make sure that CI passes

1. Wait for CI checks to finish in one blocking wait (discarding progress output) rather than polling status in a loop,
   which fills your context even when nothing has changed.
2. If a check fails, read its logs and find the cause:
   - If the change caused the failure, fix it in a new commit and push without force. In a stack, add the fix to the
     lower pull request's branch that caused it and merge it into the branches above.
   - If the failure is unrelated to the change, such as a flaky test or a CI outage, tell the user and leave the code
     alone.
3. Repeat until every check passes, or until the only failing checks are unrelated to the change.

## 3. Watch the pull request

Only do this step if the user asked you to watch or maintain the pull request; otherwise stop once the pull request is
open and CI passes.

Watch for new review comments, track which comments you have already handled so you address each one once, address them
with [`address-comments`](../address-comments/SKILL.md), and go back to step 2 after each fix until the pull request is
merged, closed, or the user tells you to stop.
