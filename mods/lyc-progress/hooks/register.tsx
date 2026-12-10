import { atom, read, update } from 'claude-code'
import type { EngineInterface, Register } from 'claude-code'

import type { Bound, Checkout, Progress, Task } from '../types'
import { type FoldState, displayWidth, foldedAt, layout, offsetBefore, truncate } from './layout'
import { DETACHED, advance, belongsTo, brief, currentIndex, isFinished, parseProgress, progressId, progressPathIn } from './progress'
import { FRAME_COUNT, COLUMNS as PICTURE_COLUMNS, ROWS as PICTURE_ROWS, frameFile, pictureFor } from './picture'
import { COLUMNS as CAT_COLUMNS, ROWS as CAT_ROWS, frameFor, type Mood } from './sprite'

const FRAME_MS = 175
const POLL_MS = 3000
const CAT_KEY = 'cat'
const CAT_ALT = '=^.^='
// Denials in a row, about a second of frames, before the cat gives up the picture. A lone denial is a race the
// engine loses while the Image is still mounting (no image id yet) or its sink is busy, not a terminal without pictures.
// Once a blit has drawn, no run of denials counts: the terminal draws pictures, and a dialog that takes the band (an
// AskUserQuestion) leaves the clock blitting an Image that is not mounted for as long as it is open.
const DENIALS_TO_FALL_BACK = 6

const bound = atom({ plugin: 'lyc-progress', key: 'bound' } as const, null)
const tick = atom({ plugin: 'lyc-progress', key: 'tick' } as const, 0)

// The cat follows the current task: a blocked task elsewhere shows its own ⛔ while the current one is still worked on.
const moodOf = (b: Bound): Mood =>
  b.progress.status === 'completed'
    ? 'done'
    : b.progress.tasks[currentIndex(b.progress)]?.status === 'blocked'
      ? 'blocked'
      : 'running'

const currentCheckout = async ($: EngineInterface): Promise<Checkout | null> => {
  const run = await $.process
    .run(['git', 'rev-parse', '--show-toplevel', '--abbrev-ref', 'HEAD'], { cwd: await $.session.cwd(), timeoutMs: 5000 })
    .catch(() => null)
  if (run === null || run.exitCode !== 0) return null
  const [root, branch] = run.stdout.trim().split('\n')
  if (!root) return null

  return { root, branch: branch === undefined || branch === 'HEAD' ? DETACHED : branch }
}

const candidate = async ($: EngineInterface, path: string, checkout: Checkout): Promise<Progress | null> => {
  const text = await $.fs.read(path).catch(() => null)
  if (text === null) return null
  const progress = parseProgress(text)

  return belongsTo(progress, checkout) && progress.status !== 'completed' ? progress : null
}

const bind = async ($: EngineInterface, path: string, progress: Progress, checkout: Checkout): Promise<void> => {
  const id = progressId(path)
  if (id === null) return
  const now = await $.clock.now()
  await update($, bound, () => ({ path, id, taskStartedAt: now, durations: {}, progress, checkout }))
}

const scan = async ($: EngineInterface): Promise<void> => {
  const checkout = await currentCheckout($)
  if (checkout === null) return
  const dirs = await $.fs.list(`${checkout.root}/.scratch`).catch(() => [])
  let best: { path: string; progress: Progress; mtimeMs: number } | null = null
  for (const dir of dirs) {
    if (dir.kind !== 'dir') continue
    const path = `${checkout.root}/.scratch/${dir.name}/progress.md`
    const stat = await $.fs.stat(path).catch(() => null)
    if (stat === null || (best !== null && stat.mtimeMs <= best.mtimeMs)) continue
    const progress = await candidate($, path, checkout)
    if (progress !== null) best = { path, progress, mtimeMs: stat.mtimeMs }
  }
  if (best !== null) await bind($, best.path, best.progress, checkout)
}

const absolute = async ($: EngineInterface, path: string): Promise<string> =>
  path.startsWith('/') ? path : `${await $.session.cwd()}/${path}`

const loadFrames = async ($: EngineInterface): Promise<string[] | null> => {
  const readFrame = (n: number) =>
    $.fs.read(frameFile($.plugin.root, n), { as: 'bytes' }).then(
      bytes => (typeof bytes?.base64 === 'string' ? bytes.base64 : null),
      () => null,
    )
  const frames = await Promise.all(Array.from({ length: FRAME_COUNT }, (_, i) => readFrame(i + 1)))

  return frames.every(frame => frame !== null) ? frames : null
}

