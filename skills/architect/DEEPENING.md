# Deepening

How to deepen a cluster of shallow modules safely, given its dependencies. Uses the vocabulary in `SKILL.md` beside this file: module, interface, seam, adapter.

## Dependency categories

Classify each dependency of the candidate. The category decides how the deepened module is tested across its seam.

1. **In-process**: pure computation, in-memory state, no I/O. Always deepenable: merge the modules and test through the new interface directly. No adapter.
2. **Local-substitutable**: has a local test stand-in (PGLite for Postgres, an in-memory filesystem). Deepenable when the stand-in exists. Tests run the stand-in; the seam stays internal, with no port at the external interface.
3. **Remote but owned (ports and adapters)**: your own services across a network. Define a port at the seam. The deep module owns the logic; the transport is an injected adapter. Tests use an in-memory adapter; production uses HTTP, gRPC, or a queue. Recommendation shape: "Define a port at the seam, with an HTTP adapter for production and an in-memory adapter for tests, so the logic sits in one deep module even though it is deployed across a network."
4. **True external (mock)**: third-party services you do not control. The deepened module takes the dependency as an injected port; tests provide a mock adapter.

## Seam discipline

- Introduce a port only when at least two adapters are justified, typically production and test. A single-adapter seam is indirection.
- Keep internal seams internal. Tests that use them do not make them part of the interface.

## Testing: replace, don't layer

- Write new tests at the deepened module's interface. They assert observable outcomes, not internal state.
- Delete the old unit tests on the shallow modules once the interface tests cover them.
- A test that must change when the implementation changes is testing past the interface.
