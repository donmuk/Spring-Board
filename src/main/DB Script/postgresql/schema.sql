-- PostgreSQL schema generated from the actual Oracle BOARD schema. No data or credentials.
-- Run on an empty target database; existing Oracle objects are not changed.
CREATE TABLE mp_board (
  bno numeric NOT NULL,
  title varchar(100) NOT NULL,
  content varchar(2000) NOT NULL,
  writer varchar(100) NOT NULL,
  regdate timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
  hit numeric DEFAULT 0,
  CONSTRAINT sys_c0011159 PRIMARY KEY(bno)
);
COMMENT ON TABLE mp_board IS '메모장 본문 저장 테이블. 기존 게시판의 물리 테이블명을 유지하며 제목·본문·작성자·등록 일시·조회수를 관리한다. UI 메뉴 이름만 메모장으로 변경되었다.';
COMMENT ON COLUMN mp_board.bno IS '메모 고유 번호이자 기본키. MP_BOARD_SEQ.NEXTVAL로 생성하며 댓글과 첨부파일에서 메모를 식별하는 참조 값으로 사용한다.';
COMMENT ON COLUMN mp_board.content IS '메모 본문. 상세 화면 표시 및 내용 검색에 사용하는 필수 값이다. 기존 VARCHAR(2000) 컬럼으로 코드악보 원본 CLOB과 별도로 관리한다.';
COMMENT ON COLUMN mp_board.hit IS '메모 상세 조회 누적 횟수. 상세 조회 시 기존 매퍼가 HIT=HIT+1로 증가시키며 목록의 조회수 표시에 사용한다.';
COMMENT ON COLUMN mp_board.regdate IS '메모 최초 등록 일시. PostgreSQL TIMESTAMP 형식으로 저장되며 기존 테이블 기본값을 사용한다.';
COMMENT ON COLUMN mp_board.title IS '메모 제목. 목록·상세 화면 표시 및 제목 검색에 사용하는 필수 값이다. 기존 컬럼은 VARCHAR(100)이며 실제 허용 길이는 DB의 BYTE/CHAR 길이 의미를 따른다.';
COMMENT ON COLUMN mp_board.writer IS '메모 작성자로 기록한 회원 아이디 또는 작성자 문자열. 현재 기존 스키마에서는 MP_MEMBER 외래키 없이 저장되며 작성자 표시와 작성자 검색에 사용한다.';
CREATE TABLE mp_button (
  button_code varchar(50) NOT NULL,
  menu_id numeric(19,0) NOT NULL,
  button_name varchar(60) NOT NULL,
  default_yn char(1) DEFAULT 'Y' NOT NULL,
  enabled_yn char(1) DEFAULT 'Y' NOT NULL,
  sort_order numeric(5,0) DEFAULT 0 NOT NULL,
  CONSTRAINT ck_mp_button_default CHECK(DEFAULT_YN IN ('Y','N')),
  CONSTRAINT ck_mp_button_enabled CHECK(ENABLED_YN IN ('Y','N')),
  CONSTRAINT pk_mp_button PRIMARY KEY(button_code)
);
COMMENT ON TABLE mp_button IS '화면의 업무 버튼 권한 정의. 메뉴별 버튼 코드·표시명·기본 허용 여부를 등록하며 사용자별 재정의와 메뉴 접근 권한을 결합해 화면 표시와 서버 요청을 검증한다.';
COMMENT ON COLUMN mp_button.button_code IS '업무 버튼 고유 코드. 화면의 data-button-code와 서버 권한 검사에 동일하게 사용한다.';
COMMENT ON COLUMN mp_button.button_name IS '권한 관리 화면에 표시할 업무 버튼 이름.';
COMMENT ON COLUMN mp_button.default_yn IS '사용자별 권한이 없을 때의 기본 허용 여부. Y=허용, N=거부.';
COMMENT ON COLUMN mp_button.enabled_yn IS '버튼 정의 사용 여부. N이면 사용자별 허용 설정이 있어도 실행을 거부한다.';
COMMENT ON COLUMN mp_button.menu_id IS '이 버튼이 속한 메뉴의 MP_MENU.MENU_ID. 메뉴 권한이 없으면 버튼을 허용해도 실행할 수 없다.';
COMMENT ON COLUMN mp_button.sort_order IS '동일 메뉴 안에서 권한 관리 목록에 표시할 정렬 순서.';
CREATE TABLE mp_chord_admin (
  userid varchar(40) NOT NULL,
  granted_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  CONSTRAINT pk_mp_chord_admin PRIMARY KEY(userid)
);
COMMENT ON TABLE mp_chord_admin IS '코드악보 관리자 권한 목록. MP_MEMBER의 회원 아이디를 지정하며 악보 관리 메뉴 노출과 관리 API의 등록·수정·비공개 조회 권한을 매 요청마다 확인하는 기준이다.';
COMMENT ON COLUMN mp_chord_admin.granted_at IS '관리자 지정 일시. Oracle DB 서버의 현지 시각을 DATE로 저장하며 최초 등록 시 CURRENT_TIMESTAMP가 기본 적용된다.';
COMMENT ON COLUMN mp_chord_admin.userid IS '코드악보 관리자로 지정된 회원 아이디. MP_MEMBER.USERID 참조 및 기본키. 동일 회원은 한 번만 지정되며 회원 탈퇴 시 관리자 지정도 함께 삭제된다.';
CREATE TABLE mp_chord_sheet (
  sheet_id numeric(19,0) NOT NULL,
  title varchar(100) NOT NULL,
  artist varchar(100) NOT NULL,
  original_key varchar(2) NOT NULL,
  key_mode varchar(5) DEFAULT 'MAJOR' NOT NULL,
  chord_content text NOT NULL,
  source_note varchar(300),
  publish_yn char(1) DEFAULT 'N' NOT NULL,
  created_by varchar(40),
  created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_by varchar(40),
  updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  time_signature varchar(5) DEFAULT '4/4' NOT NULL,
  version_no numeric(10,0) DEFAULT 0 NOT NULL,
  CONSTRAINT ck_mp_chord_sheet_artist CHECK(TRIM(ARTIST) IS NOT NULL),
  CONSTRAINT ck_mp_chord_sheet_id CHECK(SHEET_ID > 0),
  CONSTRAINT ck_mp_chord_sheet_key CHECK(ORIGINAL_KEY IN ('C','C#','Db','D','D#','Eb','E','F','F#','Gb','G','G#','Ab','A','A#','Bb','B')),
  CONSTRAINT ck_mp_chord_sheet_meter CHECK(TIME_SIGNATURE IN ('2/4','3/4','4/4','6/8','9/8','12/8')),
  CONSTRAINT ck_mp_chord_sheet_mode CHECK(KEY_MODE IN ('MAJOR','MINOR')),
  CONSTRAINT ck_mp_chord_sheet_publish CHECK(PUBLISH_YN IN ('Y','N')),
  CONSTRAINT ck_mp_chord_sheet_title CHECK(TRIM(TITLE) IS NOT NULL),
  CONSTRAINT ck_mp_chord_sheet_version CHECK(VERSION_NO >= 0),
  CONSTRAINT pk_mp_chord_sheet PRIMARY KEY(sheet_id)
);
COMMENT ON TABLE mp_chord_sheet IS '코드악보 원본 저장소. 곡명·아티스트 검색과 공개 악보 조회, 관리자 등록·수정·공개 설정에 사용한다. 코드와 박자 원본을 저장하며 화면의 키 변환 결과는 저장하지 않는다.';
COMMENT ON COLUMN mp_chord_sheet.artist IS '가수·밴드·작곡자 등 악보에 표시할 아티스트명. 최대 100자이며 공백만 입력할 수 없다. 곡명과 함께 검색 대상으로 사용한다.';
COMMENT ON COLUMN mp_chord_sheet.chord_content IS '원키 기준 코드악보 CLOB 원본. |로 소절, 줄바꿈으로 행을 구분하며 [C], [Am7], [G/B]로 코드를 표시한다. [C:2]는 해당 박자표 기준 2박 길이이고 생략 시 남은 박을 균등 분할한다. {verse: 1절} 등 구간 표기를 지원한다. 서버에서 20000자 및 소절별 박 수를 검증하고 HTML로 실행하지 않는다.';
COMMENT ON COLUMN mp_chord_sheet.created_at IS '악보 최초 등록 일시. Oracle DB 서버 현지 시각을 DATE로 저장하며 기본값은 CURRENT_TIMESTAMP이다. 목록 최신순 정렬 기준으로 사용한다.';
COMMENT ON COLUMN mp_chord_sheet.created_by IS '최초 등록 회원 아이디. MP_MEMBER.USERID를 참조한다. 등록자는 악보 관리 권한을 별도로 확인해야 하며 회원 탈퇴 시 이 값만 NULL로 바꾸고 악보 원본은 유지한다.';
COMMENT ON COLUMN mp_chord_sheet.key_mode IS '원본 악보의 조성. MAJOR=장조, MINOR=단조이며 기본값은 MAJOR이다. 단조 표시 시 ORIGINAL_KEY 뒤에 m을 붙여 표시할 수 있다.';
COMMENT ON COLUMN mp_chord_sheet.original_key IS '원본 악보의 으뜸음. C, C#, Db, D, D#, Eb, E, F, F#, Gb, G, G#, Ab, A, A#, Bb, B 중 하나로 저장한다. 장조·단조 구분은 KEY_MODE에 저장하며 화면 키 조절의 기준음이다.';
COMMENT ON COLUMN mp_chord_sheet.publish_yn IS '일반 악보 조회 화면의 공개 여부. Y=공개, N=비공개·작성 중이며 기본값 N이다. DB 연동 시 일반 목록·상세는 Y인 악보만, 관리자는 전체 악보를 조회하도록 사용한다.';
COMMENT ON COLUMN mp_chord_sheet.sheet_id IS '코드악보 고유 식별번호. MP_CHORD_SHEET_SEQ.NEXTVAL로 발급하는 양의 정수 기본키이며 악보 상세 조회와 수정의 식별자로 사용한다.';
COMMENT ON COLUMN mp_chord_sheet.source_note IS '작성 출처와 이용 권리 확인 메모. 직접 작곡·작성 여부, 이용 허락 근거 등 관리자가 확인한 내용을 최대 300자로 기록한다. 외부 사이트의 악보를 무단 수집하는 기능은 제공하지 않는다.';
COMMENT ON COLUMN mp_chord_sheet.time_signature IS '원본 악보의 박자표. 2/4, 3/4, 4/4, 6/8, 9/8, 12/8 중 하나이며 기본값 4/4이다. 앞 숫자는 소절별 박자 번호 개수, 뒤 숫자는 기준 음가이다. 박자 표시 OFF에서도 원본 값은 유지한다.';
COMMENT ON COLUMN mp_chord_sheet.title IS '악보의 곡명. 관리자 등록 화면의 곡명 입력값으로 최대 100자이며 공백만 입력할 수 없다. 곡명 검색과 목록·상세 제목에 사용한다.';
COMMENT ON COLUMN mp_chord_sheet.updated_at IS '악보 최종 수정 일시. 최초 INSERT 시 CURRENT_TIMESTAMP가 기본 적용되며 이후 UPDATE 시 저장 서비스에서 명시적으로 CURRENT_TIMESTAMP로 갱신해야 한다. 자동 갱신 트리거는 사용하지 않는다.';
COMMENT ON COLUMN mp_chord_sheet.updated_by IS '마지막 수정 회원 아이디. MP_MEMBER.USERID를 참조하며 실제 저장 서비스가 수정 시 갱신해야 한다. 회원 탈퇴 시 NULL로 바꾸고 악보는 유지한다.';
COMMENT ON COLUMN mp_chord_sheet.version_no IS '동시 수정 충돌 방지용 버전 번호. 신규 악보는 0이며 UPDATE는 조회 당시 버전과 일치할 때만 실행하고 1 증가시킨다. 일치하지 않으면 다른 화면에서 수정된 것으로 처리한다.';
CREATE TABLE mp_code_detail (
  group_code varchar(40) NOT NULL,
  detail_code varchar(40) NOT NULL,
  detail_name varchar(100) NOT NULL,
  sort_order numeric(5,0) DEFAULT 0 NOT NULL,
  enabled_yn char(1) DEFAULT 'Y' NOT NULL,
  version_no numeric(10,0) DEFAULT 0 NOT NULL,
  attr01 varchar(200),
  attr02 varchar(200),
  attr03 varchar(200),
  attr04 varchar(200),
  attr05 varchar(200),
  attr06 varchar(200),
  attr07 varchar(200),
  attr08 varchar(200),
  attr09 varchar(200),
  attr10 varchar(200),
  created_by varchar(40),
  created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_by varchar(40),
  updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  CONSTRAINT ck_mp_code_detail_use CHECK(ENABLED_YN IN ('Y','N')),
  CONSTRAINT pk_mp_code_detail PRIMARY KEY(group_code,detail_code)
);
COMMENT ON TABLE mp_code_detail IS '공통코드 detail. 그룹별 상세 코드·표시명·사용 여부와 관리항목 ATTR01~ATTR10의 값 10개를 저장한다. 복합키로 그룹 내 코드 중복을 방지한다.';
COMMENT ON COLUMN mp_code_detail.attr01 IS '관리항목 1의 값. 최대 200자이며 master의 ATTR_NAME01에서 정의한 업무 속성을 저장한다. 미입력 시 NULL이다.';
COMMENT ON COLUMN mp_code_detail.attr02 IS '관리항목 2의 값. 최대 200자이며 master의 ATTR_NAME02에서 정의한 업무 속성을 저장한다. 미입력 시 NULL이다.';
COMMENT ON COLUMN mp_code_detail.attr03 IS '관리항목 3의 값. 최대 200자이며 master의 ATTR_NAME03에서 정의한 업무 속성을 저장한다. 미입력 시 NULL이다.';
COMMENT ON COLUMN mp_code_detail.attr04 IS '관리항목 4의 값. 최대 200자이며 master의 ATTR_NAME04에서 정의한 업무 속성을 저장한다. 미입력 시 NULL이다.';
COMMENT ON COLUMN mp_code_detail.attr05 IS '관리항목 5의 값. 최대 200자이며 master의 ATTR_NAME05에서 정의한 업무 속성을 저장한다. 미입력 시 NULL이다.';
COMMENT ON COLUMN mp_code_detail.attr06 IS '관리항목 6의 값. 최대 200자이며 master의 ATTR_NAME06에서 정의한 업무 속성을 저장한다. 미입력 시 NULL이다.';
COMMENT ON COLUMN mp_code_detail.attr07 IS '관리항목 7의 값. 최대 200자이며 master의 ATTR_NAME07에서 정의한 업무 속성을 저장한다. 미입력 시 NULL이다.';
COMMENT ON COLUMN mp_code_detail.attr08 IS '관리항목 8의 값. 최대 200자이며 master의 ATTR_NAME08에서 정의한 업무 속성을 저장한다. 미입력 시 NULL이다.';
COMMENT ON COLUMN mp_code_detail.attr09 IS '관리항목 9의 값. 최대 200자이며 master의 ATTR_NAME09에서 정의한 업무 속성을 저장한다. 미입력 시 NULL이다.';
COMMENT ON COLUMN mp_code_detail.attr10 IS '관리항목 10의 값. 최대 200자이며 master의 ATTR_NAME10에서 정의한 업무 속성을 저장한다. 미입력 시 NULL이다.';
COMMENT ON COLUMN mp_code_detail.created_at IS '최초 등록 일시. CURRENT_TIMESTAMP를 기본 저장한다.';
COMMENT ON COLUMN mp_code_detail.created_by IS '최초 등록 시스템 관리자 아이디.';
COMMENT ON COLUMN mp_code_detail.detail_code IS '그룹 안에서 유일한 상세 코드. 영문 대문자·숫자·밑줄로 최대 40바이트이며 등록 후 변경하지 않는다.';
COMMENT ON COLUMN mp_code_detail.detail_name IS '상세 코드의 사용자 표시명. 최대 100자.';
COMMENT ON COLUMN mp_code_detail.enabled_yn IS '상세 코드 사용 여부. Y=사용, N=미사용.';
COMMENT ON COLUMN mp_code_detail.group_code IS '소속 공통코드 그룹. MP_CODE_MASTER.GROUP_CODE 참조이며 상세 코드와 복합 기본키를 구성한다.';
COMMENT ON COLUMN mp_code_detail.sort_order IS '그룹 내 상세 코드 표시 순서. 오름차순이며 동률이면 DETAIL_CODE 순서로 표시한다.';
COMMENT ON COLUMN mp_code_detail.updated_at IS '최종 수정 일시. 저장 서비스가 CURRENT_TIMESTAMP로 갱신한다.';
COMMENT ON COLUMN mp_code_detail.updated_by IS '최종 수정 시스템 관리자 아이디.';
COMMENT ON COLUMN mp_code_detail.version_no IS '상세 코드 동시 수정 방지 버전. 수정 시 일치 여부를 검사하고 1 증가한다.';
CREATE TABLE mp_code_master (
  group_code varchar(40) NOT NULL,
  group_name varchar(100) NOT NULL,
  description varchar(500),
  enabled_yn char(1) DEFAULT 'Y' NOT NULL,
  version_no numeric(10,0) DEFAULT 0 NOT NULL,
  attr_name01 varchar(60),
  attr_name02 varchar(60),
  attr_name03 varchar(60),
  attr_name04 varchar(60),
  attr_name05 varchar(60),
  attr_name06 varchar(60),
  attr_name07 varchar(60),
  attr_name08 varchar(60),
  attr_name09 varchar(60),
  attr_name10 varchar(60),
  created_by varchar(40),
  created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_by varchar(40),
  updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  CONSTRAINT ck_mp_code_master_use CHECK(ENABLED_YN IN ('Y','N')),
  CONSTRAINT pk_mp_code_master PRIMARY KEY(group_code)
);
COMMENT ON TABLE mp_code_master IS '공통코드 master. 코드 그룹과 관리항목 10개의 표시 이름을 정의하며 상세 값은 MP_CODE_DETAIL에 저장한다. 삭제 대신 사용 여부로 관리한다.';
COMMENT ON COLUMN mp_code_master.attr_name01 IS '관리항목 1의 표시 이름. 이 그룹의 상세 코드 입력 화면에서 ATTR01 필드 라벨로 사용하며 미입력 시 관리항목 1로 표시한다.';
COMMENT ON COLUMN mp_code_master.attr_name02 IS '관리항목 2의 표시 이름. 이 그룹의 상세 코드 입력 화면에서 ATTR02 필드 라벨로 사용하며 미입력 시 관리항목 2로 표시한다.';
COMMENT ON COLUMN mp_code_master.attr_name03 IS '관리항목 3의 표시 이름. 이 그룹의 상세 코드 입력 화면에서 ATTR03 필드 라벨로 사용하며 미입력 시 관리항목 3로 표시한다.';
COMMENT ON COLUMN mp_code_master.attr_name04 IS '관리항목 4의 표시 이름. 이 그룹의 상세 코드 입력 화면에서 ATTR04 필드 라벨로 사용하며 미입력 시 관리항목 4로 표시한다.';
COMMENT ON COLUMN mp_code_master.attr_name05 IS '관리항목 5의 표시 이름. 이 그룹의 상세 코드 입력 화면에서 ATTR05 필드 라벨로 사용하며 미입력 시 관리항목 5로 표시한다.';
COMMENT ON COLUMN mp_code_master.attr_name06 IS '관리항목 6의 표시 이름. 이 그룹의 상세 코드 입력 화면에서 ATTR06 필드 라벨로 사용하며 미입력 시 관리항목 6로 표시한다.';
COMMENT ON COLUMN mp_code_master.attr_name07 IS '관리항목 7의 표시 이름. 이 그룹의 상세 코드 입력 화면에서 ATTR07 필드 라벨로 사용하며 미입력 시 관리항목 7로 표시한다.';
COMMENT ON COLUMN mp_code_master.attr_name08 IS '관리항목 8의 표시 이름. 이 그룹의 상세 코드 입력 화면에서 ATTR08 필드 라벨로 사용하며 미입력 시 관리항목 8로 표시한다.';
COMMENT ON COLUMN mp_code_master.attr_name09 IS '관리항목 9의 표시 이름. 이 그룹의 상세 코드 입력 화면에서 ATTR09 필드 라벨로 사용하며 미입력 시 관리항목 9로 표시한다.';
COMMENT ON COLUMN mp_code_master.attr_name10 IS '관리항목 10의 표시 이름. 이 그룹의 상세 코드 입력 화면에서 ATTR10 필드 라벨로 사용하며 미입력 시 관리항목 10로 표시한다.';
COMMENT ON COLUMN mp_code_master.created_at IS '최초 등록 일시. CURRENT_TIMESTAMP를 기본 저장한다.';
COMMENT ON COLUMN mp_code_master.created_by IS '최초 등록 시스템 관리자 아이디.';
COMMENT ON COLUMN mp_code_master.description IS '그룹 용도와 사용 기준 설명. 최대 500자.';
COMMENT ON COLUMN mp_code_master.enabled_yn IS '그룹 사용 여부. Y=사용, N=미사용. 미사용 그룹의 상세 코드는 일반 업무에서 사용하지 않는다.';
COMMENT ON COLUMN mp_code_master.group_code IS '공통코드 그룹의 영문 대문자·숫자·밑줄 식별자. 최대 40바이트이며 기본키이고 등록 후 변경하지 않는다.';
COMMENT ON COLUMN mp_code_master.group_name IS '공통코드 그룹 표시명. 최대 100자.';
COMMENT ON COLUMN mp_code_master.updated_at IS '최종 수정 일시. 저장 서비스가 CURRENT_TIMESTAMP로 갱신한다.';
COMMENT ON COLUMN mp_code_master.updated_by IS '최종 수정 시스템 관리자 아이디.';
COMMENT ON COLUMN mp_code_master.version_no IS '그룹 동시 수정 방지 버전. 수정 시 조회 버전과 일치해야 하며 1 증가한다.';
CREATE TABLE mp_file (
  file_no numeric NOT NULL,
  bno numeric NOT NULL,
  org_file_name varchar(260) NOT NULL,
  stored_file_name varchar(36) NOT NULL,
  file_size numeric,
  regdate timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  del_gb varchar(1) DEFAULT 'N' NOT NULL,
  CONSTRAINT sys_c0011165 PRIMARY KEY(file_no)
);
COMMENT ON TABLE mp_file IS '메모 첨부파일 메타데이터 저장소. 실제 파일 바이트는 애플리케이션 파일 저장소에 두고 원본 파일명·저장 파일명·크기·논리 삭제 여부를 관리한다.';
COMMENT ON COLUMN mp_file.bno IS '첨부파일이 속한 메모 번호. 애플리케이션에서 MP_BOARD.BNO와 연결해 사용하나 기존 스키마에는 외래키가 없으며 이번 작업에서도 기존 제약 구조는 변경하지 않는다.';
COMMENT ON COLUMN mp_file.del_gb IS '첨부파일 논리 삭제 여부. N=활성 첨부, Y=메모 수정 시 첨부 제외 처리. 기존 목록 조회는 N만 표시하며 Y 변경은 실제 디스크 파일 삭제를 의미하지 않는다.';
COMMENT ON COLUMN mp_file.file_no IS '첨부파일 고유 번호이자 기본키. SEQ_MP_FILE_NO.NEXTVAL로 생성하며 다운로드 및 첨부 제외 처리의 식별자로 사용한다.';
COMMENT ON COLUMN mp_file.file_size IS '업로드 파일 크기. DB 원본 단위는 바이트이며 기존 목록 매퍼는 FILE_SIZE/1024를 소수 첫째 자리로 반올림하여 KB 단위로 표시한다.';
COMMENT ON COLUMN mp_file.org_file_name IS '사용자가 업로드한 원본 파일명. 첨부 목록 표시 및 다운로드 응답의 파일명으로 사용하며 실제 서버 저장 경로와 구분한다.';
COMMENT ON COLUMN mp_file.regdate IS '첨부파일 메타데이터 등록 일시. 필수 PostgreSQL TIMESTAMP 값이며 기존 테이블의 기본값을 사용한다.';
COMMENT ON COLUMN mp_file.stored_file_name IS '서버 파일 저장소에서 실제 파일을 찾는 저장 파일명. 기존 파일 업로드 유틸리티가 생성한 식별 파일명을 저장하며 원본 파일명과 분리해 중복 충돌을 피한다.';
CREATE TABLE mp_hh_account (
  account_id numeric(19,0) NOT NULL,
  userid varchar(40) NOT NULL,
  account_name varchar(80) NOT NULL,
  account_type varchar(10) DEFAULT 'BANK' NOT NULL,
  opening_balance numeric(12,0) DEFAULT 0 NOT NULL,
  enabled_yn char(1) DEFAULT 'Y' NOT NULL,
  version_no numeric(10,0) DEFAULT 0 NOT NULL,
  created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  CONSTRAINT ck_hh_acct_type CHECK(ACCOUNT_TYPE IN ('CASH','BANK','CARD','OTHER')),
  CONSTRAINT ck_hh_acct_use CHECK(ENABLED_YN IN ('Y','N')),
  CONSTRAINT pk_hh_account PRIMARY KEY(account_id),
  CONSTRAINT uq_hh_acct_name UNIQUE(userid,account_name),
  CONSTRAINT uq_hh_acct_owner UNIQUE(userid,account_id)
);
COMMENT ON TABLE mp_hh_account IS '사용자별 가계부 계좌·현금·카드. 초기 잔액과 실제 거래 합계로 현재 잔액을 계산한다.';
COMMENT ON COLUMN mp_hh_account.account_id IS '계좌 식별번호. MP_HH_ACCOUNT_SEQ에서 발급한다.';
COMMENT ON COLUMN mp_hh_account.account_name IS '화면에 표시할 계좌·현금·카드의 이름. 사용자 내 중복 불가.';
COMMENT ON COLUMN mp_hh_account.account_type IS '계좌 유형: CASH 현금, BANK 은행, CARD 카드, OTHER 기타.';
COMMENT ON COLUMN mp_hh_account.created_at IS '최초 등록 시각. DB 서버 시간 기준.';
COMMENT ON COLUMN mp_hh_account.enabled_yn IS '사용 여부 Y 사용, N 신규 거래 선택 중지. 과거 거래는 유지한다.';
COMMENT ON COLUMN mp_hh_account.opening_balance IS '거래 기록 시작 전 원화 잔액. 카드 미결제액 등 부채는 음수로 입력한다.';
COMMENT ON COLUMN mp_hh_account.updated_at IS '최종 수정 시각. DB 서버 시간 기준.';
COMMENT ON COLUMN mp_hh_account.userid IS '계좌 소유 회원 아이디. 다른 회원의 계좌와 분리한다.';
COMMENT ON COLUMN mp_hh_account.version_no IS '낙관적 잠금 버전. 수정할 때 1 증가하며 이전 버전 저장은 거부한다.';
CREATE TABLE mp_hh_budget (
  budget_id numeric(19,0) NOT NULL,
  userid varchar(40) NOT NULL,
  budget_month varchar(7) NOT NULL,
  category_id numeric(19,0) NOT NULL,
  amount numeric(12,0) NOT NULL,
  version_no numeric(10,0) DEFAULT 0 NOT NULL,
  created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  CONSTRAINT ck_hh_budget_amount CHECK(AMOUNT>0),
  CONSTRAINT ck_hh_budget_month CHECK((BUDGET_MONTH ~ '^[0-9]{4}-(0[1-9]|1[0-2])$')),
  CONSTRAINT pk_hh_budget PRIMARY KEY(budget_id),
  CONSTRAINT uq_hh_budget UNIQUE(userid,budget_month,category_id)
);
COMMENT ON TABLE mp_hh_budget IS '사용자별 월·지출분류 예산. 원장 지출을 집계하여 예산 대비 실적을 조회한다.';
COMMENT ON COLUMN mp_hh_budget.amount IS '해당 월·분류의 원 단위 양의 지출 예산 금액.';
COMMENT ON COLUMN mp_hh_budget.budget_id IS '예산 식별번호. MP_HH_BUDGET_SEQ에서 발급한다.';
COMMENT ON COLUMN mp_hh_budget.budget_month IS '예산 적용 월. YYYY-MM 형식, 사용자·월·분류별 하나만 등록.';
COMMENT ON COLUMN mp_hh_budget.category_id IS '예산을 설정할 지출 분류. 수입 분류에는 등록할 수 없다.';
COMMENT ON COLUMN mp_hh_budget.created_at IS '최초 등록 시각. DB 서버 시간 기준.';
COMMENT ON COLUMN mp_hh_budget.updated_at IS '최종 수정 시각. DB 서버 시간 기준.';
COMMENT ON COLUMN mp_hh_budget.userid IS '예산 소유 회원 아이디. 지출 분류 소유자와 일치한다.';
COMMENT ON COLUMN mp_hh_budget.version_no IS '낙관적 잠금 버전. 수정할 때 1 증가하며 이전 버전 저장은 거부한다.';
CREATE TABLE mp_hh_category (
  category_id numeric(19,0) NOT NULL,
  userid varchar(40) NOT NULL,
  entry_type varchar(8) NOT NULL,
  category_name varchar(80) NOT NULL,
  sort_order numeric(5,0) DEFAULT 10 NOT NULL,
  enabled_yn char(1) DEFAULT 'Y' NOT NULL,
  version_no numeric(10,0) DEFAULT 0 NOT NULL,
  created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  CONSTRAINT ck_hh_cat_sort CHECK(SORT_ORDER BETWEEN 0 AND 99999),
  CONSTRAINT ck_hh_cat_type CHECK(ENTRY_TYPE IN ('INCOME','EXPENSE')),
  CONSTRAINT ck_hh_cat_use CHECK(ENABLED_YN IN ('Y','N')),
  CONSTRAINT pk_hh_category PRIMARY KEY(category_id),
  CONSTRAINT uq_hh_cat_name UNIQUE(userid,entry_type,category_name),
  CONSTRAINT uq_hh_cat_owner UNIQUE(userid,category_id)
);
COMMENT ON TABLE mp_hh_category IS '사용자별 수입·지출 분류. 미사용 전환 시 기존 거래와 예산은 보존한다.';
COMMENT ON COLUMN mp_hh_category.category_id IS '분류 식별번호. MP_HH_CATEGORY_SEQ에서 발급한다.';
COMMENT ON COLUMN mp_hh_category.category_name IS '급여·식비 등 분류명. 동일 사용자·유형 내 중복 불가.';
COMMENT ON COLUMN mp_hh_category.created_at IS '최초 등록 시각. DB 서버 시간 기준.';
COMMENT ON COLUMN mp_hh_category.enabled_yn IS 'Y 사용, N 신규 거래 및 예산에서 선택 중지.';
COMMENT ON COLUMN mp_hh_category.entry_type IS '분류 적용 유형: INCOME 수입 또는 EXPENSE 지출. 계좌이체에는 분류를 사용하지 않는다.';
COMMENT ON COLUMN mp_hh_category.sort_order IS '분류 선택 목록의 오름차순 표시 순서. 0~99999.';
COMMENT ON COLUMN mp_hh_category.updated_at IS '최종 수정 시각. DB 서버 시간 기준.';
COMMENT ON COLUMN mp_hh_category.userid IS '분류 소유 회원 아이디. 거래와 같은 소유자여야 한다.';
COMMENT ON COLUMN mp_hh_category.version_no IS '낙관적 잠금 버전. 수정할 때 1 증가하며 이전 버전 저장은 거부한다.';
CREATE TABLE mp_hh_entry (
  entry_id numeric(19,0) NOT NULL,
  userid varchar(40) NOT NULL,
  entry_date timestamp without time zone NOT NULL,
  entry_type varchar(8) NOT NULL,
  account_id numeric(19,0) NOT NULL,
  to_account_id numeric(19,0),
  category_id numeric(19,0),
  amount numeric(12,0) NOT NULL,
  memo varchar(500),
  version_no numeric(10,0) DEFAULT 0 NOT NULL,
  created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  CONSTRAINT ck_hh_entry_amount CHECK(AMOUNT>0),
  CONSTRAINT ck_hh_entry_ref CHECK((ENTRY_TYPE='TRANSFER' AND TO_ACCOUNT_ID IS NOT NULL AND ACCOUNT_ID<>TO_ACCOUNT_ID AND CATEGORY_ID IS NULL) OR (ENTRY_TYPE IN ('INCOME','EXPENSE') AND TO_ACCOUNT_ID IS NULL AND CATEGORY_ID IS NOT NULL)),
  CONSTRAINT ck_hh_entry_type CHECK(ENTRY_TYPE IN ('INCOME','EXPENSE','TRANSFER')),
  CONSTRAINT pk_hh_entry PRIMARY KEY(entry_id)
);
COMMENT ON TABLE mp_hh_entry IS '사용자별 원화 수입·지출·계좌이체 원장. 계좌이체는 결산 수입·지출에서 제외한다.';
COMMENT ON COLUMN mp_hh_entry.account_id IS '수입 시 입금 계좌, 지출 및 이체 시 출금 계좌.';
COMMENT ON COLUMN mp_hh_entry.amount IS '원 단위 양의 거래 금액. 방향은 거래 유형과 계좌로 결정한다.';
COMMENT ON COLUMN mp_hh_entry.category_id IS '수입·지출 분류 식별번호. 계좌이체 시 NULL.';
COMMENT ON COLUMN mp_hh_entry.created_at IS '최초 등록 시각. DB 서버 시간 기준.';
COMMENT ON COLUMN mp_hh_entry.entry_date IS '거래 발생일. 일자 기준으로 월별 결산과 예산 실적을 집계한다.';
COMMENT ON COLUMN mp_hh_entry.entry_id IS '거래 식별번호. MP_HH_ENTRY_SEQ에서 발급한다.';
COMMENT ON COLUMN mp_hh_entry.entry_type IS 'INCOME 수입, EXPENSE 지출, TRANSFER 계좌이체.';
COMMENT ON COLUMN mp_hh_entry.memo IS '거래처·사용 목적 등 사용자가 입력하는 거래 메모.';
COMMENT ON COLUMN mp_hh_entry.to_account_id IS '계좌이체의 입금 계좌. 출금 계좌와 달라야 하며 수입·지출 시 NULL.';
COMMENT ON COLUMN mp_hh_entry.updated_at IS '최종 수정 시각. DB 서버 시간 기준.';
COMMENT ON COLUMN mp_hh_entry.userid IS '거래 소유 회원 아이디. 계좌·입금계좌·분류의 소유자와 일치한다.';
COMMENT ON COLUMN mp_hh_entry.version_no IS '낙관적 잠금 버전. 수정할 때 1 증가하며 이전 버전 저장은 거부한다.';
CREATE TABLE mp_member (
  userid varchar(40) NOT NULL,
  userpass varchar(100) NOT NULL,
  username varchar(40) NOT NULL,
  regdate timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT sys_c0011169 PRIMARY KEY(userid)
);
COMMENT ON TABLE mp_member IS 'Spring-Board 로그인 회원 원장. 로그인 아이디, 비밀번호 해시, 표시 이름과 가입 일시를 저장하며 메모장 및 코드악보 관리자 지정의 회원 기준으로 사용한다.';
COMMENT ON COLUMN mp_member.regdate IS '회원 가입 일시. PostgreSQL TIMESTAMP 형식이며 테이블의 기존 기본값과 가입 로직에 따라 입력된다.';
COMMENT ON COLUMN mp_member.userid IS '회원 로그인 아이디이자 기본키. 현재 가입 화면은 영문·숫자·밑줄 4~20자로 검증한다. 코드악보 관리자 지정 및 등록·수정자 참조에 사용한다.';
COMMENT ON COLUMN mp_member.username IS '화면에 표시할 회원 이름. 현재 가입 화면은 공백 제거 후 필수 입력 및 최대 30자를 검증하며 회원정보 수정 대상으로 사용한다.';
COMMENT ON COLUMN mp_member.userpass IS '로그인 비밀번호의 BCrypt 단방향 해시 문자열. 현재 회원가입·비밀번호 변경 로직은 원문 대신 BCrypt 인코딩 결과를 저장하며 로그인 시 matches로 검증한다. 원문 비밀번호를 저장하거나 출력하지 않는다.';
CREATE TABLE mp_menu (
  menu_id numeric(19,0) NOT NULL,
  parent_id numeric(19,0),
  parent_depth numeric(1,0),
  menu_depth numeric(1,0) NOT NULL,
  menu_code varchar(50) NOT NULL,
  menu_name varchar(60) NOT NULL,
  menu_type varchar(5) NOT NULL,
  menu_url varchar(300),
  sort_order numeric(5,0) DEFAULT 0 NOT NULL,
  enabled_yn char(1) DEFAULT 'Y' NOT NULL,
  access_role varchar(12) DEFAULT 'MEMBER' NOT NULL,
  description varchar(1000),
  created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  version_no numeric(10,0) DEFAULT 0 NOT NULL,
  CONSTRAINT ck_mp_menu_depth CHECK(MENU_DEPTH BETWEEN 1 AND 3),
  CONSTRAINT ck_mp_menu_enabled CHECK(ENABLED_YN IN ('Y','N')),
  CONSTRAINT ck_mp_menu_name CHECK(TRIM(MENU_NAME) IS NOT NULL),
  CONSTRAINT ck_mp_menu_parent CHECK((MENU_DEPTH=1 AND PARENT_ID IS NULL AND PARENT_DEPTH IS NULL) OR (MENU_DEPTH IN (2,3) AND PARENT_ID IS NOT NULL AND PARENT_DEPTH IS NOT NULL AND PARENT_DEPTH=MENU_DEPTH-1)),
  CONSTRAINT ck_mp_menu_role CHECK(ACCESS_ROLE IN ('MEMBER','CHORD_ADMIN','SYSTEM_ADMIN')),
  CONSTRAINT ck_mp_menu_type CHECK(MENU_TYPE IN ('GROUP','PAGE')),
  CONSTRAINT ck_mp_menu_url CHECK((MENU_TYPE='GROUP' AND MENU_URL IS NULL) OR (MENU_TYPE='PAGE' AND MENU_URL IS NOT NULL AND SUBSTR(MENU_URL,1,1)='/')),
  CONSTRAINT pk_mp_menu PRIMARY KEY(menu_id),
  CONSTRAINT uk_mp_menu_code UNIQUE(menu_code),
  CONSTRAINT uk_mp_menu_depth UNIQUE(menu_id,menu_depth)
);
COMMENT ON TABLE mp_menu IS '로그인 사용자의 좌측 서비스 메뉴 원장. 최대 3단계의 상하위 구조, 메뉴 표시명, 내부 이동 URL, 정렬 순서, 사용 여부와 권한을 DB에서 조회해 화면에 반영한다. 하위 메뉴는 부모의 깊이와 결합 외래키로 연결하여 4단계 등록과 순환 참조를 방지한다.';
COMMENT ON COLUMN mp_menu.access_role IS '기본 접근 구분. MEMBER=로그인 회원, CHORD_ADMIN=기존 악보 관리자, SYSTEM_ADMIN=시스템 관리자 전용이다. 사용자별 메뉴 재정의가 기본값보다 우선하지만 시스템 관리자 전용 메뉴는 일반 사용자에게 부여할 수 없다.';
COMMENT ON COLUMN mp_menu.created_at IS '메뉴 최초 등록 일시. Oracle 서버 현지 시각의 DATE이며 INSERT 시 CURRENT_TIMESTAMP가 기본 적용된다.';
COMMENT ON COLUMN mp_menu.description IS '메뉴가 담당할 업무 범위 설명. 최대 1000자로 저장하며 신규 주식·일정·가계부 메뉴의 연결 화면에서 구현 예정 업무를 안내한다.';
COMMENT ON COLUMN mp_menu.enabled_yn IS '메뉴 사용 여부. Y=사용, N=숨김이며 기본값 Y이다. 부모가 숨김이거나 권한이 없으면 그 하위 메뉴도 화면과 메뉴 연결 화면에서 노출하지 않는다.';
COMMENT ON COLUMN mp_menu.menu_code IS '메뉴의 변경되지 않는 업무 식별 코드. 영문 대문자와 밑줄 등으로 구성하는 고유 값이며 초기 메뉴 중복 등록 방지와 업무별 식별에 사용한다.';
COMMENT ON COLUMN mp_menu.menu_depth IS '현재 메뉴의 단계. 1=최상위, 2=하위, 3=최하위이며 4단계 이상은 CHECK 제약으로 등록할 수 없다. 부모 단계와의 관계를 DB에서 함께 검증한다.';
COMMENT ON COLUMN mp_menu.menu_id IS '메뉴 고유 식별번호이자 기본키. 최초 구성 데이터는 1000 미만의 고정 번호를 쓰며 추가 메뉴는 MP_MENU_SEQ.NEXTVAL을 사용한다.';
COMMENT ON COLUMN mp_menu.menu_name IS '사용자에게 표시할 메뉴 이름. 최대 60자이며 공백만 입력할 수 없다. 좌측 메뉴와 DB 연결 화면의 제목·탭 이름에 사용한다.';
COMMENT ON COLUMN mp_menu.menu_type IS '메뉴 유형. GROUP=하위 메뉴를 묶는 펼침 그룹, PAGE=클릭 시 본문 탭으로 여는 화면이다. GROUP은 이동 URL을 가지지 않는다.';
COMMENT ON COLUMN mp_menu.menu_url IS 'PAGE 메뉴가 여는 애플리케이션 내부 경로. 컨텍스트 경로를 제외한 /board/list, /chords, /workspace/menu/22 등의 절대 경로이며 외부 URL은 서비스에서 차단한다. GROUP은 NULL이다.';
COMMENT ON COLUMN mp_menu.parent_depth IS '직속 상위 메뉴의 단계. 최상위는 NULL이며 나머지는 MENU_DEPTH-1이어야 한다. PARENT_ID와 결합하여 상위 메뉴의 실제 단계와 일치하도록 검증한다.';
COMMENT ON COLUMN mp_menu.parent_id IS '직속 상위 메뉴의 MENU_ID. 최상위 메뉴는 NULL이며 2·3단계 메뉴는 반드시 존재하는 상위 메뉴를 참조한다. 부모 메뉴 삭제는 하위 메뉴가 있으면 외래키로 제한된다.';
COMMENT ON COLUMN mp_menu.sort_order IS '같은 부모 아래에서 표시할 오름차순 정렬 번호. 같은 값이면 MENU_ID 오름차순으로 표시한다. 기본값 0이다.';
COMMENT ON COLUMN mp_menu.updated_at IS '메뉴 최종 수정 일시. 최초 값은 CURRENT_TIMESTAMP이고 메뉴 정보 수정 SQL에서 명시적으로 갱신해야 한다.';
COMMENT ON COLUMN mp_menu.version_no IS '메뉴 동시 수정 방지 버전. 조회한 버전과 일치할 때만 수정하고 1 증가한다.';
CREATE TABLE mp_reply (
  bno numeric NOT NULL,
  rno numeric NOT NULL,
  content varchar(1000) NOT NULL,
  writer varchar(50) NOT NULL,
  regdate timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT sys_c0011174 PRIMARY KEY(bno,rno)
);
COMMENT ON TABLE mp_reply IS '메모에 작성한 댓글 저장 테이블. MP_BOARD의 메모 번호를 외래키로 참조하며 댓글 내용·작성자·등록 일시를 관리한다.';
COMMENT ON COLUMN mp_reply.bno IS '댓글이 속한 메모 번호. 기존 MP_REPLY_BNO 외래키를 통해 MP_BOARD.BNO를 참조하며 해당 메모의 댓글 목록 조회에 사용한다.';
COMMENT ON COLUMN mp_reply.content IS '댓글 본문 필수 값. 기존 VARCHAR(1000) 컬럼에 저장하며 댓글 목록·상세·수정 화면에서 사용한다.';
COMMENT ON COLUMN mp_reply.regdate IS '댓글 최초 작성 일시. PostgreSQL TIMESTAMP 형식으로 저장되며 기존 테이블 기본값을 사용한다.';
COMMENT ON COLUMN mp_reply.rno IS '댓글 고유 번호이자 기본키. MP_REPLY_SEQ.NEXTVAL로 생성하며 댓글 수정·삭제 대상 식별에 사용한다.';
COMMENT ON COLUMN mp_reply.writer IS '댓글 작성자로 기록한 회원 아이디 또는 작성자 문자열. 기존 스키마에서는 MP_MEMBER 외래키 없이 저장되며 작성자 표시에 사용한다.';
CREATE TABLE mp_sc_event (
  event_id numeric(19,0) NOT NULL,
  userid varchar(40) NOT NULL,
  title varchar(120) NOT NULL,
  start_at timestamp without time zone NOT NULL,
  end_at timestamp without time zone NOT NULL,
  all_day_yn char(1) DEFAULT 'N' NOT NULL,
  location varchar(200),
  description varchar(2000),
  color varchar(7) DEFAULT '#187d70' NOT NULL,
  repeat_kind varchar(8) DEFAULT 'NONE' NOT NULL,
  repeat_interval numeric(2,0) DEFAULT 1 NOT NULL,
  week_days varchar(13),
  repeat_until timestamp without time zone,
  version_no numeric(10,0) DEFAULT 0 NOT NULL,
  created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  CONSTRAINT ck_sc_event_all CHECK(ALL_DAY_YN IN ('Y','N')),
  CONSTRAINT ck_sc_event_color CHECK((COLOR ~ '^#[0-9A-Fa-f]{6}$')),
  CONSTRAINT ck_sc_event_duration CHECK(END_AT>START_AT AND END_AT - START_AT <= INTERVAL '31 days'),
  CONSTRAINT ck_sc_event_interval CHECK(REPEAT_INTERVAL BETWEEN 1 AND 30),
  CONSTRAINT ck_sc_event_kind CHECK(REPEAT_KIND IN ('NONE','DAILY','WEEKLY','MONTHLY')),
  CONSTRAINT ck_sc_event_midnight CHECK(ALL_DAY_YN='N' OR (START_AT=date_trunc('day',START_AT) AND END_AT=date_trunc('day',END_AT))),
  CONSTRAINT ck_sc_event_until CHECK(REPEAT_UNTIL IS NULL OR REPEAT_UNTIL>=date_trunc('day',START_AT)),
  CONSTRAINT pk_sc_event PRIMARY KEY(event_id),
  CONSTRAINT uq_sc_event_owner UNIQUE(userid,event_id)
);
COMMENT ON TABLE mp_sc_event IS '사용자별 단일·반복 일정 원본. Asia/Seoul 현지 시각, 종료 시각은 미포함으로 저장한다.';
COMMENT ON COLUMN mp_sc_event.all_day_yn IS '종일 여부. Y 종일, N 시간 지정. 종일 시작·종료는 자정이어야 한다.';
COMMENT ON COLUMN mp_sc_event.color IS '달력 색상. #RRGGBB 형식.';
COMMENT ON COLUMN mp_sc_event.created_at IS 'DB 서버 기준 최초 등록 시각.';
COMMENT ON COLUMN mp_sc_event.description IS '일정 상세 내용. 화면에는 HTML이 아닌 일반 텍스트로 표시.';
COMMENT ON COLUMN mp_sc_event.end_at IS '첫 종료 시각. 미포함 경계이며 종일은 마지막 날짜의 다음날 00:00.';
COMMENT ON COLUMN mp_sc_event.event_id IS '일정 식별번호. MP_SC_EVENT_SEQ에서 발급한다.';
COMMENT ON COLUMN mp_sc_event.location IS '장소 또는 접속 위치에 대한 사용자 메모.';
COMMENT ON COLUMN mp_sc_event.repeat_interval IS '반복 간격 1~30. 주기별 일·주·월 단위.';
COMMENT ON COLUMN mp_sc_event.repeat_kind IS 'NONE 단일, DAILY 매일, WEEKLY 매주, MONTHLY 매월.';
COMMENT ON COLUMN mp_sc_event.repeat_until IS '반복 발생 시작일의 마지막 날짜(포함). NULL이면 종료일 없음. 지정 시 시작일 기준 5년 이내.';
COMMENT ON COLUMN mp_sc_event.start_at IS '반복 기준 첫 시작 시각. Asia/Seoul 현지 시각, 종일은 00:00.';
COMMENT ON COLUMN mp_sc_event.title IS '달력·목록에 표시하는 일정 제목.';
COMMENT ON COLUMN mp_sc_event.updated_at IS 'DB 서버 기준 최종 수정 시각.';
COMMENT ON COLUMN mp_sc_event.userid IS '일정 소유 회원 아이디. 모든 조회·수정·삭제는 소유자로 제한한다.';
COMMENT ON COLUMN mp_sc_event.version_no IS '낙관적 잠금 버전. 저장 시 증가하며 이전 버전 수정·삭제는 거부한다.';
COMMENT ON COLUMN mp_sc_event.week_days IS '주 반복 요일. ISO 월요일1~일요일7을 쉼표로 구분. 예: 1,3,5.';
CREATE TABLE mp_sc_exception (
  userid varchar(40) NOT NULL,
  event_id numeric(19,0) NOT NULL,
  occurrence_date timestamp without time zone NOT NULL,
  created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  CONSTRAINT ck_sc_ex_date CHECK(OCCURRENCE_DATE=date_trunc('day',OCCURRENCE_DATE)),
  CONSTRAINT pk_sc_exception PRIMARY KEY(userid,event_id,occurrence_date)
);
COMMENT ON TABLE mp_sc_exception IS '반복일정의 특정 발생 날짜 취소 목록. 원본 일정 전체 삭제는 서비스에서 예외를 먼저 삭제한다.';
COMMENT ON COLUMN mp_sc_exception.created_at IS '이 날짜를 취소 처리한 DB 서버 시각.';
COMMENT ON COLUMN mp_sc_exception.event_id IS '취소할 반복일정 원본 식별번호.';
COMMENT ON COLUMN mp_sc_exception.occurrence_date IS '취소할 발생 시작 날짜. 시간은 00:00, 날짜 단위로 한 번만 등록.';
COMMENT ON COLUMN mp_sc_exception.userid IS '반복일정 소유 회원. 원본 일정 소유자와 일치한다.';
CREATE TABLE mp_sc_task (
  task_id numeric(19,0) NOT NULL,
  userid varchar(40) NOT NULL,
  title varchar(120) NOT NULL,
  description varchar(2000),
  due_date timestamp without time zone,
  status varchar(10) DEFAULT 'TODO' NOT NULL,
  priority varchar(6) DEFAULT 'NORMAL' NOT NULL,
  completed_at timestamp without time zone,
  version_no numeric(10,0) DEFAULT 0 NOT NULL,
  created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  CONSTRAINT ck_sc_task_done CHECK((STATUS='DONE' AND COMPLETED_AT IS NOT NULL) OR (STATUS<>'DONE' AND COMPLETED_AT IS NULL)),
  CONSTRAINT ck_sc_task_priority CHECK(PRIORITY IN ('LOW','NORMAL','HIGH')),
  CONSTRAINT ck_sc_task_status CHECK(STATUS IN ('TODO','DOING','DONE','CANCELLED')),
  CONSTRAINT pk_sc_task PRIMARY KEY(task_id)
);
COMMENT ON TABLE mp_sc_task IS '사용자별 할 일. 상태·우선순위·마감일·완료시각을 관리한다.';
COMMENT ON COLUMN mp_sc_task.completed_at IS '완료 처리 시각. 완료 해제 시 NULL. 완료 상태로 다시 저장해도 최초 시각 유지.';
COMMENT ON COLUMN mp_sc_task.created_at IS 'DB 서버 기준 최초 등록 시각.';
COMMENT ON COLUMN mp_sc_task.description IS '진행 메모 및 상세 내용. 일반 텍스트.';
COMMENT ON COLUMN mp_sc_task.due_date IS '마감일. NULL이면 마감일 없음.';
COMMENT ON COLUMN mp_sc_task.priority IS 'LOW 낮음, NORMAL 보통, HIGH 높음.';
COMMENT ON COLUMN mp_sc_task.status IS 'TODO 예정, DOING 진행, DONE 완료, CANCELLED 취소.';
COMMENT ON COLUMN mp_sc_task.task_id IS '할 일 식별번호. MP_SC_TASK_SEQ에서 발급한다.';
COMMENT ON COLUMN mp_sc_task.title IS '할 일 제목.';
COMMENT ON COLUMN mp_sc_task.updated_at IS 'DB 서버 기준 최종 수정 시각.';
COMMENT ON COLUMN mp_sc_task.userid IS '할 일 소유 회원 아이디. 다른 회원은 조회·수정할 수 없다.';
COMMENT ON COLUMN mp_sc_task.version_no IS '낙관적 잠금 버전. 저장 시 증가하며 이전 버전 수정·삭제는 거부한다.';
CREATE TABLE mp_system_admin (
  userid varchar(40) NOT NULL,
  created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  CONSTRAINT pk_mp_system_admin PRIMARY KEY(userid)
);
COMMENT ON TABLE mp_system_admin IS '공통관리 시스템 관리자 목록. 지정된 회원만 메뉴·사용자별 권한·공통코드를 관리할 수 있으며 일반 메뉴 권한 부여로 이 관리자 권한을 획득할 수 없다.';
COMMENT ON COLUMN mp_system_admin.created_at IS '시스템 관리자 지정 일시. DB 서버 현지 시각의 CURRENT_TIMESTAMP를 기본 저장한다.';
COMMENT ON COLUMN mp_system_admin.userid IS '시스템 관리자로 지정된 기존 회원 아이디. MP_MEMBER 참조이며 회원 탈퇴 시 함께 삭제된다.';
CREATE TABLE mp_user_auth_state (
  userid varchar(40) NOT NULL,
  version_no numeric(10,0) DEFAULT 0 NOT NULL,
  updated_by varchar(40),
  updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  CONSTRAINT pk_mp_user_auth_state PRIMARY KEY(userid)
);
COMMENT ON TABLE mp_user_auth_state IS '사용자별 권한 일괄 저장의 버전과 최종 변경 정보. 대상 회원 행 잠금과 버전 비교로 다른 관리자 화면의 변경을 덮어쓰는 것을 방지한다.';
COMMENT ON COLUMN mp_user_auth_state.updated_at IS '권한 묶음의 최종 저장 일시.';
COMMENT ON COLUMN mp_user_auth_state.updated_by IS '권한 묶음을 마지막으로 저장한 시스템 관리자 아이디.';
COMMENT ON COLUMN mp_user_auth_state.userid IS '권한 상태의 대상 회원 아이디이자 기본키.';
COMMENT ON COLUMN mp_user_auth_state.version_no IS '메뉴·버튼 권한 묶음을 저장할 때 증가하는 버전. 조회 당시 버전과 불일치하면 저장을 거부한다.';
CREATE TABLE mp_user_button_auth (
  userid varchar(40) NOT NULL,
  button_code varchar(50) NOT NULL,
  allow_yn char(1) NOT NULL,
  updated_by varchar(40),
  updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  CONSTRAINT ck_mp_user_btn_allow CHECK(ALLOW_YN IN ('Y','N')),
  CONSTRAINT pk_mp_user_button_auth PRIMARY KEY(userid,button_code)
);
COMMENT ON TABLE mp_user_button_auth IS '사용자별 버튼 권한 재정의. 행이 없으면 기본 권한을 적용하고 Y는 허용, N은 거부한다. 버튼 허용은 해당 메뉴와 상위 메뉴의 권한까지 있을 때만 유효하다.';
COMMENT ON COLUMN mp_user_button_auth.allow_yn IS 'Y=명시적 허용, N=명시적 거부. 기본값 복원 시 해당 재정의 행을 삭제한다.';
COMMENT ON COLUMN mp_user_button_auth.button_code IS '권한을 재정의할 MP_BUTTON의 버튼 코드. 사용자 아이디와 함께 복합 기본키를 구성한다.';
COMMENT ON COLUMN mp_user_button_auth.updated_at IS '마지막 권한 변경 일시. 저장 서비스가 CURRENT_TIMESTAMP로 갱신한다.';
COMMENT ON COLUMN mp_user_button_auth.updated_by IS '마지막으로 권한을 변경한 시스템 관리자 아이디.';
COMMENT ON COLUMN mp_user_button_auth.userid IS '권한 적용 대상 MP_MEMBER.USERID. 다른 회원의 권한과 독립적으로 관리한다.';
CREATE TABLE mp_user_menu_auth (
  userid varchar(40) NOT NULL,
  menu_id numeric(19,0) NOT NULL,
  allow_yn char(1) NOT NULL,
  updated_by varchar(40),
  updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
  CONSTRAINT ck_mp_user_menu_allow CHECK(ALLOW_YN IN ('Y','N')),
  CONSTRAINT pk_mp_user_menu_auth PRIMARY KEY(userid,menu_id)
);
COMMENT ON TABLE mp_user_menu_auth IS '사용자별 메뉴 권한 재정의. 행이 없으면 기본 권한을 적용하고 Y는 허용, N은 거부한다. 버튼 허용은 해당 메뉴와 상위 메뉴의 권한까지 있을 때만 유효하다.';
COMMENT ON COLUMN mp_user_menu_auth.allow_yn IS 'Y=명시적 허용, N=명시적 거부. 기본값 복원 시 해당 재정의 행을 삭제한다.';
COMMENT ON COLUMN mp_user_menu_auth.menu_id IS '권한을 재정의할 MP_MENU의 메뉴 번호. 사용자 아이디와 함께 복합 기본키를 구성한다.';
COMMENT ON COLUMN mp_user_menu_auth.updated_at IS '마지막 권한 변경 일시. 저장 서비스가 CURRENT_TIMESTAMP로 갱신한다.';
COMMENT ON COLUMN mp_user_menu_auth.updated_by IS '마지막으로 권한을 변경한 시스템 관리자 아이디.';
COMMENT ON COLUMN mp_user_menu_auth.userid IS '권한 적용 대상 MP_MEMBER.USERID. 다른 회원의 권한과 독립적으로 관리한다.';
CREATE SEQUENCE mp_board_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE mp_chord_sheet_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE mp_hh_account_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE mp_hh_budget_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE mp_hh_category_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE mp_hh_entry_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE mp_menu_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE mp_reply_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE mp_sc_event_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE mp_sc_task_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_mp_file_no START WITH 1 INCREMENT BY 1;
CREATE INDEX ix_hh_entry_acct ON mp_hh_entry(userid,account_id);
CREATE INDEX ix_hh_entry_cat ON mp_hh_entry(userid,category_id);
CREATE INDEX ix_hh_entry_month ON mp_hh_entry(userid,entry_date,entry_type);
CREATE INDEX ix_hh_entry_to ON mp_hh_entry(userid,to_account_id);
CREATE INDEX ix_mp_button_menu ON mp_button(menu_id,sort_order);
CREATE INDEX ix_mp_chord_sheet_artist ON mp_chord_sheet(artist);
CREATE INDEX ix_mp_chord_sheet_creator ON mp_chord_sheet(created_by);
CREATE INDEX ix_mp_chord_sheet_editor ON mp_chord_sheet(updated_by);
CREATE INDEX ix_mp_chord_sheet_title ON mp_chord_sheet(title);
CREATE INDEX ix_mp_code_detail_sort ON mp_code_detail(group_code,sort_order,detail_code);
CREATE INDEX ix_mp_menu_parent_sort ON mp_menu(parent_id,parent_depth,sort_order,menu_id);
CREATE INDEX ix_mp_user_btn_code ON mp_user_button_auth(button_code);
CREATE INDEX ix_mp_user_menu_menu ON mp_user_menu_auth(menu_id);
CREATE INDEX ix_sc_event_range ON mp_sc_event(userid,start_at,end_at);
CREATE INDEX ix_sc_task_due ON mp_sc_task(userid,status,due_date);
ALTER TABLE mp_button ADD CONSTRAINT fk_mp_button_menu FOREIGN KEY(menu_id) REFERENCES mp_menu(menu_id);
ALTER TABLE mp_chord_admin ADD CONSTRAINT fk_mp_chord_admin_member FOREIGN KEY(userid) REFERENCES mp_member(userid) ON DELETE CASCADE;
ALTER TABLE mp_chord_sheet ADD CONSTRAINT fk_mp_chord_sheet_creator FOREIGN KEY(created_by) REFERENCES mp_member(userid);
ALTER TABLE mp_chord_sheet ADD CONSTRAINT fk_mp_chord_sheet_editor FOREIGN KEY(updated_by) REFERENCES mp_member(userid);
ALTER TABLE mp_code_detail ADD CONSTRAINT fk_mp_code_detail_master FOREIGN KEY(group_code) REFERENCES mp_code_master(group_code);
ALTER TABLE mp_hh_account ADD CONSTRAINT fk_hh_acct_user FOREIGN KEY(userid) REFERENCES mp_member(userid);
ALTER TABLE mp_hh_budget ADD CONSTRAINT fk_hh_budget_cat FOREIGN KEY(userid,category_id) REFERENCES mp_hh_category(userid,category_id);
ALTER TABLE mp_hh_budget ADD CONSTRAINT fk_hh_budget_user FOREIGN KEY(userid) REFERENCES mp_member(userid);
ALTER TABLE mp_hh_category ADD CONSTRAINT fk_hh_cat_user FOREIGN KEY(userid) REFERENCES mp_member(userid);
ALTER TABLE mp_hh_entry ADD CONSTRAINT fk_hh_entry_acct FOREIGN KEY(userid,account_id) REFERENCES mp_hh_account(userid,account_id);
ALTER TABLE mp_hh_entry ADD CONSTRAINT fk_hh_entry_cat FOREIGN KEY(userid,category_id) REFERENCES mp_hh_category(userid,category_id);
ALTER TABLE mp_hh_entry ADD CONSTRAINT fk_hh_entry_to FOREIGN KEY(userid,to_account_id) REFERENCES mp_hh_account(userid,account_id);
ALTER TABLE mp_hh_entry ADD CONSTRAINT fk_hh_entry_user FOREIGN KEY(userid) REFERENCES mp_member(userid);
ALTER TABLE mp_menu ADD CONSTRAINT fk_mp_menu_parent FOREIGN KEY(parent_id,parent_depth) REFERENCES mp_menu(menu_id,menu_depth);
ALTER TABLE mp_reply ADD CONSTRAINT mp_reply_bno FOREIGN KEY(bno) REFERENCES mp_board(bno);
ALTER TABLE mp_sc_event ADD CONSTRAINT fk_sc_event_user FOREIGN KEY(userid) REFERENCES mp_member(userid);
ALTER TABLE mp_sc_exception ADD CONSTRAINT fk_sc_ex_event FOREIGN KEY(userid,event_id) REFERENCES mp_sc_event(userid,event_id);
ALTER TABLE mp_sc_task ADD CONSTRAINT fk_sc_task_user FOREIGN KEY(userid) REFERENCES mp_member(userid);
ALTER TABLE mp_system_admin ADD CONSTRAINT fk_mp_system_admin_member FOREIGN KEY(userid) REFERENCES mp_member(userid) ON DELETE CASCADE;
ALTER TABLE mp_user_auth_state ADD CONSTRAINT fk_mp_auth_state_member FOREIGN KEY(userid) REFERENCES mp_member(userid) ON DELETE CASCADE;
ALTER TABLE mp_user_button_auth ADD CONSTRAINT fk_mp_user_btn_button FOREIGN KEY(button_code) REFERENCES mp_button(button_code) ON DELETE CASCADE;
ALTER TABLE mp_user_button_auth ADD CONSTRAINT fk_mp_user_btn_member FOREIGN KEY(userid) REFERENCES mp_member(userid) ON DELETE CASCADE;
ALTER TABLE mp_user_menu_auth ADD CONSTRAINT fk_mp_user_menu_member FOREIGN KEY(userid) REFERENCES mp_member(userid) ON DELETE CASCADE;
ALTER TABLE mp_user_menu_auth ADD CONSTRAINT fk_mp_user_menu_menu FOREIGN KEY(menu_id) REFERENCES mp_menu(menu_id) ON DELETE CASCADE;
