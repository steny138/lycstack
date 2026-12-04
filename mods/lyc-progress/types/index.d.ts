/** A task's status as lyc-mode's progress template spells it; `n/a: reason` reads as `n/a`. */
export type TaskStatus = 'pending' | 'in-progress' | 'done' | 'blocked' | 'n/a'

/** Derived from the tasks: the template has no file-level status. */
export type ProgressStatus = 'running' | 'blocked' | 'completed'

export type Task = {
  title: string
  status: TaskStatus
}

export type Progress = {
  /** The `# ` heading. */
  title: string
  /** The playbook named by the last entry under `## Playbooks`, or null. */
  playbook: string | null
  /** **Workspace:** without backticks, or null when absent. */
  workspace: string | null
  /** **Branch:** without backticks, or null when absent. */
  branch: string | null
  status: ProgressStatus
  tasks: Task[]
}

/** The session's checkout: its repo root and current branch (`''` when detached). */
export type Checkout = {
  root: string
  branch: string
}

export type Bound = {
  /** Absolute path of the progress file. */
  path: string
  /** The `<task>` slug, read off the path. */
  id: string
  /** When the current task became current, ms since epoch. */
  taskStartedAt: number
  /** Seconds each finished task took, by task index; only tasks finished in this session. */
  durations: Record<number, number>
  progress: Progress
  /** The checkout the file was bound under; a refresh that no longer names it unbinds. */
  checkout: Checkout
}

declare module 'claude-code' {
  interface PluginState {
    'lyc-progress': {
      bound: Bound | null
      tick: number
    }
  }
}
