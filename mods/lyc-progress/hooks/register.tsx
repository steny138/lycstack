import { atom, read, update } from 'claude-code'
import type { EngineInterface, Register } from 'claude-code'

import type { Bound, Progress, Task } from '../types'
import { displayWidth, foldedAt, layout, offsetBefore, truncate } from './layout'
import { advance, brief, currentIndex, matches, parseProgress, progressId, progressPathIn } from './progress'
import { FRAME_COUNT, COLUMNS as PICTURE_COLUMNS, ROWS as PICTURE_ROWS, frameFile, pictureFor } from './picture'
import { COLUMNS as CAT_COLUMNS, ROWS as CAT_ROWS, frameFor, type Mood } from './sprite'

const FRAME_MS = 175
const POLL_MS = 3000
const CAT_KEY = 'cat'
// Drawn dim where the picture cannot be, so a refused picture still shows a cat.
const CAT_ALT = '=^.^='
// Denials in a row, about a second of frames, before the cat gives up the picture. A lone denial is a race the
// engine loses while the Image is still mounting (no image id yet) or its sink is busy, not a terminal without pictures.
// Once a blit has drawn, no run of denials counts: the terminal draws pictures, and a dialog that takes the band (an
// AskUserQuestion) leaves the clock blitting an Image that is not mounted for as long as it is open.
const DENIALS_TO_FALL_BACK = 6

const bound = atom({ plugin: 'lyc-progress', key: 'bound' } as const, null)
const tick = atom({ plugin: 'lyc-progress', key: 'tick' } as const, 0)

const moodOf = (b: Bound): Mood =>
  b.progress.status === 'blocked' ? 'blocked' : b.progress.status === 'completed' ? 'done' : 'running'

/** The session's checkout: its repo root and current branch (`''` when detached), or null outside a git repo. */
const checkout = async ($: EngineInterface): Promise<{ root: string; branch: string } | null> => {
  const run = await $.process
    .run(['git', 'rev-parse', '--show-toplevel', '--abbrev-ref', 'HEAD'], { cwd: await $.session.cwd(), timeoutMs: 5000 })
    .catch(() => null)
  if (run === null || run.exitCode !== 0) return null
  const [root, branch] = run.stdout.trim().split('\n')
  if (!root) return null

  return { root, branch: branch === undefined || branch === 'HEAD' ? '' : branch }
}

/** The progress file at `path`, when it belongs to this checkout and is not finished. */
const candidate = async ($: EngineInterface, path: string, at: { root: string; branch: string }): Promise<Progress | null> => {
  const text = await $.fs.read(path).catch(() => null)
  if (text === null) return null
  const progress = parseProgress(text)

  return matches(progress, at.root, at.branch) && progress.status !== 'completed' ? progress : null
}

const bind = async ($: EngineInterface, path: string, progress: Progress): Promise<void> => {
  const id = progressId(path)
  if (id === null) return
  const now = await $.clock.now()
  await update($, bound, () => ({ path, id, taskStartedAt: now, durations: {}, progress }))
}

/** Binds the newest unfinished progress file under `<root>/.scratch/` that names this checkout. */
const scan = async ($: EngineInterface): Promise<void> => {
  const at = await checkout($)
  if (at === null) return
  const dirs = await $.fs.list(`${at.root}/.scratch`).catch(() => [])
  let best: { path: string; progress: Progress; mtimeMs: number } | null = null
  for (const dir of dirs) {
    if (dir.kind !== 'dir') continue
    const path = `${at.root}/.scratch/${dir.name}/progress.md`
    const stat = await $.fs.stat(path).catch(() => null)
    if (stat === null || (best !== null && stat.mtimeMs <= best.mtimeMs)) continue
    const progress = await candidate($, path, at)
    if (progress !== null) best = { path, progress, mtimeMs: stat.mtimeMs }
  }
  if (best !== null) await bind($, best.path, best.progress)
}

const absolute = async ($: EngineInterface, path: string): Promise<string> =>
  path.startsWith('/') ? path : `${await $.session.cwd()}/${path}`

/** The shipped frames as base64 PNGs in frame order, or null when any cannot be read. */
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
  const now = await $.clock.now()
  await update($, bound, b => (b === null ? null : advance(b, parseProgress(text), now)))
}

