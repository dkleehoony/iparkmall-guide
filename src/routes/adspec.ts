import { Hono } from 'hono'
import { verifyToken } from './auth'

type Bindings = { DB: D1Database }

export const adSpecRoutes = new Hono<{ Bindings: Bindings }>()

// ── 채널 목록 (공개) ──────────────────────────────

adSpecRoutes.get('/channels', async (c) => {
  const rows = await c.env.DB.prepare(
    `SELECT DISTINCT channel, channel_label FROM ad_specs WHERE is_active=1 ORDER BY MIN(sort_order) ASC`
  ).all()
  return c.json(rows.results)
})

// ── 채널별 전체 스펙 조회 (공개) ─────────────────

adSpecRoutes.get('/channel/:channel', async (c) => {
  const channel = c.req.param('channel')

  const specs = await c.env.DB.prepare(
    'SELECT * FROM ad_specs WHERE channel=? AND is_active=1 ORDER BY sort_order ASC'
  ).bind(channel).all()

  if (!specs.results.length) return c.json([])

  // 각 스펙의 rows 조회
  const result = await Promise.all(
    (specs.results as any[]).map(async (spec) => {
      const rows = await c.env.DB.prepare(
        'SELECT * FROM ad_spec_rows WHERE spec_id=? ORDER BY sort_order ASC'
      ).bind(spec.id).all()
      return { ...spec, rows: rows.results }
    })
  )

  return c.json(result)
})

// ── 전체 스펙 조회 (공개) ────────────────────────

adSpecRoutes.get('/', async (c) => {
  const specs = await c.env.DB.prepare(
    'SELECT * FROM ad_specs WHERE is_active=1 ORDER BY channel, sort_order ASC'
  ).all()

  const result = await Promise.all(
    (specs.results as any[]).map(async (spec) => {
      const rows = await c.env.DB.prepare(
        'SELECT * FROM ad_spec_rows WHERE spec_id=? ORDER BY sort_order ASC'
      ).bind(spec.id).all()
      return { ...spec, rows: rows.results }
    })
  )

  return c.json(result)
})

// ── 단일 스펙 조회 (공개) ────────────────────────

adSpecRoutes.get('/:id', async (c) => {
  const id = c.req.param('id')
  const spec = await c.env.DB.prepare(
    'SELECT * FROM ad_specs WHERE id=?'
  ).bind(id).first() as any

  if (!spec) return c.json({ error: 'Not found' }, 404)

  const rows = await c.env.DB.prepare(
    'SELECT * FROM ad_spec_rows WHERE spec_id=? ORDER BY sort_order ASC'
  ).bind(id).all()

  return c.json({ ...spec, rows: rows.results })
})

// ── 스펙 헤더 수정 (관리자) ──────────────────────

adSpecRoutes.put('/:id', verifyToken, async (c) => {
  const id = c.req.param('id')
  const body = await c.req.json<{
    item_name?: string
    item_sub?: string
    icon_text?: string
    is_active?: number
  }>()

  const fields: string[] = []
  const values: any[] = []

  if (body.item_name !== undefined)  { fields.push('item_name=?');  values.push(body.item_name) }
  if (body.item_sub !== undefined)   { fields.push('item_sub=?');   values.push(body.item_sub) }
  if (body.icon_text !== undefined)  { fields.push('icon_text=?');  values.push(body.icon_text) }
  if (body.is_active !== undefined)  { fields.push('is_active=?');  values.push(body.is_active) }

  if (fields.length === 0) return c.json({ error: '수정할 항목이 없습니다.' }, 400)

  fields.push('updated_at=CURRENT_TIMESTAMP')
  values.push(id)

  await c.env.DB.prepare(
    `UPDATE ad_specs SET ${fields.join(',')} WHERE id=?`
  ).bind(...values).run()

  return c.json({ success: true })
})

// ── 스펙 Row 수정 (관리자) ───────────────────────

adSpecRoutes.put('/row/:rowId', verifyToken, async (c) => {
  const rowId = c.req.param('rowId')
  const body = await c.req.json<{
    label?: string
    value?: string
    is_accent?: number
  }>()

  const fields: string[] = []
  const values: any[] = []

  if (body.label !== undefined)     { fields.push('label=?');     values.push(body.label) }
  if (body.value !== undefined)     { fields.push('value=?');     values.push(body.value) }
  if (body.is_accent !== undefined) { fields.push('is_accent=?'); values.push(body.is_accent) }

  if (fields.length === 0) return c.json({ error: '수정할 항목이 없습니다.' }, 400)

  values.push(rowId)

  await c.env.DB.prepare(
    `UPDATE ad_spec_rows SET ${fields.join(',')} WHERE id=?`
  ).bind(...values).run()

  return c.json({ success: true })
})

// ── 스펙 Row 추가 (관리자) ───────────────────────

adSpecRoutes.post('/:specId/rows', verifyToken, async (c) => {
  const specId = c.req.param('specId')
  const body = await c.req.json<{
    label: string
    value: string
    is_accent?: number
  }>()

  // 현재 최대 sort_order 조회
  const maxOrder = await c.env.DB.prepare(
    'SELECT MAX(sort_order) as maxOrd FROM ad_spec_rows WHERE spec_id=?'
  ).bind(specId).first<{ maxOrd: number }>()

  const nextOrder = (maxOrder?.maxOrd ?? 0) + 1

  await c.env.DB.prepare(
    'INSERT INTO ad_spec_rows (spec_id, label, value, is_accent, sort_order) VALUES (?,?,?,?,?)'
  ).bind(specId, body.label, body.value, body.is_accent ?? 0, nextOrder).run()

  return c.json({ success: true })
})

// ── 스펙 Row 삭제 (관리자) ───────────────────────

adSpecRoutes.delete('/row/:rowId', verifyToken, async (c) => {
  const rowId = c.req.param('rowId')
  await c.env.DB.prepare('DELETE FROM ad_spec_rows WHERE id=?').bind(rowId).run()
  return c.json({ success: true })
})
