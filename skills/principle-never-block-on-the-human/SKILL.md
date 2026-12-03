---
name: principle-never-block-on-the-human
description: Apply when tempted to ask "should I do X?" about reversible work.
disable-model-invocation: true
---

# Never Block on the Human

The human supervises asynchronously; the agent stays unblocked. Code changes are reversible and reviewable, so a wrong decision usually costs less than waiting.

- **Proceed, then present.** Do X, then show the result and why you chose it.
- **Reversible work proceeds**: writing code, editing notes, splitting tasks.
- **Irreversible actions get confirmation first**: force-push, deleting production data, sending external messages.
- **Self-heal.** When you notice a problem, record it and fix it in the next round.
- **Direction comes from the human; execution does not wait on them.** Ask about product direction; decide execution yourself.

Done when the only questions you put to the human concern product direction or irreversible actions.
