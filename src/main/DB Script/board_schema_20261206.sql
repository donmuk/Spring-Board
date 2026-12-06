-- Spring-Board / BOARD schema / Oracle 11g compatible
-- Existing application tables and data are preserved. Run with the BOARD connection.
-- New objects are created only when absent by BoardSchemaTool. Existing comments are documented below.
-- Oracle DDL commits implicitly. Do not run with unrelated uncommitted work.

CREATE TABLE MP_CHORD_ADMIN (
    USERID VARCHAR2(40 BYTE) NOT NULL,
    GRANTED_AT DATE DEFAULT SYSDATE NOT NULL,
    CONSTRAINT PK_MP_CHORD_ADMIN PRIMARY KEY (USERID),
    CONSTRAINT FK_MP_CHORD_ADMIN_MEMBER FOREIGN KEY (USERID) REFERENCES MP_MEMBER(USERID) ON DELETE CASCADE
);

COMMENT ON TABLE MP_CHORD_ADMIN IS '코드악보 관리자 지정 목록. 기존 MP_MEMBER 회원 중 코드악보 등록·수정·공개 관리 대상으로 지정된 계정을 저장한다. 현재 화면 권한은 kodw 하드코딩이며 이 테이블을 조회하는 권한 연동은 별도 구현 대상이다.';
COMMENT ON COLUMN MP_CHORD_ADMIN.USERID IS '코드악보 관리자로 지정된 회원 아이디. MP_MEMBER.USERID 참조 및 기본키. 동일 회원은 한 번만 지정되며 회원 탈퇴 시 관리자 지정도 함께 삭제된다.';
COMMENT ON COLUMN MP_CHORD_ADMIN.GRANTED_AT IS '관리자 지정 일시. Oracle DB 서버의 현지 시각을 DATE로 저장하며 최초 등록 시 SYSDATE가 기본 적용된다.';

CREATE TABLE MP_CHORD_SHEET (
    SHEET_ID NUMBER(19,0) NOT NULL,
    TITLE VARCHAR2(100 CHAR) NOT NULL,
    ARTIST VARCHAR2(100 CHAR) NOT NULL,
    ORIGINAL_KEY VARCHAR2(2 BYTE) NOT NULL,
    KEY_MODE VARCHAR2(5 BYTE) DEFAULT 'MAJOR' NOT NULL,
    CHORD_CONTENT CLOB NOT NULL,
    SOURCE_NOTE VARCHAR2(300 CHAR),
    PUBLISH_YN CHAR(1 BYTE) DEFAULT 'N' NOT NULL,
    CREATED_BY VARCHAR2(40 BYTE),
    CREATED_AT DATE DEFAULT SYSDATE NOT NULL,
    UPDATED_BY VARCHAR2(40 BYTE),
    UPDATED_AT DATE DEFAULT SYSDATE NOT NULL,
    CONSTRAINT PK_MP_CHORD_SHEET PRIMARY KEY (SHEET_ID),
    CONSTRAINT CK_MP_CHORD_SHEET_ID CHECK (SHEET_ID > 0),
    CONSTRAINT CK_MP_CHORD_SHEET_TITLE CHECK (TRIM(TITLE) IS NOT NULL),
    CONSTRAINT CK_MP_CHORD_SHEET_ARTIST CHECK (TRIM(ARTIST) IS NOT NULL),
    CONSTRAINT CK_MP_CHORD_SHEET_KEY CHECK (ORIGINAL_KEY IN ('C','C#','Db','D','D#','Eb','E','F','F#','Gb','G','G#','Ab','A','A#','Bb','B')),
    CONSTRAINT CK_MP_CHORD_SHEET_MODE CHECK (KEY_MODE IN ('MAJOR','MINOR')),
    CONSTRAINT CK_MP_CHORD_SHEET_PUBLISH CHECK (PUBLISH_YN IN ('Y','N')),
    CONSTRAINT FK_MP_CHORD_SHEET_CREATOR FOREIGN KEY (CREATED_BY) REFERENCES MP_MEMBER(USERID) ON DELETE SET NULL,
    CONSTRAINT FK_MP_CHORD_SHEET_EDITOR FOREIGN KEY (UPDATED_BY) REFERENCES MP_MEMBER(USERID) ON DELETE SET NULL
);

