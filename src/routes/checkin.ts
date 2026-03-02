import { Hono } from 'hono'
import { verifyToken } from './auth'

type Bindings = { DB: D1Database }

export const checkinRoutes = new Hono<{ Bindings: Bindings }>()

// ── 입점 프로세스 ──────────────────────────────────

// 전체 조회 (공개)
checkinRoutes.get('/steps', async (c) => {
  const rows = await c.env.DB.prepare(
    'SELECT * FROM checkin_steps WHERE is_active=1 ORDER BY step_order ASC'
  ).all()
  return c.json(rows.results)
})

// 단일 조회 (공개)
checkinRoutes.get('/steps/:id', async (c) => {
  const id = c.req.param('id')
  const row = await c.env.DB.prepare(
    'SELECT * FROM checkin_steps WHERE id=?'
  ).bind(id).first()
  if (!row) return c.json({ error: 'Not found' }, 404)
  return c.json(row)
})

// 수정 (관리자 전용)
checkinRoutes.put('/steps/:id', verifyToken, async (c) => {
  const id = c.req.param('id')
  const body = await c.req.json<{
    title?: string
    description?: string
    deadline_label?: string
    badge_type?: string
    is_active?: number
  }>()

  const fields: string[] = []
  const values: any[] = []

  if (body.title !== undefined)          { fields.push('title=?');          values.push(body.title) }
  if (body.description !== undefined)    { fields.push('description=?');    values.push(body.description) }
  if (body.deadline_label !== undefined) { fields.push('deadline_label=?'); values.push(body.deadline_label) }
  if (body.badge_type !== undefined)     { fields.push('badge_type=?');     values.push(body.badge_type) }
  if (body.is_active !== undefined)      { fields.push('is_active=?');      values.push(body.is_active) }

  if (fields.length === 0) return c.json({ error: '수정할 항목이 없습니다.' }, 400)

  fields.push('updated_at=CURRENT_TIMESTAMP')
  values.push(id)

  await c.env.DB.prepare(
    `UPDATE checkin_steps SET ${fields.join(',')} WHERE id=?`
  ).bind(...values).run()

  return c.json({ success: true })
})

// ── 제출서류 ──────────────────────────────────────

// 전체 조회 (공개)
checkinRoutes.get('/documents', async (c) => {
  const rows = await c.env.DB.prepare(
    'SELECT * FROM document_items WHERE is_active=1 ORDER BY sort_order ASC'
  ).all()
  return c.json(rows.results)
})

// 단일 조회
checkinRoutes.get('/documents/:id', async (c) => {
  const id = c.req.param('id')
  const row = await c.env.DB.prepare(
    'SELECT * FROM document_items WHERE id=?'
  ).bind(id).first()
  if (!row) return c.json({ error: 'Not found' }, 404)
  return c.json(row)
})

// 수정 (관리자 전용)
checkinRoutes.put('/documents/:id', verifyToken, async (c) => {
  const id = c.req.param('id')
  const body = await c.req.json<{
    category?: string
    doc_name?: string
    doc_content?: string
    deadline_label?: string
    deadline_class?: string
    link_url?: string
    link_text?: string
    is_active?: number
  }>()

  const fields: string[] = []
  const values: any[] = []

  if (body.category !== undefined)       { fields.push('category=?');       values.push(body.category) }
  if (body.doc_name !== undefined)       { fields.push('doc_name=?');       values.push(body.doc_name) }
  if (body.doc_content !== undefined)    { fields.push('doc_content=?');    values.push(body.doc_content) }
  if (body.deadline_label !== undefined) { fields.push('deadline_label=?'); values.push(body.deadline_label) }
  if (body.deadline_class !== undefined) { fields.push('deadline_class=?'); values.push(body.deadline_class) }
  if (body.link_url !== undefined)       { fields.push('link_url=?');       values.push(body.link_url || null) }
  if (body.link_text !== undefined)      { fields.push('link_text=?');      values.push(body.link_text || null) }
  if (body.is_active !== undefined)      { fields.push('is_active=?');      values.push(body.is_active) }

  if (fields.length === 0) return c.json({ error: '수정할 항목이 없습니다.' }, 400)

  fields.push('updated_at=CURRENT_TIMESTAMP')
  values.push(id)

  await c.env.DB.prepare(
    `UPDATE document_items SET ${fields.join(',')} WHERE id=?`
  ).bind(...values).run()

  return c.json({ success: true })
})

// 일괄 기한 변경 (관리자 전용) — 카테고리별
checkinRoutes.put('/documents/batch/deadline', verifyToken, async (c) => {
  const body = await c.req.json<{
    ids: number[]
    deadline_label: string
    deadline_class: string
  }>()

  if (!body.ids || body.ids.length === 0) return c.json({ error: 'id 목록이 없습니다.' }, 400)

  const placeholders = body.ids.map(() => '?').join(',')
  await c.env.DB.prepare(
    `UPDATE document_items SET deadline_label=?, deadline_class=?, updated_at=CURRENT_TIMESTAMP WHERE id IN (${placeholders})`
  ).bind(body.deadline_label, body.deadline_class, ...body.ids).run()

  return c.json({ success: true })
})
