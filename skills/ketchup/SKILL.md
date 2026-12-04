---
name: ketchup
description: Catch the user up on what changed since their last message, and list every item waiting on them with what they need to decide it.
disable-model-invocation: true
---

# Ketchup

Catch the user up on what changed in this chat since the last message they wrote before `/ketchup`, so they understand each change, not only where it stands. Then lay out every call waiting on them so they can make it from your reply alone. Notifications and subagent results are not their messages. Assume the user remembers their last message and nothing after it.

Write in the language of the user's request. Use the voice of `../bro/SKILL.md` (read it in full), not its task: plain words, short sentences, one person catching up another. Say what changed for the user, not how you did it: "the tests pass", not "CI is green". Include hashes, file paths, commands, build numbers, and test counts only when the user needs one to act. Call each PR, branch, or agent by a name the user knows. Give a fact the context it needs to make sense, or leave it out.

## Gather what changed

This turn is read-only: make visuals only from what you already have; change no code, start no app or job, post nothing.

1. Collect your own work since that message, subagent reports, and messages from anyone else in this chat. If a lyc-mode progress file (`.scratch/<task>/progress.md`) exists for this work, read its **Tasks** and **Resume Here**.
2. Check the current state of each PR, CI run, and agent this chat touched. Check each number you will show against its source, and say so when you correct one.
3. Collect every **action item**: a call or step only the user can take (a product choice, an approval, an irreversible action, access you lack), including one raised before their last message that still waits. Work you can still do yourself is not an action item, and a call is never invented to fill the reply. A step the user did not ask for and the work does not need gets one line and no visual, and only when it is irreversible and waiting on them.
4. For each item, collect its link, what it changes for users, the evidence behind your pick, its risk, and your pick. One call can cover many items (each PR in a set awaiting merge). Write "unknown" for a fact the call needs that you lack; omit a link you lack.

Gathering is done when every touched PR, run, and agent has a checked current state and every waiting item has its five facts or an explicit "unknown".

## Write the reply

Spend words on the calls, not the story. Keep what happened under 100 words (pictures excluded), shorter when less happened, and leave out work that changed nothing for the user. Give each item about 30 words; the reply grows with the item count. Two items need well under 150 words in all (pictures excluded); thirty need far more. Every item appears in full: no count in place of a list, no link in place of an item. A link can add depth, but the reply alone must be enough to decide.

1. **Open** with one short sentence naming what waits on the user, or saying nothing does. If nothing happened and nothing waits, say so and stop.
2. **What happened, pictures first.** Embed the screenshots and videos the work produced, then any diagram that explains a change. Then one short bullet per thing the user asked for: what came of it, and whether it is done, still running, failed, or not checked. Write each line as you would say it aloud: "Search was slow from a missing index", not "Search review: done". Name any bug found and fixed on the way. Each line stays true read alone: mark work still waiting on the user as pending, and leave its details to the action items, stated once there. Under the summary, at most three short lines that change what the user knows or must do, then one line naming work left that you can do yourself.
3. **Action items.** Ask the call the user owns (merge, approve, pick) and give your pick. Your pick includes any step you would take first, anything that must happen first, and anything that cannot be undone. Give the number or link of each PR, issue, or agent a call is about, also in a call between options.

Fit the shape to the call:

- **One item:** one bullet with the call, your pick, what it changes for users, the evidence, and its risk, naming the item once.
- **Items sharing a call:** write the call and your pick once, then one bullet per item, riskiest first: link and name, what it changes for users, evidence, risk. Name an item's pick only where it differs.
- **A call between options:** every option the work weighed, each with what it gets the user, what it costs, and its current state when there is one. Those costs are the risk; add no separate risk line. When screenshots above show the options, put each option's gain and cost under its screenshot.

Give each item's risk even when low ("Low risk: only the colors change"). Say what waiting costs only when it is more than a delay (a deadline, lost data).

## Visuals

A visual is a picture: a screenshot, a video, a Mermaid diagram, a chart, or a generated image. A Markdown table is not a visual.

Draw when a picture beats sentences: how a design or system works, a PR stack or dependency chain with each PR's state, a before and after of a fix, options side by side. Draw only connected things; status lists and action-item lists stay as text. State each fact once, across text and visuals.

Keep each visual readable at a glance: at most six boxes, at most eight words each, labels in words a person would say. A fact that needs a sentence goes in the text, or nowhere.

Embed screenshots and videos inline when the change is visible. A visible change with none gets "No screenshot yet," on its summary line, plus what changed on screen. Use a Mermaid diagram for how things connect and a chart for numbers, drawn only from facts you have. Picture only screens you captured, chart only real numbers, and link only artifacts that exist.
