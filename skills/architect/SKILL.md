---
name: architect
description: Sketch types, signatures, and module structure before code, in deep-module vocabulary, then keep the sketch current while implementation fills in.
disable-model-invocation: true
---

# Architect

Design **deep modules**: a lot of behavior behind a small interface, placed at a clean seam, testable through that interface.

Sent here only for the vocabulary? Use Vocabulary, Principles, and Designing for testability, and skip Steps.

## Steps

1. Trace every system the change touches: callers, owners of each piece of state, and dependencies. Done when you can name each module the change crosses and the category of each dependency: in-process, local-substitutable, remote but owned, or true external (`${CLAUDE_SKILL_DIR}/DEEPENING.md`, `DEEPENING.md` beside this SKILL.md, says how each is tested).
2. Sketch two different shapes: types, signatures, and module boundaries for each. For a large or contested design, read `${CLAUDE_SKILL_DIR}/DESIGN-IT-TWICE.md` (`DESIGN-IT-TWICE.md` beside this SKILL.md) in full and follow its steps instead of sketching alone. Done when two shapes differ in where the seams sit, not only in names.
3. Pick the shape where each piece of state has one owner, each task has one way to do it, and callers need to know least. Run the deletion test on every new module. Done when the choice is stated with its reason in the vocabulary below.
4. While implementation fills in, check each piece against the sketch. When the code forces a change, update the sketch first. When workarounds repeat, redesign instead of patching. Done when the landed code and the sketch describe the same shape.

## Vocabulary

Use these terms exactly, so the language stays consistent across sketches and reviews.

- **Module**: anything with an interface and an implementation, at any scale: function, class, package, or a slice across tiers. Not "unit", "component", or "service".
- **Interface**: everything a caller must know to use the module correctly: the type signature plus invariants, ordering constraints, error modes, required configuration, and performance characteristics. Not "API" or "signature", which name only the type-level part.
- **Implementation**: the code inside a module. Say "adapter" when the seam is the topic, "implementation" otherwise.
- **Depth**: leverage at the interface, the behavior a caller or test can exercise per unit of interface it must learn. **Deep** means much behavior behind a small interface; **shallow** means the interface is nearly as complex as the implementation. Depth is not a ratio of implementation lines to interface lines; that rewards padding.
- **Seam**: a place where behavior can change without editing that place; the location where an interface lives. Where the seam goes is its own decision. Not "boundary", which collides with a DDD bounded context.
- **Adapter**: a concrete thing that satisfies an interface at a seam. It names a role, not a size: a Postgres repository is a small adapter with a large implementation.
- **Leverage**: what callers get from depth. One implementation pays back across N call sites and M tests.
- **Locality**: what maintainers get from depth. Change, bugs, knowledge, and verification concentrate in one place.

## Principles

- **Depth belongs to the interface.** A deep module can be built from small swappable parts. Those parts sit behind **internal seams** used by the module's own tests, never exposed through the **external seam**.
- **Deletion test.** Imagine deleting the module. If complexity vanishes, it was a pass-through. If complexity reappears across N callers, it earns its keep.
- **The interface is the test surface.** Callers and tests cross the same seam. A test that must reach past the interface means the module is probably the wrong shape.
- **One adapter means a hypothetical seam; two adapters mean a real one.** Introduce a seam only where something varies across it.
- **Shrink the interface.** Fewer methods, simpler parameters, more complexity hidden inside: fewer methods need fewer tests, fewer parameters need less setup.

## Designing for testability

- Accept dependencies instead of creating them: `processOrder(order, paymentGateway)`, not a function that builds its own gateway.
- Return results instead of producing side effects: `calculateDiscount(cart): Discount`, not `applyDiscount(cart): void` mutating the cart.

## Going deeper

- Deepening a cluster of shallow modules, given its dependencies: read `${CLAUDE_SKILL_DIR}/DEEPENING.md` (`DEEPENING.md` beside this SKILL.md) for dependency categories, seam discipline, and replace-don't-layer testing.
- Comparing radically different interfaces with parallel subagents: read `${CLAUDE_SKILL_DIR}/DESIGN-IT-TWICE.md`.
