import { Hono } from 'hono'
import { cors } from 'hono/cors'
import { checkinRoutes } from './routes/checkin'
import { adSpecRoutes } from './routes/adspec'
import { authRoutes } from './routes/auth'
import downloadsRoutes from './routes/downloads'

// 정적 HTML 파일을 직접 import (Cloudflare Workers 환경에서 fs 불가)
// @ts-ignore
import indexHtml from '../public/index.html?raw'
// @ts-ignore
import adminHtml from '../public/admin.html?raw'
// @ts-ignore
import downloadDeployHtml from '../public/download_deploy.html?raw'
// @ts-ignore
import setupGuideHtml from '../public/setup_guide.html?raw'

type Bindings = {
  DB: D1Database
}

const app = new Hono<{ Bindings: Bindings }>()

// CORS
app.use('/api/*', cors({
  origin: '*',
  allowMethods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowHeaders: ['Content-Type', 'Authorization'],
}))

// ── API Routes ──
app.route('/api/auth', authRoutes)
app.route('/api/checkin', checkinRoutes)
app.route('/api/adspec', adSpecRoutes)
app.route('/api/downloads', downloadsRoutes)

// ── Pages ──
app.get('/admin', (c) => {
  return c.html(adminHtml)
})

app.get('/download-deploy', (c) => {
  return c.html(downloadDeployHtml)
})

app.get('/setup-guide', (c) => {
  return c.html(setupGuideHtml)
})

app.get('/', (c) => {
  return c.html(indexHtml)
})

// 404 fallback
app.notFound((c) => {
  return c.html(indexHtml)
})

export default app
