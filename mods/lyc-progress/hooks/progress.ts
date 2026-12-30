import type { Bound, Checkout, Progress, ProgressStatus, Task, TaskStatus } from '../types'

const TASK_STATUSES: readonly TaskStatus[] = ['pending', 'in-progress', 'done', 'blocked', 'n/a']

const PROGRESS_PATH = /\.scratch\/([^/]+)\/progress\.md$/

const TASK_HEADING = /^###[ \t]+\d+\.[ \t]*(?<rest>.*?)[ \t\r]*$/gm
const STATUS_AT_END = /^(?<title>.*?)\s*[(（](?<status>[^)）]*)[)）]$/
const STATUS_THEN_NOTE = /^(?<title>.*?)\s*[(（](?<status>(?:pending|in-progress|done|blocked|n\/a)\b[^)）]*)[)）][ \t]*[—–-]/

const statusWord = (text: string): string => /^[\w/-]+/.exec(text)?.[0] ?? ''

const isTaskStatus = (word: string): word is TaskStatus => (TASK_STATUSES as readonly string[]).includes(word)

/**
 * A known status in the last parentheses wins: `### 4. Expire (pending) — older than 7d (done)` reads `done`. Otherwise
 * a known status may carry a note after a dash: `### 7. Ship (done) — see PR (#12)`. Any other parentheses at the end
 * read `pending`. progress.sh's task_state applies the same rule.
 */
const parseTask = (rest: string): Task | null => {
  const end = STATUS_AT_END.exec(rest)
  const endWord = statusWord(end?.groups?.status ?? '')
  if (end && isTaskStatus(endWord)) return { title: end.groups?.title ?? '', status: endWord }
  const noted = STATUS_THEN_NOTE.exec(rest)
  if (noted) return { title: noted.groups?.title ?? '', status: statusWord(noted.groups?.status ?? '') as TaskStatus }

  return end ? { title: end.groups?.title ?? '', status: 'pending' } : null
}

export const DETACHED = ''

export const progressId = (path: string): string | null => PROGRESS_PATH.exec(path)?.[1] ?? null

export const progressPathIn = (command: string): string | null =>
  /[^\s'"=]*\.scratch\/[^/\s'"*]+\/progress\.md/.exec(command)?.[0] ?? null

export const isFinished = (task: Task): boolean => task.status === 'done' || task.status === 'n/a'

const isTemplatePlaceholder = (value: string): boolean => value.startsWith('<')

const field = (text: string, name: string): string | null => {
  const raw = new RegExp(`^\\*\\*${name}:\\*\\*[ \\t]*(.*)$`, 'm').exec(text)?.[1]?.trim()
  if (raw === undefined || raw === '' || isTemplatePlaceholder(raw)) return null
  const quoted = /`([^`]*)`/.exec(raw)?.[1]

  return (quoted ?? raw).trim()
}

const latestPlaybook = (text: string): string | null => {
  const section = /^## Playbooks[ \t]*\n([\s\S]*?)(?=^## |(?![\s\S]))/m.exec(text)?.[1] ?? ''
  const entries = [...section.matchAll(/^-\s+\d{4}-\d{2}-\d{2}\s+([\w-]+)/gm)]

  return entries.at(-1)?.[1] ?? null
}

export const parseProgress = (text: string): Progress => {
  const tasks: Task[] = [...text.matchAll(TASK_HEADING)].flatMap(match => {
    const task = parseTask(match.groups?.rest ?? '')
    return task === null || isTemplatePlaceholder(task.title) ? [] : [task]
  })
  const title = /^# (.+)$/m.exec(text)?.[1]?.trim() ?? ''
  const status: ProgressStatus =
    tasks.length > 0 && tasks.every(isFinished) ? 'completed' : tasks.some(task => task.status === 'blocked') ? 'blocked' : 'running'
  const branch = field(text, 'Branch')

  return {
    title: isTemplatePlaceholder(title) ? '' : title,
    playbook: latestPlaybook(text),
    workspace: field(text, 'Workspace'),
    branch: branch === 'none' ? DETACHED : branch,
    status,
    tasks,
  }
}

const withoutTrailingSlash = (path: string): string => path.replace(/\/+$/, '')

export const belongsTo = (progress: Progress, checkout: Checkout): boolean =>
  progress.workspace !== null && progress.branch !== null &&
  withoutTrailingSlash(progress.workspace) === withoutTrailingSlash(checkout.root) && progress.branch === checkout.branch

const isActive = (task: Task): boolean => task.status === 'in-progress' || task.status === 'blocked'

/**
 * The task being worked on: the last one marked in-progress or blocked, since steps loop back (a review fix reopens
 * Build) and an agent may leave an earlier step unticked; with none active, the first unfinished task.
 */
export const currentIndex = (progress: Progress): number => {
  const active = progress.tasks.findLastIndex(isActive)
  if (active >= 0) return active
  const i = progress.tasks.findIndex(task => !isFinished(task))

  return i < 0 ? progress.tasks.length : i
}

export const advance = (bound: Bound, progress: Progress, now: number): Bound => {
  const before = currentIndex(bound.progress)
  const after = currentIndex(progress)
  if (after === before) return { ...bound, progress }
  // Time adds up per task: a reopened task keeps its first round, and a task left unticked keeps its time.
  const spent = Math.round((now - bound.taskStartedAt) / 1000)
  const durations =
    before < bound.progress.tasks.length ? { ...bound.durations, [before]: (bound.durations[before] ?? 0) + spent } : bound.durations

  return { ...bound, progress, durations, taskStartedAt: now }
}

export const brief = (seconds: number): string => {
  if (seconds < 60) return `${seconds}s`
  const h = Math.floor(seconds / 3600)
  const m = Math.round((seconds % 3600) / 60)

  return h > 0 ? `${h}h ${m}m` : `${m}m`
}
