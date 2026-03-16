-- =====================================================================
-- HDC아이파크몰 브랜드 파트너 가이드 — Cloudflare D1 통합 설정 SQL
-- 이 파일을 Cloudflare D1 콘솔에서 실행하세요.
-- =====================================================================

-- =====================================================================
-- 1. 테이블 생성
-- =====================================================================

CREATE TABLE IF NOT EXISTS admins (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  username TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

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

CREATE TABLE IF NOT EXISTS ad_spec_rows (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  spec_id INTEGER NOT NULL REFERENCES ad_specs(id) ON DELETE CASCADE,
  label TEXT NOT NULL,
  value TEXT NOT NULL,
  is_accent INTEGER NOT NULL DEFAULT 0,
  sort_order INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS download_files (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  sort_order INTEGER NOT NULL DEFAULT 99,
  icon TEXT NOT NULL DEFAULT '📋',
  title TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  file_url TEXT NOT NULL DEFAULT '',
  file_label TEXT NOT NULL DEFAULT '📥 다운로드',
  extra_url TEXT NOT NULL DEFAULT '',
  extra_label TEXT NOT NULL DEFAULT '',
  is_active INTEGER NOT NULL DEFAULT 1,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 인덱스
CREATE INDEX IF NOT EXISTS idx_checkin_steps_order ON checkin_steps(step_order);
CREATE INDEX IF NOT EXISTS idx_document_items_category ON document_items(category);
CREATE INDEX IF NOT EXISTS idx_ad_specs_channel ON ad_specs(channel);
CREATE INDEX IF NOT EXISTS idx_ad_spec_rows_spec ON ad_spec_rows(spec_id);

-- =====================================================================
-- 2. 관리자 계정
-- =====================================================================

INSERT OR IGNORE INTO admins (username, password_hash)
VALUES ('admin', 'admin1234');

-- =====================================================================
-- 3. 입점 프로세스 단계
-- =====================================================================

INSERT OR IGNORE INTO checkin_steps (step_order, title, description, deadline_label, badge_type) VALUES
(1, '입점 제안 및 MD 협의',
 '담당 MD와 입점 조건(기간, 위치, 수수료 등)을 사전 협의합니다. 브랜드 소개서 및 대표 상품 자료를 준비해 주세요.',
 'D-30 이전', 'blue'),
(2, '서류 제출 및 거래처 등록',
 '팝업(행사)계획서, 팝업(행사) 집기 시안, 사업자등록증, 계좌사본, 법인등기부등본(또는 주민등록등본)을 제출합니다. 전자계약을 위해 <strong>프리미엄 나이스다큐</strong> 가입 및 인증서 등록이 필요합니다.',
 'D-30 마감', 'red'),
(3, '광고·홍보물 소재 제출',
 'DID 소재(1920×1080 / 1080×1920 JPG), 대표 이미지 및 로고 파일(JPG/AI), 브랜드 설명(15~25자)을 제출합니다. 행사 타이틀 및 POP 소재도 이 시기에 함께 준비하세요.',
 'D-14 마감', 'red'),
(4, '파트너스 사이트 등록 및 POS 교육',
 '아이파크몰 파트너스 사이트(pms.iparkmall.co.kr)에서 매출 확인 ID 발급, 출입 신청(입/퇴점 2일 전)을 진행합니다. POS 교육은 행사 시작일 오전 10시 5F 상품권데스크에서 진행됩니다. 트러스빌(trusbill.or.kr) 가입도 완료해 주세요.',
 'D-7 마감', 'red'),
(5, '행사 시작 및 운영',
 '출입증 패용 필수(5F 상품권데스크 현금 3,000원 보증금 지참). 22시 이후 1층 전체 마감. 상품 입고는 별주차장 지하1F 하역장 → 45호기 화물 E/V 이용.',
 '행사 당일', 'green'),
(6, '세금계산서 발급 및 정산',
 '행사 종료 익월 3~4일 내 트러스빌에서 계산서 승인 요청. 담당자 성명·전화번호·이메일을 사전에 등록해 주세요.',
 '행사 종료 후', 'blue');

-- =====================================================================
-- 4. 제출서류 목록
-- =====================================================================

INSERT OR IGNORE INTO document_items (category, doc_name, doc_content, deadline_label, deadline_class, link_url, link_text, sort_order) VALUES
('계약 전', '팝업(행사)계획서', '상품(물량)계획서, 집기 시안, 프로모션, 인원계획 등', 'D-30', 'd30', NULL, NULL, 1),
('계약 전', '사업자등록증', '계약 시 거래처 등록에 필요한 사업자등록증 (세금계산서 담당자 정보 포함)', 'D-30', 'd30', NULL, NULL, 2),
('계약 전', '계좌 사본', '판매대금 입금 계좌', 'D-30', 'd30', NULL, NULL, 3),
('계약 전', '법인등기부등본 / 주민등록등본', '법인: 등기부등본 / 개인: 주민등록등본', 'D-30', 'd30', NULL, NULL, 4),
('계약서류', '입점 공문', '기간 / 수수료 작성', 'D-21', 'd21', NULL, NULL, 5),
('계약서류', '파견사원 공문', '기간 / 근무 인원 / 인건비 (협력업체 100% 부담)', 'D-21', 'd21', NULL, NULL, 6),
('광고 소재', '행사 타이틀', '브랜드 작성 내용 확인 후 수정 검토', 'D-21', 'd21', NULL, NULL, 10),
('광고 소재', 'POP / 앱 광고용 대표 품목', '대표 품목 2~3개 금액', 'D-21', 'd21', NULL, NULL, 11),
('광고 소재', 'DID 소재', '1920×1080 / 1080×1920 JPG', 'D-14', 'd14', NULL, NULL, 12),
('광고 소재', '대표 이미지 및 로고', 'JPG / AI 파일 (기획 광고 제작 시 첨부)', 'D-14', 'd14', NULL, NULL, 13),
('시스템 등록', '전자계약 — 프리미엄 나이스다큐', '가입 및 인증서 등록', 'D-21', 'd21', 'https://premium.nicedocu.com', '🔗 사이트', 14),
('시스템 등록', '세금계산서 — 트러스빌', '가입 및 인증서 등록 / 행사 종료 익월 3~4일 승인 요청', 'D-7', 'd7', 'https://www.trusbill.or.kr/MainForm.jsp', '🔗 사이트', 15),
('시스템 등록', '파트너스 사이트', '매출 확인 / 출입 신청 / 모바일 앱 가입', 'D-7', 'd7', 'https://pms.iparkmall.co.kr', '🔗 사이트', 16),
('시스템 등록', '세금계산서 담당자', '담당자 성명 / 전화번호 / 이메일 주소', 'D-21', 'd21', NULL, NULL, 17);

-- =====================================================================
-- 5. 광고·홍보물 규격 — 채널 헤더
-- =====================================================================

INSERT OR IGNORE INTO ad_specs (id, channel, channel_label, item_name, item_sub, icon_text, sort_order) VALUES
(1,  'app_web',        '앱 / 웹 광고 배너',                   '메인 배너',       '앱 메인 화면 최상단',                             'M',     1),
(2,  'app_web',        '앱 / 웹 광고 배너',                   '상세페이지',      '스크롤형 세로 배너',                               'D',     2),
(3,  'app_web',        '앱 / 웹 광고 배너',                   '섬네일',          '목록 및 검색 노출',                                'T',     3),
(7,  'did',            'DID (Digital Information Display)', 'DID 가로형',      '층간 이동 동선 안내판',                            '가',    1),
(8,  'did',            'DID (Digital Information Display)', 'DID 세로형',      '엘리베이터·매장 입구',                             '세',    2),
(11, 'hanging_banner', '행잉배너',                            '카페거리 행잉배너','상층 천장 행거 고정식 | 📍 카페거리 — 패션/리빙 방면','카페거리', 1),
(12, 'hanging_banner', '행잉배너',                            '아뜨리움 행잉배너','아트리움 중앙 공중 설치 | 📍 아뜨리움',            '아뜨리움', 2),
(14, 'stand_banner',   '스탠드배너',                          '스탠드배너',      '매장 입구 / 행사장 안내',                         '스탠드', 1);

-- =====================================================================
-- 6. 광고·홍보물 규격 — 세부 항목
-- =====================================================================

INSERT OR IGNORE INTO ad_spec_rows (id, spec_id, label, value, is_accent, sort_order) VALUES
-- 앱/웹 메인 배너
(1,  1, '규격',      '640 × 1,136 px',          1, 1),
(3,  1, '파일 형식', 'JPG / PNG',               0, 3),
(5,  1, '서체',      '나눔스퀘어네오 EXB',       0, 5),
-- 앱/웹 상세페이지
(6,  2, '규격',      '가로 720px × 세로 ~px',   1, 1),
(8,  2, '파일 형식', 'JPG / PNG',               0, 3),
(10, 2, '서체',      '나눔스퀘어네오 EXB',       0, 5),
-- 앱/웹 섬네일
(11, 3, '규격',      '576 × 288 px',            1, 1),
(13, 3, '파일 형식', 'JPG / PNG',               0, 3),
(15, 3, '서체',      'GOTHAM BOLD',             0, 5),
-- DID 가로형
(31, 7, '해상도',    '1,920 × 1,080 px',        1, 1),
(32, 7, '비율',      '16:9',                    0, 2),
(33, 7, '파일 형식', 'JPG / PNG / MP4',         0, 3),
(34, 7, '안전 영역', '상하좌우 80px 이상',       0, 4),
-- DID 세로형
(35, 8, '해상도',    '1,080 × 1,920 px',        1, 1),
(36, 8, '비율',      '9:16',                    0, 2),
(37, 8, '파일 형식', 'JPG / PNG / MP4',         0, 3),
(38, 8, '안전 영역', '상하좌우 80px 이상',       0, 4),
-- 카페거리 행잉배너
(47, 11, '규격 (인쇄)',  '1,800 × 400 mm',      1, 1),
(48, 11, '디자인 파일',  '원사이즈 +5mm 블리드', 0, 2),
(49, 11, '소재',         '폼보드',               0, 3),
-- 아뜨리움 행잉배너
(52, 12, '규격 (인쇄)',  '1,200 × 400 mm',      1, 1),
(53, 12, '디자인 파일',  '원사이즈 +5mm 블리드', 0, 2),
(54, 12, '소재',         '폼보드',               0, 3),
-- 스탠드배너
(62, 14, '규격 (인쇄)',  '365 × 1,100 mm',             1, 1),
(63, 14, '디자인 파일',  '+5mm 블리드 (상단 30mm 여백)', 0, 2),
(64, 14, '소재',         '폴리에스터 원단',              0, 3),
(65, 14, '해상도',       '150 dpi 이상',                0, 4),
(66, 14, '색상 모드',    'CMYK',                        0, 5);

-- =====================================================================
-- 7. 다운로드 파일 목록
-- =====================================================================

INSERT OR IGNORE INTO download_files (sort_order, icon, title, description, file_url, file_label, extra_url, extra_label, is_active) VALUES
(1, '📋', '입점안내 가이드',          '제출서류·프로세스·운영규정',     '', '📥 가이드 PDF', '', '',            1),
(2, '📱', '온라인 AD 가이드',         '메인·상세·섬네일 규격 및 예시', '', '📥 가이드 PDF', '', '🗂 AI 템플릿', 1),
(3, '🖥', 'DID 가이드',              '가로·세로형 규격 및 예시',       '', '📥 가이드 PDF', '', '🗂 PSD 템플릿',1),
(4, '🎌', '행잉배너 가이드',          '카페거리·아뜨리움 규격 및 예시', '', '📥 가이드 PDF', '', '🗂 AI 템플릿', 1),
(5, '🔤', '공통 서체 파일',           '나눔스퀘어네오 전 웨이트', 'https://hangeul.naver.com/font', '🔗 네이버 서체 다운로드', '', '', 1),
(6, '📝', '전자계약 체결 가이드',     '프리미엄 나이스다큐 가입 및 거래처 등록', 'https://premium.nicedocu.com', '🔗 웹사이트 이동', '', '', 1),
(7, '🧾', '전자세금계산서 발급 가이드','트러스빌 가입', 'https://www.trusbill.or.kr/MainForm.jsp', '🔗 웹사이트 이동', '', '', 1);
