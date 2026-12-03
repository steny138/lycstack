# Design it twice

Explore radically different interfaces for one module with parallel subagents, then pick. The first idea is rarely the best. Uses the vocabulary in `SKILL.md` beside this file and the dependency categories in `DEEPENING.md`.

## 1. Frame the problem space

Write the user a short explanation of:

- the constraints any new interface must satisfy,
- the dependencies it relies on, with their categories,
- a rough code sketch that makes the constraints concrete. It illustrates; it does not propose.

Show it, then go straight to step 2. The user reads while the subagents work. Done when the framing is posted.

## 2. Spawn subagents

Spawn at least three subagents in parallel with the Agent tool. Each designs a radically different interface. Tell each to do the work itself and spawn no further agents.

Give each a technical brief, separate from the user-facing framing: file paths, coupling details, dependency categories, and what sits behind the seam. Include the vocabulary from `SKILL.md` and the project's domain terms (its `GLOSSARY.md`, when one exists). Give each a different constraint:

- "Minimize the interface: one to three entry points. Maximize leverage per entry point."
- "Maximize flexibility: support many use cases and extension."
- "Optimize for the most common caller: make the default case trivial."
- When cross-seam dependencies exist: "Design around ports and adapters."

Each subagent returns:

1. The interface: types, methods, parameters, invariants, ordering, error modes.
2. A usage example from a caller.
3. What the implementation hides behind the seam.
4. Dependency strategy and adapters.
5. Trade-offs: where leverage is high and where it is thin.

Done when every subagent has returned all five parts.

## 3. Present and compare

Present the designs one at a time, then compare them in prose by depth, locality, and seam placement. Finish with your recommendation and its reason; propose a hybrid when parts of different designs combine well. Give a strong read, not a menu.