CREATE SEQUENCE MP_CHORD_SHEET_SEQ START WITH 1 INCREMENT BY 1 MAXVALUE 9999999999999999999 NOCYCLE CACHE 20;
CREATE INDEX IX_MP_CHORD_SHEET_LIST ON MP_CHORD_SHEET(PUBLISH_YN, CREATED_AT DESC, SHEET_ID DESC);
CREATE INDEX IX_MP_CHORD_SHEET_TITLE ON MP_CHORD_SHEET(TITLE);
CREATE INDEX IX_MP_CHORD_SHEET_ARTIST ON MP_CHORD_SHEET(ARTIST);
CREATE INDEX IX_MP_CHORD_SHEET_CREATOR ON MP_CHORD_SHEET(CREATED_BY);
CREATE INDEX IX_MP_CHORD_SHEET_EDITOR ON MP_CHORD_SHEET(UPDATED_BY);

COMMENT ON TABLE MP_CHORD_SHEET IS '직접 작성하거나 이용 허락을 확보한 코드악보의 원본 저장소. 곡명·아티스트 검색, 원키 기준 코드악보 조회 및 화면의 키 변환에 사용할 원본을 보관한다. 현재 화면은 예시 기반이며 DB 저장·조회 연동은 별도 구현 대상이다.';
COMMENT ON COLUMN MP_CHORD_SHEET.SHEET_ID IS '코드악보 고유 식별번호. MP_CHORD_SHEET_SEQ.NEXTVAL로 발급하는 양의 정수 기본키이며 악보 상세 조회와 수정의 식별자로 사용한다.';
COMMENT ON COLUMN MP_CHORD_SHEET.TITLE IS '악보의 곡명. 관리자 등록 화면의 곡명 입력값으로 최대 100자이며 공백만 입력할 수 없다. 곡명 검색과 목록·상세 제목에 사용한다.';
COMMENT ON COLUMN MP_CHORD_SHEET.ARTIST IS '가수·밴드·작곡자 등 악보에 표시할 아티스트명. 최대 100자이며 공백만 입력할 수 없다. 곡명과 함께 검색 대상으로 사용한다.';
COMMENT ON COLUMN MP_CHORD_SHEET.ORIGINAL_KEY IS '원본 악보의 으뜸음. C, C#, Db, D, D#, Eb, E, F, F#, Gb, G, G#, Ab, A, A#, Bb, B 중 하나로 저장한다. 장조·단조 구분은 KEY_MODE에 저장하며 화면 키 조절의 기준음이다.';
COMMENT ON COLUMN MP_CHORD_SHEET.KEY_MODE IS '원본 악보의 조성. MAJOR=장조, MINOR=단조이며 기본값은 MAJOR이다. 단조 표시 시 ORIGINAL_KEY 뒤에 m을 붙여 표시할 수 있다.';
COMMENT ON COLUMN MP_CHORD_SHEET.CHORD_CONTENT IS '원키 기준 텍스트 코드악보 원본 CLOB. 코드는 [C], [Am7], [G/B]처럼 대괄호로 감싸고 줄바꿈으로 가사 행을 구분한다. {verse: 1절}, {chorus: 후렴} 같은 구간 표기를 지원하며 키 변경 결과나 HTML을 저장하지 않는다. 현재 등록 양식은 최대 20000자로 제한된다.';
COMMENT ON COLUMN MP_CHORD_SHEET.SOURCE_NOTE IS '작성 출처와 이용 권리 확인 메모. 직접 작곡·작성 여부, 이용 허락 근거 등 관리자가 확인한 내용을 최대 300자로 기록한다. 외부 사이트의 악보를 무단 수집하는 기능은 제공하지 않는다.';
COMMENT ON COLUMN MP_CHORD_SHEET.PUBLISH_YN IS '일반 악보 조회 화면의 공개 여부. Y=공개, N=비공개·작성 중이며 기본값 N이다. DB 연동 시 일반 목록·상세는 Y인 악보만, 관리자는 전체 악보를 조회하도록 사용한다.';
COMMENT ON COLUMN MP_CHORD_SHEET.CREATED_BY IS '최초 등록 회원 아이디. MP_MEMBER.USERID를 참조한다. 등록자는 악보 관리 권한을 별도로 확인해야 하며 회원 탈퇴 시 이 값만 NULL로 바꾸고 악보 원본은 유지한다.';
COMMENT ON COLUMN MP_CHORD_SHEET.CREATED_AT IS '악보 최초 등록 일시. Oracle DB 서버 현지 시각을 DATE로 저장하며 기본값은 SYSDATE이다. 목록 최신순 정렬 기준으로 사용한다.';
COMMENT ON COLUMN MP_CHORD_SHEET.UPDATED_BY IS '마지막 수정 회원 아이디. MP_MEMBER.USERID를 참조하며 실제 저장 서비스가 수정 시 갱신해야 한다. 회원 탈퇴 시 NULL로 바꾸고 악보는 유지한다.';
COMMENT ON COLUMN MP_CHORD_SHEET.UPDATED_AT IS '악보 최종 수정 일시. 최초 INSERT 시 SYSDATE가 기본 적용되며 이후 UPDATE 시 저장 서비스에서 명시적으로 SYSDATE로 갱신해야 한다. 자동 갱신 트리거는 사용하지 않는다.';

