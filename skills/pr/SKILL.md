---
name: pr
description: "Write a PR body: a summary visual, before/after evidence, and merge danger."
disable-model-invocation: true
---

# PR body

Write the PR body from this template. Write the prose by `../technical-writing/SKILL.md` (read it in full first), and use the domain language from `GLOSSARY.md` when it exists. Open each section with its content: no preamble, brief prose.

```markdown
## Summary

<In the reader's words, explain the problem, the change they will notice, and how to check it. One sentence can cover a small fix.>

<For a complex flow, show before and after in Mermaid. Otherwise use a short diff-sketch or tree when it clarifies the change.>

## Evidence

- **Before:** <screenshot/output/failing test run>
  **After:** <screenshot/output/passing test run>

## Merge Danger

**Door:** <one-way or two-way>

<optional: description>

**Blast Radius:** <one-word description>

<optional: potential ramifications of merge>
```

Done when every section is filled from facts about this diff and the evidence is output you or the tests actually produced.

## Summary

Pick the smallest view that makes the key point clear; usually one, sometimes several. Place each visual next to the short text it supports, and keep only the calls, files, props, states, and boundaries the reader needs.

- Logic or an algorithm as pseudocode:

```text
on(save)
  if content is unchanged
    return cached result
  write new content
  return fresh result
```

- Runtime control flow as a call tree:

```text
submitForm
  createSession
    persistPrompt
    launchAgent
  navigateToSession
```

- UI structure as a component tree, with the state and module boundaries that matter:

```text
<SessionPage> (apps/example/src/routes/session.tsx)
  useSessionEvents()
  <SessionToolbar>
    <RunSkillButton> (packages/ui)
```

- File responsibility or a broad refactor as a shallow file tree:

```text
src/
├── commands/       # parses user actions
├── sessions/       # owns session state
└── transport/      # sends API requests
```

- Component interaction, control flow, or data flow as Mermaid:

```mermaid
sequenceDiagram
    participant User
    participant UI
    participant Daemon
    User->>UI: choose command
    UI->>Daemon: send expanded prompt
    Daemon-->>UI: stream result
```

- A `diff` when the point is what changes inside a shape that already exists. Match the diff to the topic: a component tree, a file layout, a call tree, or control flow.

```diff
 submitForm
   createSession
     persistPrompt
+    expandSkillMention
     launchAgent
   navigateToSession
+    subscribeToEvents
```

```diff
 on(save)
-  write content
+  if content is unchanged
+    return cached result
+  write new content
+  invalidate cache
```

- The whole block when most of it is new, when omitted context would hide ownership or order, or when the reader needs a copyable target shape.
- For a visual UI, layout, state comparison, or concept too dense for Mermaid, one focused HTML file: a diagram, an infographic, or a short slide deck, matching the product's colors, type, and components, with real labels and data. Open it for the user, and put a working link or screenshot of it beside the summary text it supports.

## Evidence

Show concrete before and after proof that the change works. Screenshots are best when the change is visual and the environment can capture them. Next best is execution: test results or console output, naming the exact test that failed before and passes after, in pseudocode.

## Merge Danger

**Door**: a two-way door can be walked back; a one-way door cannot. Cheap rollback means lower risk. Destructive actions and hard-to-reverse decisions (data migrations, deletions, published contracts) are one-way doors.

**Blast radius**: the scope of what the change could affect if it is wrong. Consider every consumer: layout shift, breakage for callers, mobile responsiveness, and the like.
