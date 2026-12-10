import { expect, test } from 'claude-code/testing'

import { displayWidth, foldedAt, layout, truncate } from './layout'

test('focus layout splits space equally and keeps folded nodes', async () => {
  expect(layout(['讀取全部設定檔案', 'b', 'c', 'd', 'e'], 1, 100)).toEqual({ widths: [3, 40, 40, 2, 2], from: 0, to: 5, leftFolded: 1, rightFolded: 2, mode: 'focus' })
  expect(layout(['讀取全部設定檔案與建立資料模型驗證', 'b', 'c'], 0, 100)).toEqual({ widths: [40, 40, 3], from: 0, to: 3, leftFolded: 0, rightFolded: 1, mode: 'focus' })
  expect(layout(['讀取全部設定檔案', 'b', 'c', 'd', 'e'], 1, 50)).toEqual({ widths: [3, 21, 21, 2, 2], from: 0, to: 5, leftFolded: 1, rightFolded: 2, mode: 'focus' })
})

test('fold labels count finished and open tasks on each side, with room for the whole label', async () => {
  const titles = ['讀取全部設定檔案', 'b', 'c', 'd', 'e', 'f']
  const states = ['done', 'open', 'open', 'open', 'done', 'open'] as const
  const grid = layout(titles, 2, 100, states)
  expect(foldedAt(grid, 0, states)).toMatchObject({ label: '✓1●1', width: 5 })
  expect(foldedAt(grid, 4, states)).toMatchObject({ label: '+1✓1', width: 5 })
  expect(foldedAt(layout(titles, 2, 100), 0)?.label).toBe('✓2')
  expect(foldedAt(layout(titles, 2, 100), 4)?.label).toBe('+2')
})

test('fold labels count n/a tasks apart from done ones', async () => {
  const titles = ['讀取全部設定檔案', 'b', 'c', 'd', 'e', 'f', 'g']
  const states = ['done', 'skipped', 'open', 'open', 'open', 'skipped', 'open'] as const
  const grid = layout(titles, 2, 100, states)
  expect(foldedAt(grid, 0, states)).toMatchObject({ label: '✓1⊘1', width: 5 })
  expect(foldedAt(grid, 5, states)).toMatchObject({ label: '+2⊘1', width: 6 })
})

test('Chinese labels truncate within terminal columns', async () => {
  expect(truncate('讀取全部設定檔案', 9)).toBe('讀取全部…')
  expect(truncate('移除 Config 驗證', 12)).toBe('移除 Config…')
  expect(truncate('移除 Config 驗證', 16)).toBe('移除 Config 驗證')
})

test('wide emoji and East Asian text occupy two columns', async () => {
  expect(displayWidth('ASCII')).toBe(5)
  expect(displayWidth('中文かな한글Ａ')).toBe(14)
  expect(displayWidth('⛔ blocked')).toBe(10)
  expect(truncate('⛔ 讀取全部', 8)).toBe('⛔ 讀取…')
})

test('labels fitting the exact prefix and spacing boundary keep equal cells', async () => {
  expect(layout(['中文a', 'b', 'c'], 1, 42).mode).toBe('equal')
  expect(layout(['中文ab', 'b', 'c'], 1, 42).mode).toBe('focus')
})

test('too little focus space falls back to a scrolling window', async () => {
  expect(layout(Array(12).fill('中文長標題'), 7, 34)).toEqual({ widths: [8, 8, 8, 8], from: 5, to: 9, cutLeft: true, cutRight: true, mode: 'window' })
  expect(layout(Array(12).fill('中文長標題'), 11, 34)).toEqual({ widths: [8, 8, 8, 8], from: 8, to: 12, cutLeft: true, cutRight: false, mode: 'window' })
})

test('a wide band draws equal cells at the available average width', async () => {
  expect(layout(['讀取全部設定檔案與建立資料模型驗證a', 'b', 'c'], 0, 200)).toEqual({ widths: [66, 66, 66], from: 0, to: 3, mode: 'equal' })
})
