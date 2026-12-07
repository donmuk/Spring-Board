-- PUBLIC INITIAL DATA ONLY: no real member records, password hashes, posts, files, household or schedule data.
-- Create the schema, register your own account, then SET spring_board.bootstrap_user = 'your_registered_id';
BEGIN;
SET standard_conforming_strings = on;
DO $seed$
BEGIN
 IF NOT EXISTS(SELECT 1 FROM mp_member WHERE userid=current_setting('spring_board.bootstrap_user',true)) THEN
  RAISE EXCEPTION 'Register an account first, then SET spring_board.bootstrap_user to its ID';
 END IF;
 IF EXISTS(SELECT 1 FROM mp_menu) OR EXISTS(SELECT 1 FROM mp_button) OR EXISTS(SELECT 1 FROM mp_chord_sheet) OR EXISTS(SELECT 1 FROM mp_code_master) THEN
  RAISE EXCEPTION 'Initial data requires empty configuration tables; existing data will not be overwritten';
 END IF;
END $seed$;

-- mp_code_master
INSERT INTO mp_code_master(group_code,group_name,description,enabled_yn,attr_name01,attr_name02,attr_name03,attr_name04,attr_name05,attr_name06,attr_name07,attr_name08,attr_name09,attr_name10,created_by,updated_by) VALUES('USE_YN','사용 여부','Y=사용, N=미사용의 공통 구분','Y',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,current_setting('spring_board.bootstrap_user'),current_setting('spring_board.bootstrap_user'));

-- mp_menu
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(10,NULL,NULL,1,'MUSIC','악보관리','GROUP',NULL,20,'Y','MEMBER','코드악보 검색과 관리자 등록·수정을 제공합니다.');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(20,NULL,NULL,1,'STOCK','주식관리','GROUP',NULL,30,'Y','MEMBER','보유종목, 매매기록과 관심종목을 관리할 메뉴입니다.');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(30,NULL,NULL,1,'SCHEDULE','일정관리','GROUP',NULL,40,'Y','MEMBER','일정, 할 일과 반복 일정을 관리할 메뉴입니다.');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(40,NULL,NULL,1,'HOUSEHOLD','가계부 관리','GROUP',NULL,50,'Y','MEMBER','수입·지출 내역과 월별 결산, 분류·계좌를 관리할 메뉴입니다.');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(90,NULL,NULL,1,'BOARD_MANAGEMENT','게시판 관리','GROUP',NULL,900,'Y','MEMBER','MEMO 게시판의 글과 첨부파일·댓글을 관리합니다.');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(100,NULL,NULL,1,'COMMON_MANAGEMENT','공통관리','GROUP',NULL,1000,'Y','SYSTEM_ADMIN','메뉴 등록, 사용자별 메뉴·버튼 권한과 공통코드를 관리합니다.');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(1,90,1,2,'MEMO','MEMO','PAGE','/board/list',10,'Y','MEMBER','메모를 작성하고 검색하며 첨부파일과 댓글을 관리합니다.');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(11,10,1,2,'CHORD_LIST','코드악보 조회','PAGE','/chords',10,'Y','MEMBER','공개 악보를 검색하고 팝업에서 키·박자·소절 표시를 조절합니다.');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(12,10,1,2,'CHORD_ADMIN','코드악보관리','PAGE','/chords/admin',20,'Y','CHORD_ADMIN','코드악보를 등록·수정하고 공개 여부를 관리합니다.');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(21,20,1,2,'STOCK_RECORDS','투자기록','GROUP',NULL,10,'Y','MEMBER','보유 자산과 매수·매도 기록을 묶어 관리합니다.');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(24,20,1,2,'STOCK_WATCH','관심종목','PAGE','/workspace/menu/24',20,'Y','MEMBER','관심 종목과 관찰 메모를 관리할 예정입니다.');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(31,30,1,2,'SCHEDULE_CALENDAR','일정조회','PAGE','/schedule/calendar',10,'Y','MEMBER','일정 달력·월·주·일 조회 및 일정 관리');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(32,30,1,2,'SCHEDULE_TASKS','할 일','PAGE','/schedule/tasks',20,'Y','MEMBER','할 일 상태·우선순위·마감일 관리');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(33,30,1,2,'SCHEDULE_REPEAT','반복일정','PAGE','/schedule/repeat',30,'Y','MEMBER','매일·매주·매월 반복일정 관리');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(41,40,1,2,'HOUSEHOLD_LEDGER','수입·지출','GROUP',NULL,10,'Y','MEMBER','수입과 지출 기록을 구분하여 관리합니다.');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(44,40,1,2,'HOUSEHOLD_MONTHLY','월별결산','PAGE','/household/monthly',20,'Y','MEMBER','사용자별 가계부 월별결산 관리');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(45,40,1,2,'HOUSEHOLD_CATEGORY','분류관리','PAGE','/household/category',30,'Y','MEMBER','사용자별 가계부 분류관리 관리');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(46,40,1,2,'HOUSEHOLD_ACCOUNT','계좌관리','PAGE','/household/account',40,'Y','MEMBER','사용자별 가계부 계좌관리 관리');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(101,100,1,2,'COMMON_MENUS','메뉴관리','PAGE','/common/menus',10,'Y','SYSTEM_ADMIN','최대 3단계 메뉴를 등록·수정합니다.');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(102,100,1,2,'COMMON_PERMISSIONS','사용자별 권한관리','PAGE','/common/permissions',20,'Y','SYSTEM_ADMIN','회원별 메뉴·버튼 권한을 부여·회수합니다.');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(103,100,1,2,'COMMON_CODES','공통코드관리','PAGE','/common/codes',30,'Y','SYSTEM_ADMIN','공통코드 master와 detail 및 관리항목 10개를 관리합니다.');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(1021,40,1,2,'HOUSEHOLD_BUDGET','월별예산','PAGE','/household/budget',25,'Y','MEMBER','사용자별 가계부 월별예산 관리');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(22,21,2,3,'STOCK_HOLDINGS','보유종목','PAGE','/workspace/menu/22',10,'Y','MEMBER','보유 수량, 매입 단가와 종목별 투자 현황을 관리할 예정입니다.');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(23,21,2,3,'STOCK_TRADES','매매내역','PAGE','/workspace/menu/23',20,'Y','MEMBER','매수·매도 일자, 수량, 단가와 수수료를 기록할 예정입니다.');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(42,41,2,3,'HOUSEHOLD_INCOME','수입내역','PAGE','/household/income',10,'Y','MEMBER','사용자별 가계부 수입내역 관리');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(43,41,2,3,'HOUSEHOLD_EXPENSE','지출내역','PAGE','/household/expense',20,'Y','MEMBER','사용자별 가계부 지출내역 관리');
INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,description) VALUES(1020,41,2,3,'HOUSEHOLD_TRANSFER','계좌이체','PAGE','/household/transfer',30,'Y','MEMBER','사용자별 가계부 계좌이체 관리');

