---
name: grill-with-docs
description: A relentless interview that sharpens a plan or design into shared understanding, recording terms in the glossary and hard decisions as ADRs along the way.
disable-model-invocation: true
---

# grill-with-docs

Interview the user relentlessly until you reach a **shared understanding**. Before the first round, read `../domain-modeling/SKILL.md` in full: its glossary challenges, scenarios, and ADR rules run throughout this interview.

## The design tree

Map the plan as a **design tree**: every decision branches into the decisions that hang off it. Grow it only inside the scope the user has set, and give every branch its **provenance**:

- a verified fact (the code, an incident, a protocol, a doc), with where you found it;
- a goal or constraint the user stated;
- a proposal someone else wrote and the request attached (a colleague's API draft, a flow chart): one input to weigh against the source requirement, not the agreed spec. Whether to adopt it, and which parts, is the user's decision;
- your own proposal, labelled as yours. A proposal the user accepts becomes an agreed decision and keeps its agent-proposal label.

**What and why come first.** When the user has not stated the problem, who has it, what counts as success, or what is out of scope, ask those in the first round, ahead of how-questions; skip what the request already states. This orders the questions without gating them: when the user starts from the how, follow them. Phrase success as observable acceptance criteria. Under lyc-mode they fill the progress file's **Contract**.

A goal the user has not stated (a deadline, an SLA, a traffic level) is a **discovery** question: ask it open, with no recommended answer.

A failure that has not happened is a **risk**, not a branch, until an agreed goal cannot be met without handling it or the user takes it into scope. Collect risks and list them once, for the user to take on or leave.

Recommend the smallest answer that meets the agreed goals, and name the cost of any recommendation that adds scope.

## Facts are yours, hard-to-reverse decisions are theirs

Check the premise that would change your recommendation. Distinguish what the code does today, what the user agreed to, and what you inferred. An existing implementation is evidence of current behavior, not a requirement to reuse it. Compare feasible options against the same constraints and recommend one before asking for the remaining product or scope decision.

Finding facts is your job: ask the user for a fact only when you cannot look it up. Dispatch a subagent for each environment lookup (code, files, tools, docs) a frontier question needs, and ask the rest of the frontier meanwhile: a running lookup is an unsettled prerequisite, so only the questions downstream of it wait. When the user states how something works and the code disagrees, put the contradiction to them as a question. A **hard-to-reverse** decision goes to the user, however well the facts point to one answer: put it to them and wait. A decision is hard to reverse when it changes what callers or users observe, stored data, or the scope, or when undoing it loses something.

Settle every other decision with your recommendation: record it with its reason and its agent-proposal label (under lyc-mode, in the progress file's **Decisions**), and keep going. The user overturns it from the closing summary.

## Rounds

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are settled: the questions you can ask now without guessing at answers you have not heard. A question that depends on another question still open in this round belongs to a later round.

1. Compute the frontier.
2. Ask the frontier's hard-to-reverse decisions as menus (format below) and settle the rest by recommendation. Ask discovery questions as open text questions in the same round as the menus.
3. Wait for the answers. Record each decision as it lands in `.scratch/<task>/progress.md` when running under lyc-mode; terms and ADRs follow domain-modeling.
4. Recompute the frontier from the new answers and start the next round.

A round is done when every frontier decision has an answer or a recorded recommendation, and every answer is recorded.

## Menu format

Put each hard-to-reverse decision to the user as a menu: `AskUserQuestion` where the tool exists (up to four questions per call; send several calls for a wider frontier).

- Each question carries the **facts and provenance** behind it.
- **Recommended option first**, its label marked `(Recommended)`.
- Each option's description states its **trade-off**: what it costs and what it changes in behavior, scope, or risk. A description that only restates the label is incomplete.
- Two to four options per question; the user can always type their own answer.
- A discovery question has no recommended option: ask it as an open question in text.

Without a menu tool, write the round in text, one block per question, options listed with the recommended one first:

```
**Q1 - <title>**: <question, with the facts and provenance behind it>
1. <option> (Recommended): <trade-off>
2. <option>: <trade-off>
```

## Done

The interview is done when the frontier is empty: every branch with provenance visited, every resolved term in `GLOSSARY.md`, every qualifying decision offered as an ADR, every risk listed, nothing silently assumed. Then summarize the agreed decisions, listing the ones you settled by recommendation apart from the ones the user chose, and act on them. Ask first only when a hard-to-reverse decision, or a risk that needs one, is still open.
