# Prototype

A design or behavior fork that running something settles. The prototype is throwaway code that answers one question; the real build follows `feature.md`. Speed over polish: no tests, no abstractions, no error handling beyond what makes it run. You own the decision: pick the branch, propose variations the user did not ask for, and recommend, rather than asking.

1. **Scope the decision** the prototype exists to make: which shape, interaction, behavior, timing, or approach. No decision means no prototype; route to `feature.md`. Then pick the branch and read its file in full, from the `playbooks/` folder beside this file:
   - logic, state transitions, or data shape ("does this model feel right?") → `${CLAUDE_SKILL_DIR}/playbooks/prototype-logic.md`, a one-file HTML demo over a pure logic module;
   - what something should look like → `${CLAUDE_SKILL_DIR}/playbooks/prototype-ui.md`, 3 to 5 structurally different variants on a host page behind a URL-synced switcher;
   - timing or behavior of something that already runs → the smallest script that exercises the question.

   When the branch is ambiguous, take the one matching the surrounding code (a backend module → logic, a page or component → UI) and state the assumption at the top of the prototype. Done when **Decisions** in the progress file names the question and the branch.
2. **Gather references** when the design space is open: search for prior art, summarize themes, palettes, and layouts, and pick the directions to build yourself, naming them under **Decisions**. Mark `n/a: direction set` otherwise.
3. **Build throwaway** in a scratch location outside the work branch's production source: a separate git worktree on a throwaway branch `prototype/<task>`, never merged. Follow the branch file, plus these rules:
   - **Trivial to run**: one command for anything that needs a server, one double-clicked file for a logic demo. Record the command under **Decisions**.
   - **No persistence**: state lives in memory and mutations hit stubs. When persistence is the question, use a scratch database or local file named so it reads as "PROTOTYPE, wipe me".
   - **Surface the state**: after every action or variant switch, print or render the full relevant state so the change is visible.
4. **Compare alternatives** behind one switch (a flag, an argument, a keypress, a `?variant=` param), each variant labeled.
5. **Observe the thing you are deciding**: log the timing, print the output, or screenshot each variant and drive its interaction. The observation is the test. Done when each variant has a recorded observation.
6. **Capture.** Commit the prototype to its throwaway branch. Under **Decisions**, record the question, the verdict (the user's pick, or your recommendation until they pick), the branch name, and the run command. Only the validated decision (and, for logic, the pure module) moves into the real build.
7. **Report** per `SKILL.md` → Reporting: the variants, the evidence, trade-offs, your recommendation, the throwaway branch, and how to run it. Say plainly that the prototype is throwaway. Hand the chosen direction to `feature.md` (or `../../architect/SKILL.md` for the shape); the verdict stays under **Decisions** as settled, reopened only when the user asks.