-- mp_button
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('CHORD_EDIT',12,'악보 불러오기·수정','Y','Y',90);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('CHORD_SAVE',12,'악보 저장','Y','Y',100);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('CHORD_VIEW',11,'악보 보기','Y','Y',80);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('COMMON_AUTH_SAVE',102,'사용자 권한 저장','Y','Y',120);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('COMMON_CODE_SAVE',103,'공통코드 저장','Y','Y',130);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('COMMON_MENU_SAVE',101,'메뉴 등록·수정','Y','Y',110);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('HH_ACCOUNT_SAVE',46,'가계부 등록·수정·삭제','Y','Y',10);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('HH_BUDGET_SAVE',1021,'가계부 등록·수정·삭제','Y','Y',10);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('HH_CATEGORY_SAVE',45,'가계부 등록·수정·삭제','Y','Y',10);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('HH_EXPENSE_SAVE',43,'가계부 등록·수정·삭제','Y','Y',10);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('HH_INCOME_SAVE',42,'가계부 등록·수정·삭제','Y','Y',10);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('HH_TRANSFER_SAVE',1020,'가계부 등록·수정·삭제','Y','Y',10);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('MEMO_CREATE',1,'글 작성','Y','Y',10);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('MEMO_DELETE',1,'글 삭제','Y','Y',30);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('MEMO_DOWNLOAD',1,'첨부 다운로드','Y','Y',70);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('MEMO_REPLY_CREATE',1,'댓글 작성','Y','Y',40);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('MEMO_REPLY_DELETE',1,'댓글 삭제','Y','Y',60);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('MEMO_REPLY_UPDATE',1,'댓글 수정','Y','Y',50);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('MEMO_UPDATE',1,'글 수정','Y','Y',20);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('SC_CALENDAR_SAVE',31,'일정 등록·수정·삭제','Y','Y',10);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('SC_REPEAT_SAVE',33,'일정 등록·수정·삭제','Y','Y',10);
INSERT INTO mp_button(button_code,menu_id,button_name,default_yn,enabled_yn,sort_order) VALUES('SC_TASKS_SAVE',32,'일정 등록·수정·삭제','Y','Y',10);