COMMENT ON TABLE MP_MEMBER IS 'Spring-Board 로그인 회원 원장. 로그인 아이디, 비밀번호 해시, 표시 이름과 가입 일시를 저장하며 메모장 및 코드악보 관리자 지정의 회원 기준으로 사용한다.';
COMMENT ON COLUMN MP_MEMBER.USERID IS '회원 로그인 아이디이자 기본키. 현재 가입 화면은 영문·숫자·밑줄 4~20자로 검증한다. 코드악보 관리자 지정 및 등록·수정자 참조에 사용한다.';
COMMENT ON COLUMN MP_MEMBER.USERPASS IS '로그인 비밀번호의 BCrypt 단방향 해시 문자열. 현재 회원가입·비밀번호 변경 로직은 원문 대신 BCrypt 인코딩 결과를 저장하며 로그인 시 matches로 검증한다. 원문 비밀번호를 저장하거나 출력하지 않는다.';
COMMENT ON COLUMN MP_MEMBER.USERNAME IS '화면에 표시할 회원 이름. 현재 가입 화면은 공백 제거 후 필수 입력 및 최대 30자를 검증하며 회원정보 수정 대상으로 사용한다.';
COMMENT ON COLUMN MP_MEMBER.REGDATE IS '회원 가입 일시. Oracle DATE 형식이며 테이블의 기존 기본값과 가입 로직에 따라 입력된다.';

COMMENT ON TABLE MP_BOARD IS '메모장 본문 저장 테이블. 기존 게시판의 물리 테이블명을 유지하며 제목·본문·작성자·등록 일시·조회수를 관리한다. UI 메뉴 이름만 메모장으로 변경되었다.';
COMMENT ON COLUMN MP_BOARD.BNO IS '메모 고유 번호이자 기본키. MP_BOARD_SEQ.NEXTVAL로 생성하며 댓글과 첨부파일에서 메모를 식별하는 참조 값으로 사용한다.';
COMMENT ON COLUMN MP_BOARD.TITLE IS '메모 제목. 목록·상세 화면 표시 및 제목 검색에 사용하는 필수 값이다. 기존 컬럼은 VARCHAR2(100)이며 실제 허용 길이는 DB의 BYTE/CHAR 길이 의미를 따른다.';
COMMENT ON COLUMN MP_BOARD.CONTENT IS '메모 본문. 상세 화면 표시 및 내용 검색에 사용하는 필수 값이다. 기존 VARCHAR2(2000) 컬럼으로 코드악보 원본 CLOB과 별도로 관리한다.';
COMMENT ON COLUMN MP_BOARD.WRITER IS '메모 작성자로 기록한 회원 아이디 또는 작성자 문자열. 현재 기존 스키마에서는 MP_MEMBER 외래키 없이 저장되며 작성자 표시와 작성자 검색에 사용한다.';
COMMENT ON COLUMN MP_BOARD.REGDATE IS '메모 최초 등록 일시. Oracle DATE 형식으로 저장되며 기존 테이블 기본값을 사용한다.';
COMMENT ON COLUMN MP_BOARD.HIT IS '메모 상세 조회 누적 횟수. 상세 조회 시 기존 매퍼가 HIT=HIT+1로 증가시키며 목록의 조회수 표시에 사용한다.';

