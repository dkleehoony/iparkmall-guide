import { Hono } from 'hono'
import { verifyToken } from './auth'

type Bindings = { DB: D1Database }
const app = new Hono<{ Bindings: Bindings }>()

// ── GET /api/downloads  (공개: 사용자 페이지용) ──────────────────────
app.get('/', async (c) => {
  const { results } = await c.env.DB.prepare(
    `SELECT * FROM download_files WHERE is_active = 1 ORDER BY sort_order ASC`
  ).all()
  return c.json(results)
})

// ── GET /api/downloads/all  (관리자용: 비활성 포함) ──────────────────
app.get('/all', verifyToken, async (c) => {
  const { results } = await c.env.DB.prepare(
    `SELECT * FROM download_files ORDER BY sort_order ASC`
  ).all()
  return c.json(results)
})

// ── POST /api/downloads  (관리자: 새 항목 추가) ──────────────────────
app.post('/', verifyToken, async (c) => {
  const body = await c.req.json()
  const { icon, title, description, file_url, file_label, extra_url, extra_label, sort_order, is_active } = body

  if (!title) return c.json({ error: '제목을 입력해주세요.' }, 400)

  const result = await c.env.DB.prepare(`
    INSERT INTO download_files (sort_order, icon, title, description, file_url, file_label, extra_url, extra_label, is_active)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
  `).bind(
    sort_order ?? 99,
    icon ?? '📋',
    title,
    description ?? '',
    file_url ?? '',
    file_label ?? '📥 다운로드',
    extra_url ?? '',
    extra_label ?? '',
    is_active ?? 1
  ).run()

  return c.json({ id: result.meta.last_row_id, message: '등록되었습니다.' })
})

// ── PUT /api/downloads/:id  (관리자: 수정) ───────────────────────────
app.put('/:id', verifyToken, async (c) => {
  const id = Number(c.req.param('id'))
  const body = await c.req.json()
  const { icon, title, description, file_url, file_label, extra_url, extra_label, sort_order, is_active } = body

  if (!title) return c.json({ error: '제목을 입력해주세요.' }, 400)

  await c.env.DB.prepare(`
    UPDATE download_files
    SET sort_order=?, icon=?, title=?, description=?, file_url=?, file_label=?, extra_url=?, extra_label=?, is_active=?, updated_at=CURRENT_TIMESTAMP
    WHERE id=?
  `).bind(
    sort_order ?? 99,
    icon ?? '📋',
    title,
    description ?? '',
    file_url ?? '',
    file_label ?? '📥 다운로드',
    extra_url ?? '',
    extra_label ?? '',
    is_active ?? 1,
    id
  ).run()

  return c.json({ message: '수정되었습니다.' })
})

// ── DELETE /api/downloads/:id  (관리자: 삭제) ────────────────────────
app.delete('/:id', verifyToken, async (c) => {
  const id = Number(c.req.param('id'))
  await c.env.DB.prepare(`DELETE FROM download_files WHERE id=?`).bind(id).run()
  return c.json({ message: '삭제되었습니다.' })
})

export default app
