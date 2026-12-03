# Pause safely

The user asks to stop or pause. Leave a checkpoint a cold-start session can resume from. On "keep going", "don't stop", or "run until done", do not pause.

1. **Stop at a safe boundary.** Finish the current atomic step or back out of it. Start nothing new; stop any running subagents.
2. **Take no irreversible action to pause.** No PR and no push unless one was already out.
3. **Make the work durable.** Commit this task's uncommitted edits as one `wip:` commit on the current branch, staging only its own files; leave the user's staged and unrelated changes as they are, and keep the progress file unstaged. If the tree is broken, say so in one line of the commit body.
4. **Update the progress file**: task statuses, evidence gathered so far, and **Resume Here** naming the first action, the files to inspect, and the gotchas the next session would hit. Link evidence that already exists (saved output, a PR, a transcript) instead of copying it.
5. **Report** per `SKILL.md` → Reporting: where you stopped, what is on disk, the commits made and whether the tree is clean, and the first action on resume. This is a pause, not a final report.
