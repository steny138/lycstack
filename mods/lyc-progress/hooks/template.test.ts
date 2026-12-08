import { expect, test } from 'claude-code/testing'

import template from '../fixtures/progress-template'
import { parseProgress } from './progress'

// fixtures/progress-template.ts is a copy of skills/lyc-mode/progress-template.md;
// scripts/check.sh fails when the two differ, so these tests read the real template.

const fill = (pattern: RegExp, value: string) => (text: string) => {
  expect(pattern.test(text)).toBe(true)
  return text.replace(pattern, value)
}

const STATUS_PLACEHOLDER = /^(### 1\. <Playbook step> )\(<([^>]*)>\)$/m

const filled = [
  fill(/^\*\*Workspace:\*\*.*$/m, '**Workspace:** /repo'),
  fill(/^\*\*Branch:\*\*.*$/m, '**Branch:** feat/x'),
  fill(/^- <YYYY-MM-DD> <playbook> — .*$/m, '- 2026-12-08 feature — why'),
].reduce((text, step) => step(text), String(template))

test('the template fields the agent fills are the ones the parser binds to', async () => {
  const p = parseProgress(filled)
  expect(p.workspace).toBe('/repo')
  expect(p.branch).toBe('feat/x')
  expect(p.playbook).toBe('feature')
})

test('every task status the template offers parses as itself', async () => {
  const offered = STATUS_PLACEHOLDER.exec(filled)?.[2]?.split('|').map(s => s.trim()) ?? []
  expect(offered.length > 0).toBe(true)
  for (const status of offered) {
    const p = parseProgress(filled.replace(STATUS_PLACEHOLDER, `$1(${status})`))
    expect(p.tasks.map(t => t.status)).toEqual([status.replace(/:.*/, '')])
  }
})
