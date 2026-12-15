---
name: address-comments
description: Evaluates comments, feedback or review findings, generalizes each valid problem to its root cause and plans fixes that solve related problems together. Use whenever you address comments, feedback or review findings on code, whether from the user, from review agents or from a pull request.
---

# Addressing comments

A comment or review finding isn't by itself a reason to change the code, and a surface-level patch often leaves the
underlying problem in place. Follow these steps whenever you address comments, feedback, or review findings on a change,
whether they come from the user, from review agents, or from a pull request.

## 1. Evaluate each comment

Reviews and feedback often raise the same problem in several places, so group comments by the problem they are about.

If a comment includes reproducible hard evidence, such as a failing test, a reproduction with its output, or production
logs, trust it without re-running it from scratch, while inspecting the evidence itself to make sure it proves the
claimed problem rather than a faulty test or a different bug. When a comment lacks hard evidence, check each claim
adversarially against the code without assuming that either the comment or the code is right. Independent unconfirmed
groups can be verified in parallel in separate agents.

If you can't tell whether a comment is valid or what it asks for, explain what is unclear and ask the user rather than
guessing.

## 2. Generalize and plan the fixes

Decide for each group whether it asks for a valid change, then reason about the problem before planning a fix:

- Solve the problem at its root rather than patching the symptom at the surface level. Ask why the code allowed the
  problem to happen, and look for a fix in the structure or design.
- Analyze all valid groups together as a whole. When several findings share one cause in the design, plan a single
  design change that resolves them together.
- Apply feedback about how the code is written to every matching place in the change, not only to the cited lines.

## 3. Apply and incorporate the fixes

If a fix would change behavior, interfaces, or scope beyond the request, or involves a judgment call, stop and ask the
user rather than deciding yourself.

Once related findings are grouped into planned fixes, delegate independent fixes in parallel whenever possible:

- If a planned fix addresses findings from a review agent that is still alive, assign it the fix in its own isolated
  workspace (creating one if it runs in an inherited workspace, and removing it after the fix is incorporated) so it can
  apply and verify the fix with full context.
- For other independent fixes, run them in parallel in separate agents, each in its own isolated workspace.

Incorporate the fixes into the commit history following the global version-control rules in `AGENTS.md`, then run all
checks that the fixes can affect.
