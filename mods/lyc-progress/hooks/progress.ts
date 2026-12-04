import type { Bound, Checkout, Progress, ProgressStatus, Task, TaskStatus } from '../types'

const TASK_STATUSES: readonly TaskStatus[] = ['pending', 'in-progress', 'done', 'blocked', 'n/a']

const PROGRESS_PATH = /\.scratch\/([^/]+)\/progress\.md$/

const TASK_HEADING = /^###\s+\d+\.\s*(?<title>.*?)\s*[(（](?<status>[^)）]*)[)）]\s*$/gm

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
  const tasks: Task[] = [...text.matchAll(TASK_HEADING)].map(match => {
    const word = /^[\w/-]+/.exec(match.groups?.status ?? '')?.[0] ?? ''
    const status = (TASK_STATUSES as readonly string[]).includes(word) ? (word as TaskStatus) : 'pending'

    return { title: match.groups?.title ?? '', status }
  })
  const status: ProgressStatus =
    tasks.length > 0 && tasks.every(isFinished) ? 'completed' : tasks.some(task => task.status === 'blocked') ? 'blocked' : 'running'
  const branch = field(text, 'Branch')

  return {
    title: /^# (.+)$/m.exec(text)?.[1]?.trim() ?? '',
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

export const currentIndex = (progress: Progress): number => {
  const i = progress.tasks.findIndex(task => !isFinished(task))

  return i < 0 ? progress.tasks.length : i
}

export const advance = (bound: Bound, progress: Progress, now: number): Bound => {
  const before = currentIndex(bound.progress)
  const after = currentIndex(progress)
  if (after <= before) return { ...bound, progress }

  const durations = { ...bound.durations, [before]: Math.round((now - bound.taskStartedAt) / 1000) }

  return { ...bound, progress, durations, taskStartedAt: now }
}

export const brief = (seconds: number): string => {
  if (seconds < 60) return `${seconds}s`
  const h = Math.floor(seconds / 3600)
  const m = Math.round((seconds % 3600) / 60)

  return h > 0 ? `${h}h ${m}m` : `${m}m`
}
