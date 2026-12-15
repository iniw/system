---
name: designing-tests
description: Decides which tests are worth writing, at which interface, and how to design code so that it is easy to test. Use before you plan, write or review tests in any language, and when you fix a bug.
---

# Test design

A test should catch a regression, meaning a change that breaks a promise an interface makes to its callers. Each test
costs time to run, read, and maintain, so a test that can't catch a plausible bug in our code is worse than having no
test at all. If you can't name a realistic bug in our code that would make a test fail, don't write it.

## What to test

Write tests for promises whose regression would be costly: core invariants, external contracts (wire formats, round-trip
guarantees, configuration, CLI and API behavior), and bugs that you fix. Skip volatile details such as progress output
or message wording, which change on purpose and catch nothing that matters.

When fixing a bug, add a regression test in the same change targeting the cause rather than only its symptom. Verify
that the test fails without the fix (because of the bug, not because of a broken fixture) and passes with it.

Don't test a dependency's own guarantees, such as a library, framework, the standard library, or the operating system.
Test the contracts our code builds on top of them instead. Don't write tests to hit a count or coverage target.

Extend existing or table-driven tests rather than duplicating them, with each case in a table-driven test covering a
distinct edge case or failure. Reuse the project's existing test harnesses, mocks, and helpers; write a new mock only
when no existing one fits, and say which test needs it and why. When a test needs its own program, write one standalone
program per scenario rather than one program that runs unrelated scenarios through subcommands.

## Design and interfaces

Design new code with the functional core, imperative shell pattern so that testing is natural without mocks:

- Keep the functional core pure. Algorithms, parsers, validation, and state machines should take all the inputs they
  need explicitly (including time and randomness) with no global state or I/O, so they can be tested directly on their
  own.
- Keep the imperative shell thin, and test it through the smallest interface its callers rely on, using real internal
  code and real external services (filesystems, databases, subprocesses, third-party APIs) in isolated per-test
  instances such as temporary directories, fresh databases, or unique names. If the development environment can't
  provide a real service, update the environment so that it can, or tell the user rather than silently falling back to
  mocks.

Check promises in terms a caller would understand rather than internal helper behavior, and don't push every test
through an expensive end-to-end environment when a smaller interface shows the same behavior.

Don't leak test-only APIs into non-test builds. Test helpers, fixtures, builders, and test-only `impl` blocks or derives
are fine when gated to test builds (for example with `#[cfg(test)]` or `#[cfg_attr(test, ...)]` in Rust); ask the user
before adding constructors, setters, visibility bumps, or derives that are visible in non-test code.

If existing or time-pressured code makes clean testing hard, tell the user and ask before refactoring it.

## Behavior and location

Each test should fail when the contract breaks and pass across internal refactors. Run tests in parallel where possible,
keep them as fast as the tested behavior allows without weakening an important slow test, and wait for observable events
rather than sleeping (using timeouts only to stop a test that hangs).

Keep tests in their own module or file when the language allows it, following the language skill (such as
`writing-rust`) or the project's convention.
