-- =====================================================
-- 초기 데이터 시드
-- =====================================================

-- 관리자 계정 (password: admin1234 — bcrypt 대신 sha256 hex 사용, 실제 운영 시 교체)
INSERT OR IGNORE INTO admins (username, password_hash)
VALUES ('admin', 'admin1234');

-- =====================================================
-- 입점 프로세스
-- =====================================================
INSERT OR IGNORE INTO checkin_steps (step_order, title, description, deadline_label, badge_type) VALUES
(1, '입점 제안 및 MD 협의', '담당 MD와 입점 조건(기간, 위치, 수수료 등)을 사전 협의합니다. 브랜드 소개서 및 대표 상품 자료를 준비해 주세요.', 'D-30 이전', 'blue'),
(2, '서류 제출 및 거래처 등록', '브랜드 소개서, 사업자등록증, 계좌 사본, 법인등기부등본(또는 주민등록등본)을 제출합니다. 전자계약을 위해 프리미엄 나이스다큐 가입 및 인증서 등록이 필요합니다.', 'D-30 마감', 'red'),
(3, '인테리어 시안 및 상품 물량 제출', '행사장 인테리어 시안(평면 또는 3D 도면)과 상품 물량 리스트(품목·금액·수량)를 제출합니다. 행거, 집기, 거울 등 집기 현황도 사전 확인이 필요합니다.', 'D-21 마감', 'red'),
(4, '광고·홍보물 소재 제출', 'DID 소재(1920×1080 / 1080×1920 JPG), 대표 이미지 및 로고 파일(JPG/AI), 브랜드 설명(15~25자)을 제출합니다. 행사 타이틀 및 POP 소재도 이 시기에 함께 준비하세요.', 'D-14 마감', 'red'),
(5, '파트너스 사이트 등록 및 POS 교육', '아이파크몰 파트너스 사이트(pms.iparkmall.co.kr)에서 매출 확인 ID 발급, 출입 신청(입/퇴점 2일 전)을 진행합니다. POS 교육은 행사 시작일 오전 10시 5F 상품권데스크에서 진행됩니다. 트러스빌(trusbill.or.kr) 가입도 완료해 주세요.', 'D-7 마감', 'red'),
(6, '행사 시작 및 운영', '사원증 패용 필수(5F 상품권데스크 현금 3,000원 보증금 지참). 22시 이후 1층 전체 마감. 상품 입고는 별주차장 지하1F 하역장 → 45호기 화물 E/V 이용.', '행사 당일', 'green'),
(7, '세금계산서 발급 및 정산', '행사 종료 익월 3~4일 내 트러스빌에서 계산서 승인 요청. 담당자 성명·전화번호·이메일을 사전에 등록해 주세요.', '행사 종료 후', 'blue');

-- =====================================================
-- 제출서류 목록
-- =====================================================
INSERT OR IGNORE INTO document_items (category, doc_name, doc_content, deadline_label, deadline_class, link_url, link_text, sort_order) VALUES
('계약 전', '브랜드 소개서', '브랜드 연혁, 소개, 대표 상품, 매장 운영 현황 등', 'D-30', 'd30', NULL, NULL, 1),
('계약 전', '사업자등록증', '계약 시 거래처 등록에 필요한 사업자등록증', 'D-30', 'd30', NULL, NULL, 2),
('계약 전', '계좌 사본', '판매대금 입금 계좌', 'D-30', 'd30', NULL, NULL, 3),
('계약 전', '법인등기부등본 / 주민등록등본', '법인: 등기부등본 / 개인: 주민등록등본', 'D-30', 'd30', NULL, NULL, 4),
('계약서류', '입점 공문', '기간 / 수수료 작성', 'D-21', 'd21', NULL, NULL, 5),
('계약서류', '파견사원 공문', '기간 / 근무 인원 / 인건비 (협력업체 100% 부담)', 'D-21', 'd21', NULL, NULL, 6),
('행사 준비', '인테리어 시안', '평면 또는 3D 도면 / 행거·집기·거울 등 확인', 'D-21', 'd21', NULL, NULL, 7),
('행사 준비', '행사 물량', '품목 / 금액 / 수량 등 입고 물량 LIST', 'D-21', 'd21', NULL, NULL, 8),
('행사 준비', '프로모션', '세일, 사은품 등 진행 프로모션', 'D-21', 'd21', NULL, NULL, 9),
('광고 소재', '행사 타이틀', '브랜드 작성 내용 확인 후 수정 검토', 'D-21', 'd21', NULL, NULL, 10),
('광고 소재', 'POP / 앱 광고용 대표 품목', '대표 품목 2~3개 금액', 'D-21', 'd21', NULL, NULL, 11),
('광고 소재', 'DID 소재', '1920×1080 / 1080×1920 JPG', 'D-14', 'd14', NULL, NULL, 12),
('광고 소재', '대표 이미지 및 로고', 'JPG / AI 파일 (기획 광고 제작 시 첨부)', 'D-14', 'd14', NULL, NULL, 13),
('시스템 등록', '전자계약 — 프리미엄 나이스다큐', '가입 및 인증서 등록', 'D-21', 'd21', 'https://premium.nicedocu.com', '🔗 사이트', 14),
('시스템 등록', '세금계산서 — 트러스빌', '가입 및 인증서 등록 / 행사 종료 익월 3~4일 승인 요청', 'D-7', 'd7', 'https://www.trusbill.or.kr/MainForm.jsp', '🔗 사이트', 15),
('시스템 등록', '파트너스 사이트', '매출 확인 / 출입 신청 / 모바일 앱 가입', 'D-7', 'd7', 'https://pms.iparkmall.co.kr', '🔗 사이트', 16),
('시스템 등록', '세금계산서 담당자', '담당자 성명 / 전화번호 / 이메일 주소', 'D-21', 'd21', NULL, NULL, 17);