export const register: Register = on => {
  let bandId: string | null = null
  let frame = 0
  let lastMtime = 0
  // The cat is an Image once its frames are read, until DENIALS_TO_FALL_BACK blits in a row are denied before any has
  // drawn (the terminal draws its alt instead), then a Raster for the session. Frames that cannot be read leave it a Raster.
  let frames: string[] | null = null
  let deniedInARow = 0
  let isImageDenied = false
  let isImageChecked = false
  const isPictured = () => frames !== null && !isImageDenied
  // Blits only reach a cat the band last drew, so one it did not draw is never mistaken for a terminal without pictures.
  let hasCat = false

  on('session.start', async ($, e, next) => {
    // Animate the cat in place, and redraw the clocks once a second.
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
          // A still cat is blitted once too, so a terminal that cannot draw it still falls back.
          // A denial may resolve as { deny } or reject; either way the picture is not shown.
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

    // The band draws the Raster cat until the frames are read, then redraws as the Image.
    void loadFrames($).then(loaded => {
      frames = loaded
      if (loaded !== null) $.ui.invalidate('ui.render')
    })

    // Bound: catch edits no tool call announced (a subagent, a Bash heredoc). Unbound: find a file lyc-mode created since.
    $.clock.every(POLL_MS, () => {
      void (async () => {
        const b = await read($, bound)
        if (b === null) {
          await scan($)

          return
        }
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
    // A finished file stays on the band until the person's next message; the scan never binds it again.
    const b = await read($, bound)
    if (b?.progress.status === 'completed') await update($, bound, () => null)

    return next(e)
  })

  on('tool.call', async ($, e, next) => {
    const result = await next(e)
    const named = e.tool === 'Bash' ? progressPathIn(e.command) : 'file_path' in e && typeof e.file_path === 'string' ? e.file_path : null
    if (named === null || progressId(named) === null) return result
    const path = await absolute($, named)

    const b = await read($, bound)
    if (b?.path === path) {
      if (e.tool !== 'Read') await refresh($)

      return result
    }
    // Another task's file on this checkout takes the band; one naming another branch or workspace never does.
    const at = await checkout($)
    const progress = at === null ? null : await candidate($, path, at)
    if (progress !== null) await bind($, path, progress)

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
    // One column is kept for the finish node after the last segment.
    const grid = layout(tasks.map(task => task.title), current, columns - 1)
    const shown = tasks.slice(grid.from, grid.to)

    const accent = mood === 'blocked' ? 'error' : mood === 'done' ? 'success' : 'warning'
    const isFinished = (task: Task) => task.status === 'done' || task.status === 'n/a' || mood === 'done'

    // Node k is the boundary before task k (k = tasks.length is the finish line); segment k is task k.
    const nodeOf = (k: number): { glyph: string; color: string; dim: boolean } => {
      if (k < current || mood === 'done') return { glyph: '●', color: 'success', dim: false }
      if (k === current) return { glyph: mood === 'blocked' ? '⛔' : '●', color: accent, dim: false }

      return { glyph: '○', color: 'text', dim: true }
    }
    const labelOf = (task: Task, index: number) =>
      task.status === 'n/a'
        ? { color: 'text', dim: true }
        : isFinished(task)
          ? { color: 'success', dim: false }
          : index === current
            ? { color: accent, dim: false }
            : { color: 'text', dim: true }

    const currentOffset = offsetBefore(grid, Math.min(current, tasks.length - 1))
    const pictured = isPictured() ? frames : null
    const catLeft = Math.max(0, Math.min(columns - (pictured === null ? CAT_COLUMNS : PICTURE_COLUMNS), currentOffset))

    // The cat is an Image or a Raster, both terminal-only elements: elsewhere the band draws the stepper alone.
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
            const isDone = isFinished(task)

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
            const folded = foldedAt(grid, index)
            if (folded !== null) {
              if (index !== folded.from) return null

              return (
                <Box width={folded.width}>
                  <Text color={folded.side === 'left' ? 'success' : undefined} dimColor={folded.side === 'right'}>
                    {folded.label}
                  </Text>
                </Box>
              )
            }
            const label = labelOf(task, index)
            const seconds = b.durations[index]
            // The mark and time lead the title: "✓ 2m Consensus", "– Shape", "▶ 20m Build".
            const lead =
              task.status === 'n/a'
                ? '– '
                : isFinished(task)
                  ? `✓ ${seconds === undefined ? '' : `${brief(seconds)} `}`
                  : index === current
                    ? `${mood === 'blocked' ? '⛔' : '▶'} ${brief(Math.floor((now - b.taskStartedAt) / 1000))} `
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