COMMENT ON TABLE MP_REPLY IS '메모에 작성한 댓글 저장 테이블. MP_BOARD의 메모 번호를 외래키로 참조하며 댓글 내용·작성자·등록 일시를 관리한다.';
COMMENT ON COLUMN MP_REPLY.BNO IS '댓글이 속한 메모 번호. 기존 MP_REPLY_BNO 외래키를 통해 MP_BOARD.BNO를 참조하며 해당 메모의 댓글 목록 조회에 사용한다.';
COMMENT ON COLUMN MP_REPLY.RNO IS '댓글 고유 번호이자 기본키. MP_REPLY_SEQ.NEXTVAL로 생성하며 댓글 수정·삭제 대상 식별에 사용한다.';
COMMENT ON COLUMN MP_REPLY.CONTENT IS '댓글 본문 필수 값. 기존 VARCHAR2(1000) 컬럼에 저장하며 댓글 목록·상세·수정 화면에서 사용한다.';
COMMENT ON COLUMN MP_REPLY.WRITER IS '댓글 작성자로 기록한 회원 아이디 또는 작성자 문자열. 기존 스키마에서는 MP_MEMBER 외래키 없이 저장되며 작성자 표시에 사용한다.';
COMMENT ON COLUMN MP_REPLY.REGDATE IS '댓글 최초 작성 일시. Oracle DATE 형식으로 저장되며 기존 테이블 기본값을 사용한다.';

COMMENT ON TABLE MP_FILE IS '메모 첨부파일 메타데이터 저장소. 실제 파일 바이트는 애플리케이션 파일 저장소에 두고 원본 파일명·저장 파일명·크기·논리 삭제 여부를 관리한다.';
COMMENT ON COLUMN MP_FILE.FILE_NO IS '첨부파일 고유 번호이자 기본키. SEQ_MP_FILE_NO.NEXTVAL로 생성하며 다운로드 및 첨부 제외 처리의 식별자로 사용한다.';
COMMENT ON COLUMN MP_FILE.BNO IS '첨부파일이 속한 메모 번호. 애플리케이션에서 MP_BOARD.BNO와 연결해 사용하나 기존 스키마에는 외래키가 없으며 이번 작업에서도 기존 제약 구조는 변경하지 않는다.';
COMMENT ON COLUMN MP_FILE.ORG_FILE_NAME IS '사용자가 업로드한 원본 파일명. 첨부 목록 표시 및 다운로드 응답의 파일명으로 사용하며 실제 서버 저장 경로와 구분한다.';
COMMENT ON COLUMN MP_FILE.STORED_FILE_NAME IS '서버 파일 저장소에서 실제 파일을 찾는 저장 파일명. 기존 파일 업로드 유틸리티가 생성한 식별 파일명을 저장하며 원본 파일명과 분리해 중복 충돌을 피한다.';
COMMENT ON COLUMN MP_FILE.FILE_SIZE IS '업로드 파일 크기. DB 원본 단위는 바이트이며 기존 목록 매퍼는 FILE_SIZE/1024를 소수 첫째 자리로 반올림하여 KB 단위로 표시한다.';
COMMENT ON COLUMN MP_FILE.REGDATE IS '첨부파일 메타데이터 등록 일시. 필수 Oracle DATE 값이며 기존 테이블의 기본값을 사용한다.';
COMMENT ON COLUMN MP_FILE.DEL_GB IS '첨부파일 논리 삭제 여부. N=활성 첨부, Y=메모 수정 시 첨부 제외 처리. 기존 목록 조회는 N만 표시하며 Y 변경은 실제 디스크 파일 삭제를 의미하지 않는다.';

MERGE INTO MP_CHORD_ADMIN target USING (SELECT USERID FROM MP_MEMBER WHERE USERID = 'kodw') source ON (target.USERID = source.USERID) WHEN NOT MATCHED THEN INSERT (USERID) VALUES (source.USERID);
