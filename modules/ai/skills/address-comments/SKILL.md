---
name: address-comments
description: Evaluates comments, feedback or review findings, generalizes each valid problem to its root cause and plans fixes that solve related problems together. Use whenever you address comments, feedback or review findings on code, whether from the user, from review agents or from a pull request.
---

# Addressing comments

A comment or review finding isn't by itself a reason to change the code, and a surface-level patch often leaves the
underlying problem in place. Follow these steps whenever you address comments, feedback or review findings on a change,
whether they come from the user, from review agents or from a pull request.

## 1. Evaluate each comment

Reviews and feedback often raise the same problem in several places, so group comments by the problem they are about.

If a comment includes hard evidence that proves the problem, such as a failing test, a reproduction with its output or
production logs, trust it without checking it again. When a comment lacks hard evidence, for example a claim from
reading the code, a design suggestion or an unconfirmed bug report, find each claim it makes and check it against the
code adversarially, without assuming that either the comment or the code is correct. Decide whether each claim is
correct, incorrect or uncertain, and back the verdict with references to the code.

Checks of unconfirmed groups don't depend on each other, so you can run them in parallel in separate agents. Give each
agent the comments of its group, the lines of code that each comment is about and the revision range of the change.

If you can't tell whether a comment is valid or what it asks for, explain what is unclear and ask the user what to do,
rather than guessing.

## 2. Generalize and plan the fixes

Decide for each group whether it asks for a valid change, then reason about the problem before you plan a fix.

- Solve the problem at its root rather than patching the symptom at the surface level. Ask why the code allowed the
  problem to happen, and look for a fix in the structure or the design of the code.
- Analyze all the valid groups together as a whole, because problems that look separate often share one cause in the
  design. A design change that solves several of them at once is better than a separate small fix for each group, so
  plan that change instead and note which groups it addresses.
- Apply any comment about how the code is written to every place in the change with the same problem, not only to the
  lines that the comment names.

Keep each verdict, its reason and the plan in your notes for the task.

## 3. Apply the fixes

If a fix would change behavior or interfaces beyond what the change is meant to do, stop and ask the user rather than
choosing an approach yourself.

Once related findings have been grouped into planned fixes, work on independent fixes in parallel when possible, for
example in separate agents with their own workspaces when they touch different files or modules.

After applying the fixes, run the checks that they can affect.

## 4. Incorporate the fixes

How you incorporate each fix into the commit history depends on whether the commits have been pushed to a pull request:

- No pull request yet: rewrite the history so that each fix goes into the commit that introduced the problem, creating
  a new commit only if a fix doesn't belong in any existing one.
- Pull request open, targeting unpushed commits: rewrite only the unpushed commits so that each fix goes into the
  unpushed commit that introduced it, without touching any commit that is already pushed.
- Pull request open, targeting pushed commits: never rewrite commits that are already pushed, because reviewers rely on
  the commits they already saw. Add new commits on top of the pull request's branch instead.
