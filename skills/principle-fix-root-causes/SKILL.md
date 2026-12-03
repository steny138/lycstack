---
name: principle-fix-root-causes
description: Trace each symptom to the first place the system went wrong and fix it there, for every instance of the pattern.
disable-model-invocation: true
---

# Fix Root Causes

Fix the fault, not the place where it surfaced. The **root cause** is the first place the system did something it should not, or failed to handle a state it should handle.

1. **Reproduce.** Get the symptom to happen on demand before changing code.
2. **Ask "why" until the answer is a wrong decision in the code.** When stuck, instrument and read the actual state instead of reasoning about it.
3. **Judge the triggering state.** If it is legitimate, handle it where the code broke. If it should never exist, find what produced it: a check at the symptom only hides the bug. Guards, retries, swallowed errors, clamped values, and discarded state are the usual hiding places; each is a fix only when the state it handles is legitimate.
4. **Fix the pattern.** Find every place with the same fault and fix them all.
5. **Leave a signal.** If the deciding fact took a deep dig, propose the cheap, always-on signal (a log line, an assertion, a metric) that would have shown it at first look.

Done when the reproduction passes, the fix sits at the root, and every instance of the pattern is handled.