const refresh = async ($: EngineInterface): Promise<void> => {
  const current = await read($, bound)
  if (current === null) return
  const text = await $.fs.read(current.path).catch(() => null)
  if (text === null) return
  const progress = parseProgress(text)
  const now = await $.clock.now()
  await update($, bound, b => (b === null || !belongsTo(progress, b.checkout) ? null : advance(b, progress, now)))
}

export const register: Register = on => {
  let bandId: string | null = null
  let frame = 0
  let lastMtime = 0
  let frames: string[] | null = null
  let deniedInARow = 0
  let isImageDenied = false
  let isImageChecked = false
  const isPictured = () => frames !== null && !isImageDenied
  let hasCat = false

  on('session.start', async ($, e, next) => {
    $.clock.every(FRAME_MS, () => {
      void (async () => {
        const b = await read($, bound)
        if (b === null || bandId === null) return
        frame += 1
        const mood = moodOf(b)
        const pictured = isPictured() ? frames : null
        if (hasCat && pictured === null) {
          if (mood === 'running') void $.ui.blit({ requestId: bandId, key: CAT_KEY, cells: frameFor(mood, frame) })
        } else if (hasCat && pictured !== null && (mood === 'running' || !isImageChecked)) {
          const result = await $.ui.blit({ requestId: bandId, key: CAT_KEY, source: pictureFor(pictured, mood, frame) })
            .catch((error: unknown) => ({ deny: String(error) }))
          if (result.deny === undefined) {
            isImageChecked = true
            deniedInARow = 0
          } else if (++deniedInARow >= DENIALS_TO_FALL_BACK && !isImageChecked) {
            isImageDenied = true
            $.ui.invalidate('ui.render')
          }
        }
        if (frame % Math.round(1000 / FRAME_MS) === 0) await update($, tick, n => n + 1)
      })()
    })

    void loadFrames($).then(loaded => {
      frames = loaded
      if (loaded !== null) $.ui.invalidate('ui.render')
    })

    $.clock.every(POLL_MS, () => {
      void (async () => {
        const b = await read($, bound)
        if (b === null) return
        const stat = await $.fs.stat(b.path).catch(() => null)
        if (stat === null || stat.mtimeMs === lastMtime) return
        lastMtime = stat.mtimeMs
        await refresh($)
      })()
    })

    await scan($)

    return next(e)
  })

  on('prompt.submit', async ($, e, next) => {
    const b = await read($, bound)
    if (b?.progress.status === 'completed') await update($, bound, () => null)

    return next(e)
  })

  on('tool.call', async ($, e, next) => {
    const result = await next(e)
    if (e.tool === 'Bash' && /\bgit\s+(?:checkout|switch)\b/.test(e.command)) {
      await update($, bound, () => null)
      await scan($)

      return result
    }
    const named = e.tool === 'Bash' ? progressPathIn(e.command) : 'file_path' in e && typeof e.file_path === 'string' ? e.file_path : null
    if (named === null || progressId(named) === null) return result
    const path = await absolute($, named)

    const b = await read($, bound)
    if (b?.path === path) {
      if (e.tool !== 'Read') await refresh($)

      return result
    }
    const checkout = await currentCheckout($)
    const progress = checkout === null ? null : await candidate($, path, checkout)
    if (progress !== null && checkout !== null) await bind($, path, progress, checkout)

    return result
  })

  on('ui.render', { component: 'AbovePrompt' }, async ($, e, next) => {
    const b = await read($, bound)
    if (b === null || b.progress.tasks.length === 0 || e.props.hasSurvey) {
      hasCat = false

      return next(e)
    }
    await read($, tick)
    bandId = e.requestId
    hasCat = e.surface === 'terminal'

    const { Box, Text } = $.ui.resolve(e)
    const now = await $.clock.now()
    const tasks = b.progress.tasks
    const current = currentIndex(b.progress)
    const mood = moodOf(b)
    const columns = e.props.bodyColumns
    // Each node, segment and label follows its own task's status, not its position: steps loop back, so a task after
    // the current one may already be done.
    const isShownFinished = (task: Task) => isFinished(task) || mood === 'done'
    const finished = tasks.map((task): FoldState => (task.status === 'n/a' ? 'skipped' : isShownFinished(task) ? 'done' : 'open'))
    const grid = layout(tasks.map(task => task.title), current, columns - 1, finished)
    const shown = tasks.slice(grid.from, grid.to)
    const isBlocked = (task: Task | undefined) => task?.status === 'blocked'

    const nodeOf = (k: number): { glyph: string; color: string; dim: boolean } => {
      const task = tasks[k]
      if (task === undefined) return mood === 'done' ? { glyph: '●', color: 'success', dim: false } : { glyph: '○', color: 'text', dim: true }
      if (isBlocked(task)) return { glyph: '⛔', color: 'error', dim: false }
      if (isShownFinished(task)) return { glyph: '●', color: 'success', dim: false }
      if (k === current || task.status === 'in-progress') return { glyph: '●', color: 'warning', dim: k !== current }

      return { glyph: '○', color: 'text', dim: true }
    }
    const labelOf = (task: Task, index: number) =>
      task.status === 'n/a'
        ? { color: 'text', dim: true }
        : isBlocked(task)
          ? { color: 'error', dim: false }
          : isShownFinished(task)
            ? { color: 'success', dim: false }
            : index === current
              ? { color: 'warning', dim: false }
              : { color: 'text', dim: true }

    const currentOffset = offsetBefore(grid, Math.min(current, tasks.length - 1))
    const pictured = isPictured() ? frames : null
    const catLeft = Math.max(0, Math.min(columns - (pictured === null ? CAT_COLUMNS : PICTURE_COLUMNS), currentOffset))

    let cat = null
    if (e.surface === 'terminal') {
      const { Image, Raster } = $.ui.resolve(e)
      cat = (
        <Box marginLeft={catLeft}>
          {pictured === null ? (
            <Raster key={CAT_KEY} columns={CAT_COLUMNS} rows={CAT_ROWS} cells={frameFor(mood, frame)} />
          ) : (
            <Image key={CAT_KEY} columns={PICTURE_COLUMNS} rows={PICTURE_ROWS} source={pictureFor(pictured, mood, frame)} alt={CAT_ALT} />
          )}
        </Box>
      )
    }

    const heading = [b.progress.title || b.id, b.progress.playbook].filter(Boolean).join(' · ')

    return (
      <Box flexDirection="column" width={columns}>
        <Text dimColor wrap="truncate-end">
          {truncate(heading, columns)}
        </Text>
        {cat}
        <Text wrap="truncate-end">
          {grid.mode === 'window' && grid.cutLeft ? <Text dimColor>… </Text> : null}
          {shown.map((task, i) => {
            const node = nodeOf(grid.from + i)
            const isDone = isShownFinished(task)

            return (
              <Text>
                <Text color={node.color} dimColor={node.dim}>
                  {node.glyph}
                </Text>
                <Text color={isDone ? 'success' : undefined} dimColor={!isDone}>
                  {(isDone ? '━' : '─').repeat(Math.max(0, grid.widths[i]! - displayWidth(node.glyph)))}
                </Text>
              </Text>
            )
          })}
          <Text color={nodeOf(grid.to).color} dimColor={nodeOf(grid.to).dim}>
            {nodeOf(grid.to).glyph}
          </Text>
          {grid.mode === 'window' && grid.cutRight ? <Text dimColor> …</Text> : null}
        </Text>
        <Box>
          {grid.mode === 'window' && grid.cutLeft ? <Box width={2} /> : null}
          {shown.map((task, i) => {
            const index = grid.from + i
            const folded = foldedAt(grid, index, finished)
            if (folded !== null) {
              if (index !== folded.from) return null
              const inFold = tasks.slice(folded.from, folded.from + folded.count)
              const color = inFold.some(isBlocked)
                ? 'error'
                : folded.side === 'right'
                  ? undefined
                  : inFold.every(isShownFinished)
                    ? 'success'
                    : 'warning'

              return (
                <Box width={folded.width}>
                  <Text color={color} dimColor={color === undefined}>
                    {folded.label}
                  </Text>
                </Box>
              )
            }
            const label = labelOf(task, index)
            const seconds = b.durations[index]
            const elapsed = index === current ? `${brief(Math.floor((now - b.taskStartedAt) / 1000))} ` : ''
            const lead =
              task.status === 'n/a'
                ? '– '
                : isBlocked(task)
                  ? `⛔ ${elapsed}`
                  : isShownFinished(task)
                    ? `✓ ${seconds === undefined ? '' : `${brief(seconds)} `}`
                    : index === current
                      ? `▶ ${elapsed}`
                      : ''

            return (
              <Box width={grid.widths[i]}>
                <Text color={label.color} dimColor={label.dim} wrap="truncate-end">
                  {truncate(`${lead}${task.title}`, grid.widths[i]! - 1)}
                </Text>
              </Box>
            )
          })}
        </Box>
      </Box>
    )
  })
}
