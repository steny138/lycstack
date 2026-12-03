---
name: diagnosing-bugs
description: "Diagnosis loop for hard bugs and performance regressions: a tight red loop first, then minimise, hypothesise, instrument, fix."
disable-model-invocation: true
---

# Diagnosing Bugs

A discipline for hard bugs. Run every phase in order; skip one only with a stated reason.

Read `GLOSSARY.md` and the ADRs in the area you touch, when they exist, for a clear model of the modules involved.

## Redact

You will show commands, outputs, and captured artifacts. Write `<REDACTED>` in place of every secret. Build loops against env vars so credentials stay in the environment. Captured artifacts carry auth headers: quote only the lines that carry the signal. If the redacted output is not enough to diagnose, say so and ask the user.

## Phase 1: Build a feedback loop

**This is the skill.** With a **tight** pass/fail signal that goes **red** on _this_ bug, bisection, hypothesis-testing, and instrumentation all just consume it, and you will find the cause. Without one, reading code will not save you. Spend disproportionate effort here: be aggressive, be creative, refuse to give up.

### Ways to build one, roughly in this order

1. **Failing test** at whatever seam reaches the bug: unit, integration, e2e.
2. **Curl / HTTP script** against a running dev server.
3. **CLI invocation** with a fixture input, diffing stdout against a known-good snapshot.
4. **Headless browser script** (Playwright / Puppeteer) asserting on DOM, console, or network.
5. **Replay a captured trace**: save a real request, payload, or event log to disk and replay it through the code path in isolation.
6. **Throwaway harness**: a minimal subset of the system (one service, mocked deps) that hits the bug path in one call.
7. **Property / fuzz loop**: for "sometimes wrong output", run 1000 random inputs and look for the failure.
8. **Bisection harness**: if the bug appeared between two known states (commit, dataset, version), automate "boot at X, check" and `git bisect run` it.
9. **Differential loop**: the same input through old vs new version (or two configs), diffing outputs.
10. **Human-in-the-loop script**, last resort, when a human must click: copy `scripts/hitl-loop.template.sh` beside this SKILL.md (`${CLAUDE_SKILL_DIR}/scripts/hitl-loop.template.sh`) to a scratch path and edit its steps. The Bash tool has no interactive stdin, so ask the user to run `bash <copy>` in their own terminal and paste back the `KEY=VALUE` lines it prints.

### Tighten the loop

Treat the loop as a product. Make it faster (cache setup, skip unrelated init, narrow scope), sharper (assert the specific symptom, not "didn't crash"), and more deterministic (pin time, seed RNG, isolate the filesystem, freeze network). A 30-second flaky loop is barely a loop; a 2-second deterministic one is tight.

### Non-deterministic bugs

Aim for a **higher reproduction rate**, not a clean repro: loop the trigger 100×, parallelise, add stress, narrow timing windows, inject sleeps. Keep raising the rate until it is debuggable (50% is; 1% is not).

### When you cannot build a loop

Stop and say so. List what you tried. Ask the user for (a) access to an environment that reproduces it, (b) a redacted captured artifact (HAR file, log dump, core dump, timestamped screen recording), or (c) permission to add temporary production instrumentation. Hypothesising waits for a loop.

### Completion criterion

Phase 1 is done when you can name **one command** (script path, test invocation, curl) that you have **already run** (show the invocation and its redacted output) and that is:

- [ ] **Red-capable**: drives the real bug path and asserts the **user's exact symptom**, so it goes red on this bug and green once fixed.
- [ ] **Deterministic**: same verdict every run (flaky bugs: a pinned, high reproduction rate).
- [ ] **Fast**: seconds, not minutes.
- [ ] **Agent-runnable**: runs unattended, or through the human-in-the-loop script.

Reading code to build a theory before this command exists is the exact failure this skill prevents. No red-capable command, no Phase 2.

## Phase 2: Reproduce and minimise

Run the loop and watch it go red. Confirm:

- [ ] It produces the failure the **user** described, not a nearby different one. Wrong bug, wrong fix.
- [ ] It reproduces across runs (or at a debuggable rate).
- [ ] You captured the exact symptom (error message, wrong output, timing) for later phases to verify against.

Then shrink the repro to the **smallest scenario that still goes red**: cut inputs, callers, config, data, and steps one at a time, re-running after each cut. A minimal repro shrinks the hypothesis space and becomes the regression test in Phase 5. Done when **every remaining element is load-bearing**: removing any one turns the loop green.

## Phase 3: Hypothesise

Write **3–5 ranked hypotheses** before testing any; a single hypothesis anchors on the first plausible idea. Each is **falsifiable**:

> "If <X> is the cause, then <changing Y> will make the bug disappear / <changing Z> will make it worse."

A hypothesis without a prediction is a vibe: sharpen or discard it.

Show the ranked list to the user, then proceed with your ranking without waiting. They may re-rank instantly from domain knowledge ("we just deployed a change to #3") or rule some out.

## Phase 4: Instrument

Map each probe to one prediction from Phase 3, and change one variable at a time. Prefer a debugger or REPL (one breakpoint beats ten logs), then targeted logs at the boundaries that distinguish hypotheses. Log only what a prediction needs.

**Tag every debug log** with a unique prefix such as `[DEBUG-a4f2]`, so cleanup is one grep.

**Performance regressions**: logs are usually the wrong probe. Establish a baseline measurement first (timing harness, `performance.now()`, profiler, query plan), then bisect; add a targeted log only when it explains a measured result. Measure first, fix second.

## Phase 5: Fix and regression test

Write the regression test **before the fix**, at a **correct seam**: one where the test exercises the real bug pattern as it occurs at the call site. A seam too shallow to replicate the triggering chain (a single-caller test for a multi-caller bug) gives false confidence. **If no correct seam exists, that is the finding**: the architecture prevents locking the bug down; Phase 7 hands it off.

If the fix is one you should not make here (see Phase 7), leave it unapplied, run the Phase 6 items that still apply, and go to Phase 7.

With a correct seam:

1. Turn the minimised repro into a failing test at that seam.
2. Watch it fail for the intended reason.
3. Apply the fix.
4. Watch it pass.
5. Re-run the Phase 1 loop against the original, un-minimised scenario.

## Phase 6: Cleanup

Done when all hold:

- [ ] The original repro no longer reproduces (Phase 1 loop re-run).
- [ ] The regression test passes, or the missing seam is handed off in Phase 7.
- [ ] No `[DEBUG-...]` instrumentation remains (grep the prefix).
- [ ] Throwaway prototypes are deleted or moved to a clearly marked debug location.
- [ ] The confirmed hypothesis is stated in the commit or PR message, so the next debugger learns.

## Phase 7: Hand off what this session won't fix

Some findings outlive the session:

- **No correct seam** (Phase 5).
- **A fix you should not make here**: the cause is confirmed, but the fix is too large, reaches outside your scope, or needs a design decision only the user can make.
- **Other instances of the same pattern**: only ones you confirmed by reading the code.

Draft one hand-off per finding, carrying what the diagnosis established: the red loop command, the confirmed hypothesis and those ruled out, and, for a missing seam, why every available seam is too shallow. Redact as above. Put the drafts in your report, and in `.scratch/<task>/progress.md` when it exists. Filing an issue is a write others can see: file only the drafts the user approves, with the repo's tracker CLI (for GitHub, `gh issue create`).

Skip this phase when none of the three applies.