-- =====================================================
-- 광고·홍보물 규격 — 앱/웹
-- =====================================================
INSERT OR IGNORE INTO ad_specs (channel, channel_label, item_name, item_sub, icon_text, sort_order) VALUES
('app_web', '앱 / 웹 광고 배너', '메인 배너', '앱 메인 화면 최상단', 'M', 1),
('app_web', '앱 / 웹 광고 배너', '상세페이지', '스크롤형 세로 배너', 'D', 2),
('app_web', '앱 / 웹 광고 배너', '섬네일', '목록 및 검색 노출', 'T', 3);

-- 메인 배너 rows
INSERT OR IGNORE INTO ad_spec_rows (spec_id, label, value, is_accent, sort_order) VALUES
(1, '규격', '640 × 1,136 px', 1, 1),
(1, '해상도', '72 dpi', 0, 2),
(1, '파일 형식', 'JPG / PNG', 0, 3),
(1, '용량', '1 MB 이하', 0, 4),
(1, '서체', '나눔스퀘어네오 EXB', 0, 5);

-- 상세페이지 rows
INSERT OR IGNORE INTO ad_spec_rows (spec_id, label, value, is_accent, sort_order) VALUES
(2, '규격', '가로 720 px 이상', 1, 1),
(2, '세로', '제한 없음 (권장 2000↑)', 0, 2),
(2, '파일 형식', 'JPG / PNG', 0, 3),
(2, '용량', '3 MB 이하', 0, 4),
(2, '서체', '나눔스퀘어네오 EXB', 0, 5);

-- 섬네일 rows
INSERT OR IGNORE INTO ad_spec_rows (spec_id, label, value, is_accent, sort_order) VALUES
(3, '규격', '576 × 288 px', 1, 1),
(3, '비율', '2:1 (가로형)', 0, 2),
(3, '파일 형식', 'JPG / PNG', 0, 3),
(3, '용량', '500 KB 이하', 0, 4),
(3, '서체', '나눔스퀘어네오 EXB', 0, 5);

-- =====================================================
-- 멀티비전
-- =====================================================
INSERT OR IGNORE INTO ad_specs (channel, channel_label, item_name, item_sub, icon_text, sort_order) VALUES
('multivision', '멀티비전 (옥외 디지털 사이니지)', '패션관 3층', '에스컬레이터 인근', '패션3F', 1),
('multivision', '멀티비전 (옥외 디지털 사이니지)', '패션관 6층', '주요 동선', '패션6F', 2),
('multivision', '멀티비전 (옥외 디지털 사이니지)', '더 센터', '아트리움 대형 스크린', '더센터', 3);

-- 패션관 3층
INSERT OR IGNORE INTO ad_spec_rows (spec_id, label, value, is_accent, sort_order) VALUES
(4, '해상도', '1,920 × 1,080 px', 1, 1),
(4, '비율', '16:9 가로형', 0, 2),
(4, '소재', 'MP4 / JPG', 0, 3),
(4, '영상 길이', '15초 이하', 0, 4),
(4, '용량', '50 MB 이하', 0, 5);

-- 패션관 6층
INSERT OR IGNORE INTO ad_spec_rows (spec_id, label, value, is_accent, sort_order) VALUES
(5, '해상도', '1,920 × 1,080 px', 1, 1),
(5, '비율', '16:9 가로형', 0, 2),
(5, '소재', 'MP4 / JPG', 0, 3),
(5, '영상 길이', '15초 이하', 0, 4),
(5, '용량', '50 MB 이하', 0, 5);

-- 더 센터
INSERT OR IGNORE INTO ad_spec_rows (spec_id, label, value, is_accent, sort_order) VALUES
(6, '해상도', '3,840 × 2,160 px', 1, 1),
(6, '비율', '16:9 (4K)', 0, 2),
(6, '소재', 'MP4 / JPG', 0, 3),
(6, '영상 길이', '30초 이하', 0, 4),
(6, '용량', '200 MB 이하', 0, 5);

-- =====================================================
-- DID
-- =====================================================
INSERT OR IGNORE INTO ad_specs (channel, channel_label, item_name, item_sub, icon_text, sort_order) VALUES
('did', 'DID (Digital Information Display)', 'DID 가로형', '층간 이동 동선 안내판', '가', 1),
('did', 'DID (Digital Information Display)', 'DID 세로형', '엘리베이터·매장 입구', '세', 2);

