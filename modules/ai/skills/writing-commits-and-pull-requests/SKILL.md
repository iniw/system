---
name: writing-commits-and-pull-requests
description: What to write in commit messages and in pull request titles and descriptions, and how to format them, for example the subject line, line lengths and pull request templates. Use each time you write or change a commit message (for example with `git commit`, `jj describe` or `jj commit`) or a pull request title or description, or when you check commit messages before a pull request.
---

# Writing commits and pull requests

## Content

These rules apply to commit messages and to pull request descriptions.

### Keep it short

Short text is easier to read and to review. Agents usually write too much, so write less than you think you need.

- Write only what the reader needs to understand and review the change. If the reader loses no information when you
  remove a sentence, remove it.
- Don't repeat what the title, the diff, or another part of the text already says.
- Don't list every file, function, or test that changes.
- If the subject line already tells the reader everything they need, skip the body.

The length of the body should depend on how much the reader can't work out from the diff, not on the size of the diff. A
change whose reason is a single fact should get a single sentence, while a fix for a subtle bug in a few lines can need
several paragraphs.

### Explanation

Write about the problem a user or developer can see, rather than describing the edit one file at a time. Explain the
change in order:

1. The problem and its root cause, using the past tense for the old behavior, tracing from the code to the symptom and
   ending with a concrete case a reader can try.
2. Who or what the problem affects, including conditions where it doesn't occur and how any reports or logs match the
   cause.
3. The fix, using the present tense for the new behavior rather than the imperative mood.
4. Why this is the right approach when the diff doesn't make it obvious, such as matching existing code in the project,
   ruling out a simpler alternative, or following a dependency's documented guarantee.
5. Any costs or trade-offs, and what existing users or clients notice (CLI flags, config, stored data, wire formats,
   public APIs, mixed-version behavior, and migration steps).

At the end, give one sentence to any part of the diff a reader would otherwise question, and say what the change doesn't
do if a reader might expect it. Write "No behavior change." for pure refactors. For a preparatory commit, describe what
the system does once it is applied, and close with one sentence on what builds on it.

### References and structure

Name public commit hashes and issues when they explain the change, never local-only commits or jj change IDs. Say what
each link shows rather than leaving a bare link.

Keep the explanation flowing from start to finish. A commit body is prose; use markdown tables, lists, or code blocks
only where prose doesn't fit, and introduce each with a sentence of context.

### Context that the reader does not have

The reader has the change, the repository, and its public history, not your session, machine, notes, or earlier
versions.

- Never refer to plans, notes, to-do lists, or discussions with the user as reasons for a decision; write the reason
  itself instead.
- If a rejected earlier approach helps explain the final design, describe it fully rather than referring back to a
  version the reader never saw.

#### Evidence

Evidence is verification beyond what CI covers or what a reviewer already expects, such as a live-environment run, a
benchmark, or a new test that fails without the fix. Don't report baseline checks such as the code compiling, linters
passing, or "the tests passed".

Describe the test environment generically rather than by private name, give concrete before-and-after numbers, and
report costs and neutral results alongside improvements. Explain the overall process you used and why it proves the
change is correct; if existing tests don't run the changed code, say why and describe what you checked instead.

In a pull request description, include what the reader needs to repeat the check (test or benchmark code, commands,
deployment configuration, and the relevant output) inside `<details>` blocks. Keep commit messages to a short summary,
since they can't hold `<details>` blocks.

## Commit messages

Format the subject line as `category: brief description of what's being changed`, at 72 characters or fewer, in the
imperative mood, and with no trailing period.

- Make one specific claim about the new behavior rather than using vague verbs such as "fix", "refactor", "improve", or
  "update".
- Name the library, application, service, or unit as the category, never a type or function name. Combine categories
  with `+` when a change genuinely spans several areas, and avoid `treewide` unless most of the repository changes.
- Follow the repository's convention instead if it differs (such as Conventional Commits).

Wrap the body at 72 characters.

## Pull requests

Use the same format for the title as for a commit subject, reusing the commit subject directly for a single-commit pull
request. Leave the body unwrapped and explain the idea connecting the commits as a whole rather than listing commits one
by one. For a stacked pull request, state at the start which part of the larger change it covers and what remains.

Find and fill the repository's pull request template (or the organization's `.github` fallback). Don't add or remove
sections, keep checklists with their original wording (tick only items that are true, leaving others unticked rather
than rewording them to fit), remove HTML comments and author-only instructions, and write changelog entries with
[`writing-changelogs`](../writing-changelogs/SKILL.md). Without a template, use headings such as Problem, Solution, and
Testing only when the description is longer than a few short paragraphs.

For an interface change, show a short usage example near the top. Link resolved issues and any related pull requests in
other repositories, noting their merge or release order.

In the testing section, cover only verification beyond CI: start with one short line per check and its result, followed
by the reproducible details in `<details>` blocks. Mention a failed or skipped check only if it should block the merge.

Link each file, function, or symbol the description mentions to GitHub with a permalink using the code name as link
text: link unchanged code to the base commit, and added or changed code to the head commit.
