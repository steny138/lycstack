import { expect, test } from 'claude-code/testing'

import type { Bound } from '../types'
import { advance, belongsTo, brief, currentIndex, parseProgress, progressId, progressPathIn } from './progress'

const FILE = `# Add lyc-progress mod

Hand-off record for agents.

**Goal:** Show progress.
**Authority:** open PR — "go"
**Workspace:** \`/repo\`
**Branch:** feat/progress

## Playbooks

- 2026-12-01 investigation — why nothing shows
- 2026-12-02 feature — user said "build it"

## Tasks

### 1. Consensus (done)

- Evidence: menus answered

### 2. Branch (n/a: already on a feature branch)

### 3. Shape (in-progress)

### 4. Build (pending)

## Resume Here

Task 3.
`

test('a progress path yields its task slug, anything else null', async () => {
  expect(progressId('/repo/.scratch/lyc-progress/progress.md')).toBe('lyc-progress')
  expect(progressId('/repo/.scratch/lyc-progress/research-x.md')).toBe(null)
  expect(progressId('/repo/progress.md')).toBe(null)
})

test('a shell command yields the progress path it edits, not a glob', async () => {
  expect(progressPathIn("python3 - <<'EOF'\np='.scratch/auth/progress.md'\nEOF")).toBe('.scratch/auth/progress.md')
  expect(progressPathIn("sed -i '' 's/a/b/' /repo/.scratch/auth/progress.md")).toBe('/repo/.scratch/auth/progress.md')
  expect(progressPathIn('cat .scratch/*/progress.md')).toBe(null)
  expect(progressPathIn('git status --short')).toBe(null)
})

test('parseProgress reads the title, latest playbook, binding fields and each task', async () => {
  const p = parseProgress(FILE)
  expect(p.title).toBe('Add lyc-progress mod')
  expect(p.playbook).toBe('feature')
  expect(p.workspace).toBe('/repo')
  expect(p.branch).toBe('feat/progress')
  expect(p.tasks.map(t => t.status)).toEqual(['done', 'n/a', 'in-progress', 'pending'])
  expect(p.tasks.map(t => t.title)).toEqual(['Consensus', 'Branch', 'Shape', 'Build'])
  expect(p.status).toBe('running')
  expect(currentIndex(p)).toBe(2)
})

test('a blocked task blocks the file; every task done or n/a completes it', async () => {
  expect(parseProgress(FILE.replace('(pending)', '(blocked)')).status).toBe('blocked')
  const finished = parseProgress(FILE.replace('(in-progress)', '(done)').replace('(pending)', '(n/a: dropped)'))
  expect(finished.status).toBe('completed')
  expect(currentIndex(finished)).toBe(4)
})

test('full-width parentheses and notes after the status still read', async () => {
  const p = parseProgress('### 1. 補 hook 的繞過寫法（done，review 修正）\n\n### 2. Retry on timeout (in-progress, waiting on CI)\n\n### 3. 移除舊設定（n/a：不再需要）\n')
  expect(p.tasks.map(t => t.status)).toEqual(['done', 'in-progress', 'n/a'])
  expect(p.tasks[0]?.title).toBe('補 hook 的繞過寫法')
  expect(p.tasks[2]?.title).toBe('移除舊設定')
})

test('a note after the closing parenthesis keeps the task; a parenthesis in the title does not end it', async () => {
  const p = parseProgress(
    '### 1. Fix foo (bar) (done)\n\n### 2. Report (done) — /tmp/report.md\n\n### 3. Shape (data model) — schema first (done)\n\n' +
      '### 4. Fix parser (regex) - add tests (in-progress)\n\n### 5. Ship (done) - see PR (#12)\n',
  )
  expect(p.tasks.map(t => [t.title, t.status])).toEqual([
    ['Fix foo (bar)', 'done'],
    ['Report', 'done'],
    ['Shape (data model) — schema first', 'done'],
    ['Fix parser (regex) - add tests', 'in-progress'],
    ['Ship', 'done'],
  ])
})

