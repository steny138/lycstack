# Logic prototype

The logic branch of `prototype.md` (beside this file). Build one self-contained HTML file, a **shareable demo**, that lets anyone drive a state model by clicking buttons. It fits questions about business logic, state transitions, or data shape: the kind of thing that looks reasonable on paper but only feels wrong once pushed through real cases ("does this state machine handle X then Y?", "can this data model represent...?", "what should this API feel like?"). For "what should this look like?", use `prototype-ui.md` beside this file instead.

Because it is one file with nothing to install, a non-developer (a designer, a PM, a domain expert) can feel the model for themselves, so it speaks their language, not the code's.

1. **State the question.** One paragraph naming the state model and the question, in a visible intro at the top of the demo, not just a comment, so it can be checked later whether or not the user is watching now.
2. **Isolate the logic in a portable module.** Put the logic that answers the question in one `<script>` block written as a small, pure module that lifts into the real codebase later. Pick the shape that fits the question, not the one easiest to wire to a page:
   - a pure reducer `(state, action) => state`, when actions are discrete events and state is one value;
   - a state machine with explicit states and transitions, when "which actions are legal right now" is part of the question;
   - a small set of pure functions over a plain data type, when there is no implicit current state;
   - a class or module with a clear method surface, when the logic owns ongoing internal state.

   Keep it pure: the page calls into the module, and the module never touches the DOM, `document`, or button handlers. Done when the module would run unchanged outside the page.
3. **Build the HTML shell.** One file of plain HTML/CSS/JS with everything inline: it opens by double-click and survives being emailed around, with no framework, bundler, or server. Every label is in **domain language**: buttons and state read like the business, not the reducer. Lay it out top to bottom:
   1. **Title and one-line explanation** of what the demo explores (the question from step 1).
   2. **Current state**: the full relevant state as a readable panel of labelled fields (not a raw JSON dump), re-rendered after every click, calling out what just changed where that helps.
   3. **Free-play buttons**: one per action, always available, each dispatching its action and re-rendering.
   4. **Guided walkthroughs**: one **scenario** per tab, each with a short plain-language description (the situation and what to watch for) above its ordered steps. Each step is a real button that performs the action and advances. Starting a walkthrough resets to a known initial state, so it runs the same way every time. Cover the awkward cases: the happy path, a tricky edge case, an attempt at something that should be illegal.

   Keep it clean and restrained: clear typography, generous spacing, one accent colour, nothing that competes with the state and the buttons.
4. **Hand it over.** Give the user the file path, or open it for them. The interesting moments are "wait, that shouldn't be possible" and "I assumed X would be different": those are bugs in the _idea_, which is the point. Add actions or scenarios when asked.
5. **Capture** per `prototype.md`: the validated module lifts into the real build through `feature.md`; the HTML shell stays on the throwaway branch, where as one self-contained file it remains trivially re-runnable. The shell itself never ships to production.

The prototype answers one question: in-memory state unless persistence is the question, no tests, no generalising for later needs.
