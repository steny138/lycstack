# Eval

Use this when the user asks to compare agent workflows or measure a skill, prompt, or grader change. The deliverable is a verdict with retained evidence.

1. **Define the comparison.** Name the decision, observable behavior, baseline, candidate, and success criterion. Record the fixture, input, allowed tools and authority, model, and stopping rule. Keep them matched across arms unless one is the variable being tested. Done when the same result would earn the same verdict in either arm.
2. **Calibrate the grader.** Run it against a known failure and a known pass before using it to score an agent. Prefer tool calls or artifacts that show the behavior. For a claimed improvement, include a case that exercises the changed behavior. Done when the grader distinguishes both controls.
3. **Run and retain.** Save each attempt's verdict and output pointer, including retries. Classify proven quota, sandbox, setup, or grader failures as invalid runs and record the cause separately. Keep unexpected agent behavior in the score when the harness worked. Done when the planned runs have results or the stopping rule is reached.
4. **Decide from valid runs.** Report valid pass/fail counts for each arm, invalid attempts with causes, and any measured cost or time at matched scope. Separate evidence for the changed behavior from existing regression coverage. When the samples cannot settle the comparison, record it as inconclusive and name the missing observation. Done when the conclusion can be traced to specific attempts.

**Reply** per `SKILL.md` → Reporting: the decision the runs support, the evidence paths, and what remains inconclusive.
