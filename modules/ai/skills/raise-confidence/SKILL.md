---
name: raise-confidence
description: Raises the confidence in a written change as far as it can go before a person reviews it. The author and a reviewer on a model from a different provider score each part of the change, and the author closes the gaps in rounds until neither can name another check. Use when asked whether a change or a pull request is ready, how confident you are in it, or to verify it or to raise or maximize the confidence in it.
---

# Raising the confidence in a change

Follow the steps in order, and don't stop to ask whether to continue unless a step says so.

The confidence in a part of a change is a number from 0 to 100 that says how sure the scorer is that the part is
correct and complete. Each round raises it with a check that ran or with a fix. The rounds end when neither you nor
the [independent reviewer](#2-get-a-second-score-from-a-different-model) can name another check, and not at a target
number, because a scorer that aims for a number tends to give that number without the evidence for it.

A request to raise the confidence is also a request to fix what the rounds find. If the user only asked whether the
change is ready, ask before you change code. Don't push, open a pull request or post anything unless the user asks.

## 1. Score your confidence

Split the change into the parts that can be right or wrong separately, such as each behavior that the request asks
for, the behavior that existing clients rely on, and the tests. Show the user a table with one row per part:

| Part | Score | Evidence | What keeps the score down | Check that would raise it |
| ---- | ----- | -------- | ------------------------- | ------------------------- |

- Evidence is a check that ran and what it showed. Reading the code doesn't show that a part works, so give a low
  score to a part that nobody ran.
- Name every check that would raise the score, even one that you can't run yourself, and write "none" only when you
  know of none. If a check could remove a doubt, name the check rather than the doubt.
- Put under "What keeps the score down" only the doubts that no check can remove before a person reviews the change,
  such as how the change behaves in production.

## 2. Get a second score from a different model

The independent reviewer is a coding agent on a model from a different provider than the author's, for example Codex
for a change that Claude wrote, because a reviewer on the author's model tends to miss the same mistakes as the author.
Use one for every change, however small. Fall back to a separate agent on your own model only if no such agent is
installed or it fails to run.

Write its instructions as the ["Start the reviewers"](../review-pull-request/SKILL.md#3-start-the-reviewers) step of
the `review-pull-request` skill describes, adapted as [step 5](../implement-change/SKILL.md#5-review-the-change) of the
`implement-change` skill describes when there is no pull request. Tell the reviewer to cover all the
[categories](../review-pull-request/SKILL.md#categories), to write the table from step 1 for your list of parts, and to
list the problems that the code had before the change separately, without lowering a score for them. Don't pass it your
scores.

Write your own table before you read the reviewer's report.

## 3. Close the gaps

A gap is a finding of the independent reviewer, or a check that either table names.

1. Check each finding against the code, as the
   ["Check the findings"](../review-pull-request/SKILL.md#4-check-the-findings) step describes.
2. Run each check that a table names.
3. Fix each real problem as [step 5](../implement-change/SKILL.md#5-review-the-change) of the `implement-change` skill
   describes. If the commit with the problem is already pushed to a pull request, add a new commit on top of that pull
   request's branch instead.

Close only the gaps of the change itself, and report a problem that the code had before the change, or that the
request doesn't cover, as a follow-up. If a fix would alter behavior or an interface beyond the request, ask the user
first. An argument that the code is right doesn't close a gap. Keep a check that you can't run in the table.

## 4. Score again

A score only describes the commit that it was given for. After every round of fixes, write your table again and run
a new independent reviewer, even when you expect it to find nothing. Tell it what you fixed in which commits and
which checks ran, so that it doesn't ask for them again. Raise a score only for a check that ran since the last round.

Repeat steps 3 and 4 until both tables say "none" for every part. A high score doesn't end the rounds, and the scores
don't need to reach 100. Stop early, with the change not ready, only in two cases. If the only checks that are left
are ones that you can't run, tell the user what you need. If new gaps still appear after five rounds, ask the user
whether to go on.

## 5. Test the final change

Test the last commit of each branch against a live environment once more, because in a stack of pull requests, each
branch is merged on its own. Test it as [step 4](../implement-change/SKILL.md#4-test-against-a-live-environment) of
the `implement-change` skill describes, for example with the local build against the staging cluster with mirrord.
Cover the main case and each case that a round fixed. If the test finds a problem, go back to step 3.

## 6. Report

Tell the user:

- Whether the change is ready for a human reviewer. It is ready only when both last tables say "none" for every part
  and the final test passed. Any gap that is left, however small it looks, means that the change isn't ready.
- A table with, for each part, both scores from the first and the last round, the check behind the last scores, and
  any check that a table still names.
- What still keeps each score down, so that the human reviewer knows where to look first.
- The findings that you didn't fix, the follow-ups outside the change, and the model that the independent reviewer
  ran on.

If the user asked for a pull request, open it with the [`open-pull-request`](../open-pull-request/SKILL.md) skill once
the change is ready, and tell the user when CI passes. Request a review from a person only if the user asks for it.