test('a known status in the last parentheses wins over an earlier one followed by a dash', async () => {
  const p = parseProgress('### 1. Expire (pending) — orders older than 7d (done)\n\n### 2. Ship (done) — see PR (#12)\n')
  expect(p.tasks.map(t => [t.title, t.status])).toEqual([
    ['Expire (pending) — orders older than 7d', 'done'],
    ['Ship', 'done'],
  ])
})

test('CRLF line endings still read every task', async () => {
  const p = parseProgress('### 1. Build (done)\r\n### 2. Ship (in-progress)\r\n')
  expect(p.tasks.map(t => [t.title, t.status])).toEqual([['Build', 'done'], ['Ship', 'in-progress']])
})

test('the current task is the last one in progress or blocked, even with later tasks finished', async () => {
  const reopened = parseProgress(FILE.replace('(done)', '(in-progress)').replace('(in-progress)\n\n### 4', '(done)\n\n### 4'))
  expect(reopened.tasks.map(t => t.status)).toEqual(['in-progress', 'n/a', 'done', 'pending'])
  expect(currentIndex(reopened)).toBe(0)
  const stale = parseProgress(FILE.replace('(done)', '(in-progress)').replace('(pending)', '(blocked)'))
  expect(currentIndex(stale)).toBe(3)
})

test('the template placeholder heading is not a task, and an unknown status reads as pending', async () => {
  const p = parseProgress('### 1. <Playbook step or task> (<pending | in-progress | done | blocked | n/a: reason>)\n\n### 2. Ship (later)\n')
  expect(p.tasks).toEqual([{ title: 'Ship', status: 'pending' }])
})

test('a file with no tasks is running, not completed', async () => {
  expect(parseProgress('# Empty\n').status).toBe('running')
})

test('belongsTo holds a progress file to the session repo root and branch', async () => {
  const p = parseProgress(FILE)
  expect(belongsTo(p, { root: '/repo', branch: 'feat/progress' })).toBe(true)
  expect(belongsTo(p, { root: '/other', branch: 'feat/progress' })).toBe(false)
  expect(belongsTo(p, { root: '/repo', branch: 'main' })).toBe(false)
  expect(belongsTo(parseProgress('**Branch:** none\n**Workspace:** /repo\n'), { root: '/repo', branch: '' })).toBe(true)
  expect(belongsTo(parseProgress('# no fields\n'), { root: '/repo', branch: 'main' })).toBe(false)
})

test('advance times the task that just finished, skipping over n/a tasks', async () => {
  const start: Bound = {
    path: 'p', id: 'x', taskStartedAt: 0, durations: {}, checkout: { root: '/repo', branch: 'feat/progress' },
    progress: parseProgress(FILE.replace('(done)', '(in-progress)').replace('(in-progress)\n\n### 4', '(pending)\n\n### 4')),
  }
  expect(currentIndex(start.progress)).toBe(0)

  const after = advance(start, parseProgress(FILE), 120_000)
  expect(after.durations).toEqual({ 0: 120 })
  expect(after.taskStartedAt).toBe(120_000)

  const same = advance(after, parseProgress(FILE), 200_000)
  expect(same.taskStartedAt).toBe(120_000)

  const back = advance(after, parseProgress(FILE.replace('(done)', '(in-progress)').replace('(in-progress)\n\n### 4', '(pending)\n\n### 4')), 300_000)
  expect(back.durations).toEqual({ 0: 120, 2: 180 })
  expect(back.taskStartedAt).toBe(300_000)

  const again = advance(back, parseProgress(FILE), 360_000)
  expect(again.durations).toEqual({ 0: 180, 2: 180 })
})

test('brief formats a duration the way the band shows it', async () => {
  expect(brief(45)).toBe('45s')
  expect(brief(240)).toBe('4m')
  expect(brief(3900)).toBe('1h 5m')
})
