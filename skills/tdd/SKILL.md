---
name: tdd
description: "Test-driven development: red-before-green vertical slices at agreed seams, with failing-before proof."
disable-model-invocation: true
---

# Test-Driven Development

TDD is the red → green loop. This skill makes that loop produce tests worth keeping: what a good test is, where tests go, the anti-patterns, and the rules of the loop. Every section applies on every cycle.

Read `GLOSSARY.md` and the ADRs in the area you touch, when they exist, so test names and interface vocabulary match the project's domain language.

## What a good test is

A good test verifies behavior through a public interface and reads like a specification: "user can checkout with valid cart" names a capability, and it survives any refactor that keeps that capability. Examples are in `tests.md` (`${CLAUDE_SKILL_DIR}/tests.md`) and mocking rules in `mocking.md` (`${CLAUDE_SKILL_DIR}/mocking.md`), both beside this SKILL.md. Read `tests.md` before the first test in an area with no existing tests to model yours on, and `mocking.md` before a test replaces a dependency.

## Seams: where tests go

A **seam** is the public boundary you test at: the interface where you observe behavior without reaching inside.

**Test only at agreed seams.** Before writing any test, write down the seams under test and confirm them with the user ("What's the public interface, and which seams should we test?"). When lyc-mode's progress file `.scratch/<task>/progress.md` exists, seams already recorded under **Decisions** count as confirmed; record new ones there. Agreeing seams up front lands testing effort on critical paths and complex logic.

Choose the narrowest seam the codebase already tests at for that code path. When the shape of the interface is itself in question (module depth, where the seam belongs, what it exposes), read `../architect/SKILL.md` in full for the vocabulary.

## Anti-patterns

- **Implementation-coupled**: mocks internal collaborators, tests private methods, or verifies through a side channel (querying the database instead of the interface). The tell: it breaks on a refactor that keeps behavior.
- **Tautological**: the assertion recomputes the expected value the way the code does (`expect(add(a, b)).toBe(a + b)`), so it passes by construction. Expected values come from an independent source of truth: a known-good literal, a worked example, the spec.
- **Horizontal slicing**: all tests first, then all implementation. Bulk tests verify _imagined_ behavior and lock in test structure before you understand the code. Work in **vertical slices**: one test → one implementation → repeat, each test a **tracer bullet** shaped by what the last cycle taught you.

## Rules of the loop

1. **Red before green, proven.** Write the failing test, then run it before touching production code. It must fail **for the intended reason**: the assertion that encodes the missing behavior, with the symptom you expect. If it passes, or fails on an import error, setup error, or unrelated assertion, fix the test first. Done when you have seen the intended failure output.
2. **Minimal green.** Write only enough code to pass that test; leave future tests and speculative features for later cycles. Rerun it and see it pass. Done when it passes and the nearby existing tests still pass.
3. **One slice at a time.** One seam, one test, one minimal implementation per cycle.
4. **Tests encode intended behavior.** When a test disagrees with the code, fix the code. Change a test or weaken an assertion only when the expected behavior has genuinely changed, and state why.
5. **Regression tests stay focused on the bug**, with no broad fixture churn or unrelated coverage. For a flaky bug, make the test deterministic (pin time, seed randomness) and state the signal it locks down. When the bug exposes a broader class of failures, land the focused test first, then propose sibling coverage.
6. **Refactoring belongs to review** (`../review/SKILL.md`), outside the red → green cycle.

## When a failing test is impractical

If the only test path needs broad harness setup, brittle mocks, slow end-to-end infrastructure, production-only state, vague reproduction steps, or large unrelated fixture churn, use the closest executable check instead: a targeted script, a reproduction command, browser automation, a log assertion. It still goes red before the fix and green after. Prefer no new test over a bad one (mostly tests mocks, encodes implementation details, depends on timing or global state).

## Report

Report evidence, not outcome:

- The failing-before test or check and the failure it produced.
- The passing-after run and any nearby validation.
- If failing-before evidence could not be shown, why, and the closest check used instead.
