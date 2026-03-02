-- =====================================================
-- HDC아이파크몰 가이드 관리 시스템 초기 스키마
-- =====================================================

-- 관리자 계정
CREATE TABLE IF NOT EXISTS admins (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  username TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 입점 프로세스 단계
-- =====================================================
CREATE TABLE IF NOT EXISTS checkin_steps (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  step_order INTEGER NOT NULL,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  deadline_label TEXT NOT NULL,
  badge_type TEXT NOT NULL DEFAULT 'blue',
  is_active INTEGER NOT NULL DEFAULT 1,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 제출서류 목록
-- =====================================================
CREATE TABLE IF NOT EXISTS document_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  category TEXT NOT NULL,
  doc_name TEXT NOT NULL,
  doc_content TEXT NOT NULL,
  deadline_label TEXT NOT NULL,
  deadline_class TEXT NOT NULL DEFAULT 'd30',
  link_url TEXT,
  link_text TEXT,
  sort_order INTEGER NOT NULL DEFAULT 0,
  is_active INTEGER NOT NULL DEFAULT 1,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 광고·홍보물 규격 (채널별)
-- =====================================================
CREATE TABLE IF NOT EXISTS ad_specs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  channel TEXT NOT NULL,
  channel_label TEXT NOT NULL,
  item_name TEXT NOT NULL,
  item_sub TEXT,
  icon_text TEXT,
  sort_order INTEGER NOT NULL DEFAULT 0,
  is_active INTEGER NOT NULL DEFAULT 1,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 규격 세부 항목 (spec_rows)
CREATE TABLE IF NOT EXISTS ad_spec_rows (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  spec_id INTEGER NOT NULL REFERENCES ad_specs(id) ON DELETE CASCADE,
  label TEXT NOT NULL,
  value TEXT NOT NULL,
  is_accent INTEGER NOT NULL DEFAULT 0,
  sort_order INTEGER NOT NULL DEFAULT 0
);

-- =====================================================
-- 인덱스
-- =====================================================
CREATE INDEX IF NOT EXISTS idx_checkin_steps_order ON checkin_steps(step_order);
CREATE INDEX IF NOT EXISTS idx_document_items_category ON document_items(category);
CREATE INDEX IF NOT EXISTS idx_ad_specs_channel ON ad_specs(channel);
CREATE INDEX IF NOT EXISTS idx_ad_spec_rows_spec ON ad_spec_rows(spec_id);
