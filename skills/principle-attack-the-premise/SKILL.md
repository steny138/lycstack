---
name: principle-attack-the-premise
description: Apply when two or more fixes sharing one premise have failed the same gate; test the premise before writing another fix.
disable-model-invocation: true
---

# Attack the Premise

When two or more fixes that share a premise fail the same gate, suspect the premise, not the fixes.

1. **Write the premise down**: the one sentence every failed fix assumed.
2. **Test it directly.** Find an observation that would come out differently if the premise were false, and make it. Look at how the failures are distributed, not only how large they are.
3. **If the evidence contradicts it**, look for what the failures share that the premise did not predict. If one part always lands on the losing side, change what puts it there rather than adding a mechanism that cleans up after it.

The next fix starts only after the premise is written down and its test has run.
