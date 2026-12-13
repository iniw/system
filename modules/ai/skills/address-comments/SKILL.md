---
name: address-comments
description: Evaluates comments, feedback or review findings, generalizes each valid problem to its root cause and plans fixes that solve related problems together. Use whenever you address comments, feedback or review findings on code, whether from the user, from review agents or from a pull request.
---

# Addressing comments

A comment or review finding isn't by itself a reason to change the code, and a surface patch often leaves the root
problem intact.

## 1. Evaluate each comment

Group feedback by the underlying problem. Trust findings backed by reproducible hard evidence (such as a failing test,
minimal reproduction, or logs) without re-verifying them. For unconfirmed claims, check them adversarially against the
code without assuming either the comment or the code is right (independent groups can be verified in parallel). If a
comment is ambiguous, ask the user instead of guessing.

## 2. Generalize and plan

For valid groups, fix root causes in the design rather than patching symptoms. Look across all valid groups together —
when several findings share a structural cause, plan one design change that resolves them together. Apply style or
pattern feedback to every matching place in the change, not only the cited lines.

Stop and ask the user before applying any fix that changes behavior, interfaces, or scope beyond the request, or
involves a judgment call.

## 3. Apply fixes in parallel and incorporate

Delegate independent fixes in parallel whenever possible:

- If a planned fix addresses findings from a review agent that is still alive, assign it the fix in its own isolated
  workspace (creating one if it runs in an inherited workspace, and removing it after the fix is incorporated) so it can
  apply and verify the fix with full context.
- For other independent fixes, delegate them to parallel agents, each in its own isolated workspace.

Integrate the fixes into the commit history per the global version-control rules (fold into the introducing unpushed
commit, or add new commits on top of pushed PR commits), then run all affected checks.
