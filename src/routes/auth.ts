import { Hono } from 'hono'
import { jwt } from 'hono/jwt'

type Bindings = { DB: D1Database }

export const authRoutes = new Hono<{ Bindings: Bindings }>()

const JWT_SECRET = 'iparkmall-admin-secret-2025'

// 로그인
authRoutes.post('/login', async (c) => {
  const { username, password } = await c.req.json<{ username: string; password: string }>()

  if (!username || !password) {
    return c.json({ error: '아이디와 비밀번호를 입력하세요.' }, 400)
  }

  const admin = await c.env.DB.prepare(
    'SELECT * FROM admins WHERE username = ? AND password_hash = ?'
  ).bind(username, password).first<{ id: number; username: string }>()

  if (!admin) {
    return c.json({ error: '아이디 또는 비밀번호가 올바르지 않습니다.' }, 401)
  }

  // 간단한 토큰 생성 (실제 운영 시 hono/jwt 사용)
  const token = btoa(JSON.stringify({
    id: admin.id,
    username: admin.username,
    exp: Date.now() + 24 * 60 * 60 * 1000 // 24시간
  }))

  return c.json({ token, username: admin.username })
})

// 토큰 검증 미들웨어 (다른 라우트에서 import해서 사용)
export const verifyToken = async (c: any, next: any) => {
  const auth = c.req.header('Authorization')
  if (!auth || !auth.startsWith('Bearer ')) {
    return c.json({ error: '인증이 필요합니다.' }, 401)
  }
  try {
    const token = auth.slice(7)
    const payload = JSON.parse(atob(token))
    if (payload.exp < Date.now()) {
      return c.json({ error: '세션이 만료되었습니다.' }, 401)
    }
    c.set('adminUser', payload)
    await next()
  } catch {
    return c.json({ error: '유효하지 않은 토큰입니다.' }, 401)
  }
}

// 토큰 유효성 확인
authRoutes.get('/verify', verifyToken, (c) => {
  return c.json({ valid: true, user: c.get('adminUser') })
})
