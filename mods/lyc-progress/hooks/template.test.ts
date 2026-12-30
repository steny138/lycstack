import { expect, test } from 'claude-code/testing'

import template from '../fixtures/progress-template'
import { parseProgress } from './progress'

const fill = (pattern: RegExp, value: string) => (text: string) => {
  expect(pattern.test(text)).toBe(true)
  return text.replace(pattern, value)
}

const STATUS_PLACEHOLDER = /^(### 1\. Build )\(<([^>]*)>\)$/m

const opened = [
  fill(/^\*\*Workspace:\*\*.*$/m, '**Workspace:** /repo'),
  fill(/^\*\*Branch:\*\*.*$/m, '**Branch:** feat/x'),
].reduce((text, step) => step(text), String(template))

test('a freshly opened template has no title and no tasks to draw', async () => {
  const p = parseProgress(opened)
  expect(p.workspace).toBe('/repo')
  expect(p.title).toBe('')
  expect(p.tasks).toEqual([])
})

const filled = [
  fill(/^- <YYYY-MM-DD> <playbook> — .*$/m, '- 2026-12-08 feature — why'),
  fill(/^(### 1\. )<Playbook step>/m, '$1Build'),
].reduce((text, step) => step(text), opened)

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
