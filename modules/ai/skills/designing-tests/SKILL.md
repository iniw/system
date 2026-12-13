---
name: designing-tests
description: Decides which tests are worth writing, at which interface, and how to design code so that it is easy to test. Use before you plan, write or review tests in any language, and when you fix a bug.
---

# Test design

Every test must guard against a plausible, costly regression in our code. If you can't name a realistic bug in our code
that would make the test fail, don't write it.

## What to test

- Core invariants and external contracts (wire formats, round-trip guarantees, configuration, CLI/API behavior). Skip
  volatile details such as progress output or message wording.
- Bug fixes: add a regression test in the same change targeting the root cause (not just the symptom), and verify it
  fails without the fix and passes with it.
- Don't test a dependency's own guarantees (libraries, frameworks, the standard library, or the OS). Test the contracts
  our code makes on top of them instead.
- Don't write tests to hit a count or coverage target.
- Extend existing or table-driven tests and reuse the project's test harnesses and mocks rather than duplicating them.
  Write a new mock only when no existing one fits, and say why.
- When a test needs its own program, write one standalone program per scenario rather than multiplexing unrelated
  scenarios through subcommands.

## Architecture and interfaces

Design new code with the functional core, imperative shell pattern so testing is natural without mocks:

- Functional core: keep logic, parsers, validation, and state machines pure. Pass all required inputs explicitly
  (including time and randomness) with no global state or I/O, and test them directly on their own.
- Imperative shell: keep I/O and wiring thin, and test it through the smallest interface callers actually rely on, using
  real code and real external services (filesystems, databases, subprocesses, APIs) in isolated per-test instances (temp
  dirs, fresh DBs, unique names) rather than mocks.
- Assert promises in caller terms rather than internal helper behavior, and don't push everything through expensive
  end-to-end tests when a smaller interface proves the same contract.
- Don't leak test-only APIs into non-test builds. Test helpers, fixtures, builders, and test-only `impl` blocks or
  derives are fine when gated to test builds (for example with `#[cfg(test)]` or `#[cfg_attr(test, ...)]` in Rust); ask
  the user before adding constructors, setters, visibility bumps, or derives that are visible in non-test code.
- If existing or time-pressured code makes clean testing hard, ask the user before refactoring it.

## Test behavior and location

- Tests must fail when the contract breaks and pass across internal refactors.
- Run tests in parallel where possible, keep them as fast as the tested behavior allows (never weaken an important slow
  test), and await observable events rather than sleeping (use timeouts only to stop hangs).
- Keep tests in their own module or file (per the language skill, such as `writing-rust`, or the project's convention).
