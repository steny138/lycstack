import { expect, mock, test } from 'claude-code/testing'

import { displayWidth } from './layout'

const ROOT = '/repo'
const PATH = `${ROOT}/.scratch/demo/progress.md`
const OTHER = `${ROOT}/.scratch/other/progress.md`
const BRANCH = 'feat/progress'
const TITLES = ['Consensus', 'Shape', 'Build']

type Options = { branch?: string; workspace?: string; titles?: readonly string[] }

const progress = (statuses: readonly string[], { branch = BRANCH, workspace = ROOT, titles = TITLES }: Options = {}) => `# Demo task

**Goal:** Ship it.
**Workspace:** \`${workspace}\`
**Branch:** ${branch}

## Playbooks

- 2026-12-01 investigation — why
- 2026-12-04 feature — user said "build it"

## Tasks

${titles.map((title, i) => `### ${i + 1}. ${title} (${statuses[i] ?? 'pending'})`).join('\n\n')}

## Resume Here

Next.
`

const PROPS = { hasSurvey: false, isWorking: true, maxRows: 20, bodyColumns: 100 }

/** A whole 1x1 PNG, as bytes: the engine refuses a `png` source that does not parse as one. */
const PNG = atob('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAAC0lEQVR4nGNgAAIAAAUAAXpeqz8AAAAASUVORK5CYII=')

type Disk = Map<string, { text: string; mtimeMs: number }>

const start = async (
  $: any,
  on: any,
  files: Record<string, string>,
  { branch = BRANCH, surface = 'desktop', framesReadable = true, blit = () => ({ value: {} }) }: {
    branch?: string
    surface?: 'terminal' | 'desktop'
    framesReadable?: boolean
    blit?: (args: any) => { value: {} } | { deny: string }
  } = {},
) => {
  const disk: Disk = new Map(Object.entries(files).map(([path, text]) => [path, { text, mtimeMs: 1 }]))
  const clock = mock.clock(on, { now: 1_000 })
  const blits: any[] = []
  const missing = () => {
    throw new Error('ENOENT')
  }
  on('session.start', async (_$: unknown, e: any) => ({ cwd: e.cwd }))
  on('ui.render', async () => ({ type: 'Box', props: {}, children: [] }))
  on('ui.blit', async (_$: unknown, e: any) => {
    blits.push(e)

    return blit(e)
  })
  on('session.cwd', async () => ({ value: ROOT }))
  let head = branch
  on('process.run', async () => ({ value: { exitCode: 0, stdout: `${ROOT}\n${head}\n`, stderr: '' } }))
  on('fs.list', async (_$: unknown, e: { path: string }) => {
    if (e.path !== `${ROOT}/.scratch`) missing()
    const names = [...new Set([...disk.keys()].map(path => /\.scratch\/([^/]+)\//.exec(path)?.[1]).filter(Boolean))]

    return { value: names.map(name => ({ name, kind: 'dir', size: 0, mtimeMs: 0, isLink: false })) }
  })
  on('fs.stat', async (_$: unknown, e: { path: string }) => {
    const file = disk.get(e.path) ?? missing()

    return { value: { kind: 'file', size: file.text.length, mtimeMs: file.mtimeMs, isLink: false } }
  })
  on('fs.read', async (_$: unknown, e: { path: string; as?: string }) => {
    if (e.as === 'bytes') return framesReadable ? { value: { base64: btoa(`${PNG}${e.path}`) } } : { deny: 'ENOENT' }

    return { value: (disk.get(e.path) ?? missing()).text }
  })
  on('prompt.submit', async (_$: unknown, e: { text: string }) => ({ text: e.text }))
  on('tool.call', async () => ({ result: { success: true } }))
  await $.session.start({ cwd: ROOT, surface, isInteractive: true })

  const write = (path: string, text: string) => {
    disk.set(path, { text, mtimeMs: (disk.get(path)?.mtimeMs ?? 0) + 1 })
  }
  const band = (columns = 100) =>
    $.ui.mount({ plugin: 'lyc-progress', surface, component: 'AbovePrompt', props: { ...PROPS, bodyColumns: columns } })

  const checkout = (to: string) => {
    head = to
  }

  return { clock, blits, write, band, checkout }
}

test('a progress file for this branch shows at session start, with no command run', async ($, on) => {
  const { band } = await start($, on, { [PATH]: progress(['done', 'in-progress']) })
  const drawn = await band()
  expect(await drawn.find({ text: /✓.*Consensus/ })).toBeDefined()
  expect(await drawn.find({ text: /▶.*Shape/ })).toBeDefined()
  expect(await drawn.find({ text: 'Build' })).toBeDefined()
})

test('the band names the task and its latest playbook', async ($, on) => {
  const { band } = await start($, on, { [PATH]: progress(['in-progress']) })
  expect(await (await band()).find({ text: /Demo task · feature/ })).toBeDefined()
})

test('a progress file naming another branch or workspace is never shown', async ($, on) => {
  const { band, clock } = await start($, on, {
    [PATH]: progress(['in-progress'], { branch: 'main' }),
    [OTHER]: progress(['in-progress'], { workspace: '/elsewhere' }),
  })
  await clock.advance(3_000)
  await $.tool.call({ tool: 'Read', file_path: PATH })
  expect(await (await band()).find({ text: /Consensus/ })).toBeUndefined()
})

test('touching another matching file moves the band to it', async ($, on) => {
  const { band, write } = await start($, on, {
    [PATH]: progress(['in-progress']),
    [OTHER]: progress(['in-progress'], { titles: ['Other first', 'Other second'] }),
  })
  write(OTHER, progress(['done', 'in-progress'], { titles: ['Other first', 'Other second'] }))
  await $.tool.call({ tool: 'Edit', file_path: '.scratch/other/progress.md', old_string: 'a', new_string: 'b' })
  const drawn = await band()
  expect(await drawn.find({ text: /▶.*Other second/ })).toBeDefined()
  expect(await drawn.find({ text: /Consensus/ })).toBeUndefined()
})

test('a file lyc-mode writes after the session started binds on the Write', async ($, on) => {
  const { band, write } = await start($, on, {})
  expect(await (await band()).find({ text: /Consensus/ })).toBeUndefined()
  write(PATH, progress(['in-progress']))
  await $.tool.call({ tool: 'Write', file_path: PATH, content: progress(['in-progress']) })
  expect(await (await band()).find({ text: /▶.*Consensus/ })).toBeDefined()
})

test('switching branches moves the band to the new branch file, or clears it', async ($, on) => {
  const { band, checkout } = await start($, on, {
    [PATH]: progress(['in-progress']),
    [OTHER]: progress(['in-progress'], { branch: 'feat/other', titles: ['Other first'] }),
  })
  checkout('feat/other')
  await $.tool.call({ tool: 'Bash', command: 'git switch feat/other' })
  expect(await (await band()).find({ text: /▶.*Other first/ })).toBeDefined()

  checkout('main')
  await $.tool.call({ tool: 'Bash', command: 'git checkout main' })
  expect(await (await band()).find({ text: /Other first|Consensus/ })).toBeUndefined()
})

test('a bound file whose Branch is edited away clears the band', async ($, on) => {
  const { band, write } = await start($, on, { [PATH]: progress(['in-progress']) })
  write(PATH, progress(['in-progress'], { branch: 'main' }))
  await $.tool.call({ tool: 'Edit', file_path: PATH, old_string: 'a', new_string: 'b' })
  expect(await (await band()).find({ text: /Consensus/ })).toBeUndefined()
})

test('an edit no tool call announced (a subagent) shows through the poll, timing the finished task', async ($, on) => {
  const { band, clock, write } = await start($, on, { [PATH]: progress(['in-progress']) })
  await clock.advance(120_000)
  write(PATH, progress(['done', 'in-progress']))
  await clock.advance(3_000)
  expect(await (await band()).find({ text: /✓ 2m Consensus/ })).toBeDefined()
})

test('a Bash edit naming the progress file refreshes the band', async ($, on) => {
  const { band, write } = await start($, on, { [PATH]: progress(['in-progress']) })
  write(PATH, progress(['done', 'in-progress']))
  await $.tool.call({ tool: 'Bash', command: "python3 - <<'EOF'\np='.scratch/demo/progress.md'\nEOF" })
  expect(await (await band()).find({ text: /✓.*Consensus/ })).toBeDefined()
})

test('an n/a task counts as finished and reads with a dash', async ($, on) => {
  const { band } = await start($, on, { [PATH]: progress(['done', 'n/a: no design needed', 'in-progress']) })
  const drawn = await band()
  expect(await drawn.find({ text: /– Shape/ })).toBeDefined()
  expect(await drawn.find({ text: /▶.*Build/ })).toBeDefined()
})

test('a blocked task marks the band blocked', async ($, on) => {
  const { band } = await start($, on, { [PATH]: progress(['done', 'blocked']) })
  expect(await (await band()).find({ text: /⛔.*Shape/ })).toBeDefined()
})

test('a task reopened after later ones finished leaves those drawn as finished', async ($, on) => {
  const { band } = await start($, on, { [PATH]: progress(['done', 'in-progress', 'done']) })
  const drawn = await band()
  expect(await drawn.find({ text: /▶.*Shape/ })).toBeDefined()
  expect(await drawn.find({ text: /✓.*Build/ })).toBeDefined()
  // Only the end of the track stays hollow: Build's node is filled.
  expect(JSON.stringify(await drawn.drawn()).match(/○/g)?.length).toBe(1)
})

test('the stop sign marks the blocked task, while the current one keeps its arrow', async ($, on) => {
  const { band } = await start($, on, { [PATH]: progress(['done', 'blocked', 'in-progress']) })
  const drawn = await band()
  expect(await drawn.find({ text: /⛔ Shape/ })).toBeDefined()
  expect(await drawn.find({ text: /▶.*Build/ })).toBeDefined()
})

test('a completed file stays until the next prompt, then clears and is not bound again', async ($, on) => {
  const { band, clock, write } = await start($, on, { [PATH]: progress(['done', 'in-progress', 'pending']) })
  write(PATH, progress(['done', 'done', 'done']))
  await $.tool.call({ tool: 'Edit', file_path: PATH, old_string: 'a', new_string: 'b' })
  expect(await (await band()).find({ text: /✓.*Build/ })).toBeDefined()

  await $.prompt.submit({ text: 'thanks', wait: false, origin: { kind: 'composer' } })
  await clock.advance(3_000)
  await $.tool.call({ tool: 'Read', file_path: PATH })
  expect(await (await band()).find({ text: /Build/ })).toBeUndefined()
})

const typesIn = (node: any): string[] =>
  node === null || typeof node !== 'object' ? [] : [node.type, ...(node.children ?? []).flatMap(typesIn)]

const terminalBand = async ($: any, on: any, blit?: (args: any) => { value: {} } | { deny: string }, framesReadable = true) => {
  const session = await start($, on, { [PATH]: progress(['in-progress']) }, { surface: 'terminal', framesReadable, ...(blit ? { blit } : {}) })

  return { ...session, band: await session.band() }
}

test('a terminal that draws pictures animates the cat as an Image of PNG bytes', async ($, on) => {
  const { band, blits, clock } = await terminalBand($, on)
  expect(typesIn(await band.drawn())).toContain('Image')
  await clock.advance(400)
  expect(blits.length).toBe(2)
  expect(blits.every(b => b.source?.file === undefined && /\/assets\/cat-\d\.png$/.test(atob(b.source?.png ?? '')))).toBe(true)
  expect(blits[0].source.png).not.toBe(blits[1].source.png)
})

test('frames that cannot be read leave the cat a Raster', async ($, on) => {
  const { band, blits, clock } = await terminalBand($, on, undefined, false)
  await clock.advance(400)
  const types = typesIn(await band.drawn())
  expect(types).toContain('Raster')
  expect(types).not.toContain('Image')
  expect(blits.every(b => b.cells !== undefined)).toBe(true)
})

test('a terminal that draws the alt instead falls back to the Raster cat', async ($, on) => {
  const { band, blits, clock } = await terminalBand($, on, b => (b.source ? { deny: 'no placeholder images' } : { value: {} }))
  await clock.advance(1100)
  const types = typesIn(await band.drawn())
  expect(types).toContain('Raster')
  expect(types).not.toContain('Image')
  await clock.advance(200)
  expect(blits.at(-1).cells).toBeDefined()
})

test('a cat that has drawn stays an Image through a dialog that takes the band', async ($, on) => {
  let blitCount = 0
  const { band, clock } = await terminalBand($, on, () => (++blitCount === 1 ? { value: {} } : { deny: 'not mounted' }))
  await clock.advance(2000)
  const types = typesIn(await band.drawn())
  expect(types).toContain('Image')
  expect(types).not.toContain('Raster')
})

test('the cat keeps running on the current task while another task is blocked', async ($, on) => {
  const { band, blits, clock } = await start($, on, { [PATH]: progress(['done', 'blocked', 'in-progress']) }, { surface: 'terminal' })
  await band()
  await clock.advance(400)
  expect(blits.length).toBe(2)
})

test('a band drawn without a cat sends no blit', async ($, on) => {
  const { band, blits, clock } = await start($, on, { [PATH]: progress(['in-progress']) })
  await band()
  await clock.advance(400)
  expect(blits).toEqual([])
})

const FOCUS_TITLES = [
  '讀取全部設定檔案', '建立資料模型欄位', '加入進度檔解析器', '補上解析單元測試',
  '移除 Config 驗證', '補預設 CONTEXT.md 說明', '整理錯誤訊息格式', '更新使用說明文件', '完成整合驗證流程',
]

const focusText = (current: number, status = 'in-progress') =>
  progress(FOCUS_TITLES.map((_, i) => (i < current ? 'done' : i === current ? status : 'pending')), { titles: FOCUS_TITLES })

const focusBand = async ($: any, on: any, current = 4, status = 'in-progress', columns = 200) => {
  const { band, write } = await start($, on, { [PATH]: focusText(Math.min(current, FOCUS_TITLES.length - 1)) })
  write(PATH, focusText(current, status))
  await $.tool.call({ tool: 'Edit', file_path: PATH, old_string: 'a', new_string: 'b' })

  return band(columns)
}

test('a crowded Chinese file shows folded counts and both full focus titles', async ($, on) => {
  const band = await focusBand($, on)
  expect(await band.find({ text: '✓4' })).toBeDefined()
  expect(await band.find({ text: '+3' })).toBeDefined()
  expect(await band.find({ text: /▶ 0s 移除 Config 驗證$/ })).toBeDefined()
  expect(await band.find({ text: '補預設 CONTEXT.md 說明' })).toBeDefined()
})

test('an unticked task folded before the current one is counted apart', async ($, on) => {
  const statuses = FOCUS_TITLES.map((_, i) => (i === 1 ? 'in-progress' : i < 6 ? 'done' : i === 6 ? 'in-progress' : 'pending'))
  const { band } = await start($, on, { [PATH]: progress(statuses, { titles: FOCUS_TITLES }) })
  const drawn = await band(200)
  expect(await drawn.find({ text: '✓5●1' })).toBeDefined()
  expect(await drawn.find({ text: /▶.*整理錯誤訊息格式$/ })).toBeDefined()
})

test('a finished file retains the last two titles with no remaining marker', async ($, on) => {
  const band = await focusBand($, on, 9)
  expect(await band.find({ text: '✓7' })).toBeDefined()
  expect(await band.find({ text: /✓ 0s 完成整合驗證流程$/ })).toBeDefined()
  expect(await band.find({ text: /^\+\d+$/ })).toBeUndefined()
})

test('labels keep a gap beside each other within the band width', async ($, on) => {
  const band = await focusBand($, on)
  const tree = await band.drawn()
  const row = tree.children[tree.children.length - 1]
  let total = 0
  for (const cell of row.children) {
    const text = cell.children[0].children.join('')
    expect(cell.props.width - displayWidth(text)).toBeGreaterThanOrEqual(1)
    total += cell.props.width
  }
  expect(total).toBeLessThanOrEqual(200)
})