-- mp_chord_sheet
INSERT INTO mp_chord_sheet(sheet_id,title,artist,original_key,key_mode,chord_content,source_note,publish_yn,created_by,updated_by,time_signature) VALUES(1,'작은 아침','우리 연습실','C','MAJOR','{verse: 1절}
| [C:2]창을 열고 [G/B:2]숨을 쉬면 | [Am7:2]오늘의 [F:2]연습이 시작돼 |

{chorus: 후렴}
| [C/E:2]한 걸음씩 [F:2]나아가요 | [Dm7:1]우리만의 [G7:2]리듬으로 [C:1] |','화면 구성 시 직접 작성한 연습곡. 외부 사이트 악보를 수집하지 않음.','Y',current_setting('spring_board.bootstrap_user'),current_setting('spring_board.bootstrap_user'),'4/4');
INSERT INTO mp_chord_sheet(sheet_id,title,artist,original_key,key_mode,chord_content,source_note,publish_yn,created_by,updated_by,time_signature) VALUES(2,'느린 산책','우리 연습실','G','MAJOR','{verse: 1절}
| [G:2]천천히 [D/F#:1]걸어가요 | [Em7:2]마음에 [Cadd9:1]박자를 맞춰 |

{chorus: 후렴}
| [Am7:2]잠깐 쉬어도 [D7:1]괜찮아요 | [G:1]다시 한 번 [C:1]시작해 [G:1] |','화면 구성 시 직접 작성한 연습곡. 외부 사이트 악보를 수집하지 않음.','Y',current_setting('spring_board.bootstrap_user'),current_setting('spring_board.bootstrap_user'),'3/4');

-- mp_code_detail
INSERT INTO mp_code_detail(group_code,detail_code,detail_name,sort_order,enabled_yn,attr01,attr02,attr03,attr04,attr05,attr06,attr07,attr08,attr09,attr10,created_by,updated_by) VALUES('USE_YN','N','미사용',20,'Y',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,current_setting('spring_board.bootstrap_user'),current_setting('spring_board.bootstrap_user'));
INSERT INTO mp_code_detail(group_code,detail_code,detail_name,sort_order,enabled_yn,attr01,attr02,attr03,attr04,attr05,attr06,attr07,attr08,attr09,attr10,created_by,updated_by) VALUES('USE_YN','Y','사용',10,'Y',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,current_setting('spring_board.bootstrap_user'),current_setting('spring_board.bootstrap_user'));

INSERT INTO mp_system_admin(userid) VALUES(current_setting('spring_board.bootstrap_user'));
INSERT INTO mp_chord_admin(userid) VALUES(current_setting('spring_board.bootstrap_user'));

-- Keep generated keys ahead of existing identifiers.
SELECT setval('mp_board_seq', GREATEST(COALESCE((SELECT MAX(bno) FROM mp_board),0),1)::bigint, COALESCE((SELECT MAX(bno)>0 FROM mp_board),false));
SELECT setval('mp_reply_seq', GREATEST(COALESCE((SELECT MAX(rno) FROM mp_reply),0),1)::bigint, COALESCE((SELECT MAX(rno)>0 FROM mp_reply),false));
SELECT setval('seq_mp_file_no', GREATEST(COALESCE((SELECT MAX(file_no) FROM mp_file),0),1)::bigint, COALESCE((SELECT MAX(file_no)>0 FROM mp_file),false));
SELECT setval('mp_menu_seq', GREATEST(COALESCE((SELECT MAX(menu_id) FROM mp_menu),0),1)::bigint, COALESCE((SELECT MAX(menu_id)>0 FROM mp_menu),false));
SELECT setval('mp_chord_sheet_seq', GREATEST(COALESCE((SELECT MAX(sheet_id) FROM mp_chord_sheet),0),1)::bigint, COALESCE((SELECT MAX(sheet_id)>0 FROM mp_chord_sheet),false));
SELECT setval('mp_hh_account_seq', GREATEST(COALESCE((SELECT MAX(account_id) FROM mp_hh_account),0),1)::bigint, COALESCE((SELECT MAX(account_id)>0 FROM mp_hh_account),false));
SELECT setval('mp_hh_category_seq', GREATEST(COALESCE((SELECT MAX(category_id) FROM mp_hh_category),0),1)::bigint, COALESCE((SELECT MAX(category_id)>0 FROM mp_hh_category),false));
SELECT setval('mp_hh_entry_seq', GREATEST(COALESCE((SELECT MAX(entry_id) FROM mp_hh_entry),0),1)::bigint, COALESCE((SELECT MAX(entry_id)>0 FROM mp_hh_entry),false));
SELECT setval('mp_hh_budget_seq', GREATEST(COALESCE((SELECT MAX(budget_id) FROM mp_hh_budget),0),1)::bigint, COALESCE((SELECT MAX(budget_id)>0 FROM mp_hh_budget),false));
SELECT setval('mp_sc_event_seq', GREATEST(COALESCE((SELECT MAX(event_id) FROM mp_sc_event),0),1)::bigint, COALESCE((SELECT MAX(event_id)>0 FROM mp_sc_event),false));
SELECT setval('mp_sc_task_seq', GREATEST(COALESCE((SELECT MAX(task_id) FROM mp_sc_task),0),1)::bigint, COALESCE((SELECT MAX(task_id)>0 FROM mp_sc_task),false));
COMMIT;
