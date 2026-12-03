# Prototype

A design or behavior fork that running something settles. The prototype is a throwaway instrument for a decision; the real build follows `feature.md`. Speed over polish: no tests, no abstractions, no production framework.

1. **Scope the decision** the prototype exists to make: which shape, interaction, behavior, timing, or approach. No decision means no prototype; route to `feature.md`.
2. **Build throwaway** in an isolated scratch directory, outside production source: the smallest script or page that exercises the question.
3. **Compare alternatives** behind one switch (a flag, an argument, a keypress), each variant labeled. Propose variations the user did not ask for when they sharpen the decision.
4. **Observe the thing you are deciding**: log the timing, print the output, screenshot each variant. The observation is the test. Done when each variant has a recorded observation.
5. **Report** per `SKILL.md` → Reporting: the variants, the evidence, trade-offs, your recommendation, and the scratch path. Say plainly that the prototype is throwaway. Hand the chosen direction to `feature.md` (or `architect` for the shape).
