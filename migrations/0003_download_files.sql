-- 다운로드 파일 관리 테이블
CREATE TABLE IF NOT EXISTS download_files (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  sort_order INTEGER NOT NULL DEFAULT 0,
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

-- 초기 데이터 삽입
INSERT INTO download_files (sort_order, icon, title, description, file_url, file_label, extra_url, extra_label) VALUES
(1, '📋', '입점안내 가이드', '제출서류·프로세스·운영규정', '', '📥 가이드 PDF', '', ''),
(2, '📱', '온라인 AD 가이드', '메인·상세·섬네일 규격 및 예시', '', '📥 가이드 PDF', '', '🗂 AI 템플릿'),
(3, '🖥', 'DID 가이드', '가로·세로형 규격 및 예시', '', '📥 가이드 PDF', '', '🗂 PSD 템플릿'),
(4, '🎌', '행잉배너 가이드', '카페거리·아뜨리움 규격 및 예시', '', '📥 가이드 PDF', '', '🗂 AI 템플릿'),
(5, '🔤', '공통 서체 파일', '나눔스퀘어네오 전 웨이트', 'https://hangeul.naver.com/font', '🔗 네이버 서체 다운로드', '', ''),
(6, '📝', '전자계약 체결 가이드', '프리미엄 나이스다큐 가입 및 거래처 등록', 'https://premium.nicedocu.com', '🔗 웹사이트 이동', '', ''),
(7, '🧾', '전자세금계산서 발급 가이드', '트러스빌 가입', 'https://www.trusbill.or.kr/MainForm.jsp', '🔗 웹사이트 이동', '', '');
