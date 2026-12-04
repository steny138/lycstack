import type { Bound, Progress, ProgressStatus, Task, TaskStatus } from '../types'

const TASK_STATUSES: readonly TaskStatus[] = ['pending', 'in-progress', 'done', 'blocked', 'n/a']

const PROGRESS_PATH = /\.scratch\/([^/]+)\/progress\.md$/

/** The `<task>` slug of a lyc-mode progress file path, or null when it is not one. */
export const progressId = (path: string): string | null => PROGRESS_PATH.exec(path)?.[1] ?? null

/** The first progress file path a shell command names (a python or sed edit), or null. */
export const progressPathIn = (command: string): string | null =>
  /[^\s'"=]*\.scratch\/[^/\s'"*]+\/progress\.md/.exec(command)?.[0] ?? null

const isFinished = (task: Task): boolean => task.status === 'done' || task.status === 'n/a'

/** A bold field's value (`**Branch:** x`), backticks stripped; null when absent or still the template placeholder. */
const field = (text: string, name: string): string | null => {
  const raw = new RegExp(`^\\*\\*${name}:\\*\\*[ \\t]*(.*)$`, 'm').exec(text)?.[1]?.trim()
  if (raw === undefined || raw === '' || raw.startsWith('<')) return null
  const quoted = /`([^`]*)`/.exec(raw)?.[1]

  return (quoted ?? raw).trim()
}

/** The playbook of the last dated entry under `## Playbooks`. */
const latestPlaybook = (text: string): string | null => {
  const section = /^## Playbooks[ \t]*\n([\s\S]*?)(?=^## |(?![\s\S]))/m.exec(text)?.[1] ?? ''
  const entries = [...section.matchAll(/^-\s+\d{4}-\d{2}-\d{2}\s+([\w-]+)/gm)]

  return entries.at(-1)?.[1] ?? null
}

/** Reads a lyc-mode progress file into its summary. */
export const parseProgress = (text: string): Progress => {
  // `### 2. Title (status)`: full-width parentheses, and a note after the status (`n/a: reason`, `done，review 修正`), both occur.
  const tasks: Task[] = [...text.matchAll(/^###\s+\d+\.\s*(.*?)\s*[(（]([^)）]*)[)）]\s*$/gm)].map(match => {
    const word = /^[\w/-]+/.exec(match[2] ?? '')?.[0] ?? ''
    const status = (TASK_STATUSES as readonly string[]).includes(word) ? (word as TaskStatus) : 'pending'

    return { title: match[1] ?? '', status }
  })
  const status: ProgressStatus =
    tasks.length > 0 && tasks.every(isFinished) ? 'completed' : tasks.some(task => task.status === 'blocked') ? 'blocked' : 'running'
  const branch = field(text, 'Branch')

  return {
    title: /^# (.+)$/m.exec(text)?.[1]?.trim() ?? '',
    playbook: latestPlaybook(text),
    workspace: field(text, 'Workspace'),
    branch: branch === 'none' ? '' : branch,
    status,
    tasks,
  }
}

const withoutTrailingSlash = (path: string): string => path.replace(/\/+$/, '')

/** Whether a progress file belongs to this checkout: its Workspace is the repo root and its Branch the current one. */
export const matches = (progress: Progress, root: string, branch: string): boolean =>
  progress.workspace !== null && progress.branch !== null &&
  withoutTrailingSlash(progress.workspace) === withoutTrailingSlash(root) && progress.branch === branch

/** Index of the task being worked on: the first neither done nor n/a, or the count when all are. */
export const currentIndex = (progress: Progress): number => {
  const i = progress.tasks.findIndex(task => !isFinished(task))

  return i < 0 ? progress.tasks.length : i
}

/** Folds a fresh parse into the bound record, timing the task that just finished. */
export const advance = (bound: Bound, progress: Progress, now: number): Bound => {
  const before = currentIndex(bound.progress)
  const after = currentIndex(progress)
  if (after <= before) return { ...bound, progress }

  // Every task from the old current up to the new one finished in this span; credit the span to the first.
  const durations = { ...bound.durations, [before]: Math.round((now - bound.taskStartedAt) / 1000) }

  return { ...bound, progress, durations, taskStartedAt: now }
}

/** `4m` / `1h 5m` / `32s`: the short form for a task's duration. */
export const brief = (seconds: number): string => {
  if (seconds < 60) return `${seconds}s`
  const h = Math.floor(seconds / 3600)
  const m = Math.round((seconds % 3600) / 60)

  return h > 0 ? `${h}h ${m}m` : `${m}m`
}