INSERT OR IGNORE INTO ad_spec_rows (spec_id, label, value, is_accent, sort_order) VALUES
(7, '해상도', '1,920 × 1,080 px', 1, 1),
(7, '비율', '16:9', 0, 2),
(7, '파일 형식', 'JPG / PNG / MP4', 0, 3),
(7, '안전 영역', '상하좌우 80px 이상', 0, 4);

INSERT OR IGNORE INTO ad_spec_rows (spec_id, label, value, is_accent, sort_order) VALUES
(8, '해상도', '1,080 × 1,920 px', 1, 1),
(8, '비율', '9:16', 0, 2),
(8, '파일 형식', 'JPG / PNG / MP4', 0, 3),
(8, '안전 영역', '상하좌우 80px 이상', 0, 4);

-- =====================================================
-- SNS
-- =====================================================
INSERT OR IGNORE INTO ad_specs (channel, channel_label, item_name, item_sub, icon_text, sort_order) VALUES
('sns', 'SNS / 릴스 콘텐츠', 'SNS 정방형 섬네일', '인스타그램 피드·카카오채널', 'SNS', 1),
('sns', 'SNS / 릴스 콘텐츠', '릴스 / 스토리 섬네일', '인스타그램·유튜브 쇼츠', '릴스', 2);

INSERT OR IGNORE INTO ad_spec_rows (spec_id, label, value, is_accent, sort_order) VALUES
(9, '규격', '1,080 × 1,080 px', 1, 1),
(9, '비율', '1:1', 0, 2),
(9, '파일 형식', 'JPG / PNG', 0, 3),
(9, '텍스트 비중', '전체 영역의 20% 이하', 0, 4);

INSERT OR IGNORE INTO ad_spec_rows (spec_id, label, value, is_accent, sort_order) VALUES
(10, '규격', '1,080 × 1,920 px', 1, 1),
(10, '비율', '9:16', 0, 2),
(10, '파일 형식', 'JPG / PNG', 0, 3),
(10, '안전 영역', '상하 250px 여백 권장', 0, 4);

-- =====================================================
-- 행잉배너
-- =====================================================
INSERT OR IGNORE INTO ad_specs (channel, channel_label, item_name, item_sub, icon_text, sort_order) VALUES
('hanging_banner', '행잉배너', '카페거리 행잉배너', '상층 천장 행거 고정식 | 📍 카페거리 — 패션/리빙 방면', '카페거리', 1),
('hanging_banner', '행잉배너', '아프리움 행잉배너', '아트리움 중앙 공중 설치 | 📍 아프리움', '아프리움', 2),
('hanging_banner', '행잉배너', '리빙파크 행사장 배너', '행사장 입구 및 내부 | 📍 리빙파크 정규 행사장', '리빙파크', 3);

INSERT OR IGNORE INTO ad_spec_rows (spec_id, label, value, is_accent, sort_order) VALUES
(11, '규격 (인쇄)', '1,800 × 400 mm', 1, 1),
(11, '디자인 파일', '원사이즈 +5mm 블리드', 0, 2),
(11, '소재', '현수막지 / 비단 원단', 0, 3),
(11, '해상도', '100 dpi 이상', 0, 4),
(11, '색상 모드', 'CMYK', 0, 5);

INSERT OR IGNORE INTO ad_spec_rows (spec_id, label, value, is_accent, sort_order) VALUES
(12, '규격 (인쇄)', '1,200 × 400 mm', 1, 1),
(12, '디자인 파일', '원사이즈 +5mm 블리드', 0, 2),
(12, '소재', '현수막지 / 투명 PVC', 0, 3),
(12, '해상도', '100 dpi 이상', 0, 4),
(12, '색상 모드', 'CMYK', 0, 5);

INSERT OR IGNORE INTO ad_spec_rows (spec_id, label, value, is_accent, sort_order) VALUES
(13, '규격 (인쇄)', '1,200 × 400 mm', 1, 1),
(13, '디자인 파일', '원사이즈 +5mm 블리드', 0, 2),
(13, '소재', '현수막지', 0, 3),
(13, '해상도', '100 dpi 이상', 0, 4),
(13, '색상 모드', 'CMYK', 0, 5);

-- =====================================================
-- 스탠드배너
-- =====================================================
INSERT OR IGNORE INTO ad_specs (channel, channel_label, item_name, item_sub, icon_text, sort_order) VALUES
('stand_banner', '스탠드배너', '롤업 스탠드배너', '매장 입구 / 행사장 안내', '롤업', 1);

INSERT OR IGNORE INTO ad_spec_rows (spec_id, label, value, is_accent, sort_order) VALUES
(14, '규격 (인쇄)', '365 × 1,100 mm', 1, 1),
(14, '디자인 파일', '+5mm 블리드 (상단 30mm 여백)', 0, 2),
(14, '소재', '폴리에스터 원단', 0, 3),
(14, '해상도', '150 dpi 이상', 0, 4),
(14, '색상 모드', 'CMYK', 0, 5);
