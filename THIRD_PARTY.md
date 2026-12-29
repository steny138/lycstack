# Third-party sources

Several lycstack skills are adapted and rewritten from the MIT-licensed projects below. The rewritten files keep the original behavior where it mattered and change wording, structure, and tool references. The original license notices follow.

## mattpocock-skills

- Source: `steny138/mattpocock-skills` 1.3.15, a fork of Matt Pocock's agent skills.
- Adapted into: `grill-with-docs` (with `grilling`), `domain-modeling`, `tdd`, `review` (from `code-review`), `diagnosing-bugs`, `pr`, `writing-for-agents`, `research`, `architect` (vocabulary from `codebase-design`), and lyc-mode's progress file (from `to-plan` / `implement`) and `prototype` playbook.
- `mods/lyc-progress` is ported from the fork's `mods/plan-progress` 1.4.3. Its stepper layout and cat animation are carried unchanged. The cat illustrations in `mods/lyc-progress/assets/` are steny138's own. The pixel cat in `hooks/sprite.ts` is the run cycle of "Free Tiny cat with all animations" by KiriSoft Store (https://kirisoft-store.itch.io/free-tiny-cat-with-all-animations), recolored.

```
MIT License

Copyright (c) 2026 Matt Pocock

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## humanlayer/skills (`show-me`)

- Source: `humanlayer/skills`, `plugins/show-me/skills/show-me/SKILL.md` by Dex Horthy, carried into mattpocock-skills' `pr` (see its CREDITS.md).
- Adapted into: the Summary visuals guidance in `pr`.
- License: MIT, Copyright (c) 2026 HumanLayer (same terms as the text below).

## pstack

- Source: `cursor/plugins`, folder `pstack` 0.15.50 (commit `ee0b0d82edfc`, 2026-12-03).
- Adapted into: lyc-mode's structure, triggers, `worker.md`, and playbooks (from `poteto-mode`), the twelve `principle-*` skills, `unslop`, `technical-writing`, `no-comments`, `architect`, `bro`, `ketchup`, `how`, `why`, `recall`, `correct`, `reflect`, `benchmark-checklist`, and the `tdd` gates.

```
MIT License

Copyright (c) 2026 Lauren Tan

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
