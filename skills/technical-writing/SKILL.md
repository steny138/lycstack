---
name: technical-writing
description: Layered standard for English technical writing (Diátaxis, Google developer style, STE, Global English), for docs, RFCs, readmes, PR descriptions, and commit messages.
disable-model-invocation: true
---

# Technical writing

Scope: English output only. For prose in another language, apply `../unslop/SKILL.md` alone.

Write so a tired engineer understands on the first read.

- Cut every word that does no work.
- Use the short, everyday word: "use", not "utilize".
- When a rule makes a sentence worse, fix the sentence another way or leave it alone.
- Write the real symbol, file, flag, or command name, not a synonym or a description of it.
- Use the words a developer would say out loud. Say what a named pattern means the first time.

Apply `../unslop/SKILL.md` (read it in full) to every text this skill touches. It owns the slop catalog: AI vocabulary, filler, hedging, formatting tells.

## Vary the rhythm

- Mix sentence lengths. Split the sentence that carries two thoughts. Keep the long sentence that carries one.
- Have a view in explanation. Keep reference dry.
- Be specific. Not "schema changes can cause issues" but "a column rename fails the build".

## Pick the mode first (Diátaxis)

One document, one mode. Split and link when a second mode creeps in.

- **Tutorial: learning by doing.** Say what the learner will build. Every step produces a visible result, and you say what they should see. Explanation gets one clause and a link.
- **How-to: steps to a goal.** Solve the reader's problem. Assume competence. Action only. Allow forks. Name the guide by the task.
- **Reference: facts for lookup.** Only describe. Be dry, complete, and sure. Mirror the structure of the thing described.
- **Explanation: understanding and why.** One bounded topic. Give context: design decisions, history, constraints, alternatives. Opinion belongs here and nowhere else.

## Write sentences to the reader (Google developer style)

- Talk to the reader as "you", in the present tense.
- Say who does what. Use passive only when the actor is unknown or beside the point.
- Write instructions as commands. Put the condition before the instruction and the common case first.
- No buzzwords, no figurative language, no "please", and never "simply", "easy", or "quickly" in a procedure.
- Start with the content, not an announcement of it. Vary the opening phrase of consecutive sentences.
- Link with words that say where the link goes.
- Headings carry the point, in sentence case. One h1 per page, no skipped levels.
- Numbered lists for sequences, bullets for everything else. Introduce a list with a complete sentence. Keep items parallel.
- Code goes in code font. UI elements go in bold. Use serial commas. Drop "etc.".

## Make statements load one at a time (STE)

- One instruction per sentence. One thought per sentence everywhere else.
- Split instructions longer than about 20 words and other sentences longer than about 25.
- Put the warning or condition before the step it guards.
- Keep "the" and "a".
- Give each word one meaning, and pick one word per action.
- Write procedures as direct commands in the active voice.
- Prefer a finite verb to an "-ing" word.

## Leave no sentence open to two readings (Global English)

- Keep words like "only" and "not" next to the word they change.
- Break up long noun strings.
- Make every "it", "they", and "this" point at one obvious thing. Point "this" and "which" at a noun, never at a whole clause.
- Keep the verbs and the small words that show structure, such as "that".
- Repeat the article in a series when it prevents a misread. Say which parts "and" or "or" joins.
- Use periods, not semicolons or em dashes. No slashes, and no "(s)". Make text in parentheses a full grammatical unit.
- Call each thing by one name, everywhere.
- Use literal words: no idioms, colloquialisms, Latin abbreviations, or metaphors.

## PRs, commits, and code samples

- PR descriptions and commit messages are writing too. Every layer except Diátaxis applies to them.
- A PR body is a briefing a reviewer can read in under a minute. Link agent logs, SHA lists, and metric tables instead of pasting them.
- Product UI strings follow the product's copy guidelines, not this skill.
- Write real paths. Make every count or tree claim true at the commit that lands it, and include the command that regenerates it.
