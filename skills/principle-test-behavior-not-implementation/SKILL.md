---
name: principle-test-behavior-not-implementation
description: Tests assert what the code's users can observe, so they catch broken behavior and survive internal changes.
disable-model-invocation: true
---

# Test Behavior, Not Implementation

A test is a claim about what users of the code observe through its interface: return values, errors, state they can read back, and effects on outside systems. Private helpers, internal call order, and intermediate data are implementation.

Judge each test against two imagined edits:

- **Break the behavior** (a wrong value, a skipped or doubled effect). If the test still passes, it proves nothing. Usual causes: a loose assertion, an expected value computed by the code under test, an assertion on data the test built itself.
- **Change the internals** while keeping every observable result. If the test fails, it is pinned to the implementation.

Keep a test that catches the first edit and survives the second; rewrite or delete the rest.

- Drive the code through its public interface with a concrete input, and derive the expected value from the requirement.
- What an external service receives is behavior; a call to an internal helper is not.
- Pair "this never happens" with a case where it does happen.
- Assert the error type callers branch on, not the message.

Done when every test you touched catches the first edit and survives the second.
