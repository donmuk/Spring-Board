-- BOARD schema: chord persistence and database navigation, Oracle 11g compatible.
-- Run with ProjectFeatureMigration after the initial board schema.
-- DDL commits implicitly; existing application records are retained.
ALTER TABLE MP_CHORD_SHEET ADD (TIME_SIGNATURE VARCHAR2(5 BYTE) DEFAULT '4/4' NOT NULL);
ALTER TABLE MP_CHORD_SHEET ADD (VERSION_NO NUMBER(10,0) DEFAULT 0 NOT NULL);
ALTER TABLE MP_CHORD_SHEET ADD CONSTRAINT CK_MP_CHORD_SHEET_METER CHECK (TIME_SIGNATURE IN ('2/4','3/4','4/4','6/8','9/8','12/8'));
ALTER TABLE MP_CHORD_SHEET ADD CONSTRAINT CK_MP_CHORD_SHEET_VERSION CHECK (VERSION_NO >= 0);
COMMENT ON TABLE MP_CHORD_SHEET IS '코드악보 원본 저장소. 곡명·아티스트 검색과 공개 악보 조회, 관리자 등록·수정·공개 설정에 사용한다. 코드와 박자 원본을 저장하며 화면의 키 변환 결과는 저장하지 않는다.';
COMMENT ON TABLE MP_CHORD_ADMIN IS '코드악보 관리자 권한 목록. MP_MEMBER의 회원 아이디를 지정하며 악보 관리 메뉴 노출과 관리 API의 등록·수정·비공개 조회 권한을 매 요청마다 확인하는 기준이다.';
COMMENT ON COLUMN MP_CHORD_SHEET.TIME_SIGNATURE IS '원본 악보의 박자표. 2/4, 3/4, 4/4, 6/8, 9/8, 12/8 중 하나이며 기본값 4/4이다. 앞 숫자는 소절별 박자 번호 개수, 뒤 숫자는 기준 음가이다. 박자 표시 OFF에서도 원본 값은 유지한다.';
COMMENT ON COLUMN MP_CHORD_SHEET.VERSION_NO IS '동시 수정 충돌 방지용 버전 번호. 신규 악보는 0이며 UPDATE는 조회 당시 버전과 일치할 때만 실행하고 1 증가시킨다. 일치하지 않으면 다른 화면에서 수정된 것으로 처리한다.';
COMMENT ON COLUMN MP_CHORD_SHEET.CHORD_CONTENT IS '원키 기준 코드악보 CLOB 원본. |로 소절, 줄바꿈으로 행을 구분하며 [C], [Am7], [G/B]로 코드를 표시한다. [C:2]는 해당 박자표 기준 2박 길이이고 생략 시 남은 박을 균등 분할한다. {verse: 1절} 등 구간 표기를 지원한다. 서버에서 20000자 및 소절별 박 수를 검증하고 HTML로 실행하지 않는다.';

CREATE TABLE MP_MENU (
 MENU_ID NUMBER(19,0) NOT NULL,
 PARENT_ID NUMBER(19,0),
 PARENT_DEPTH NUMBER(1,0),
 MENU_DEPTH NUMBER(1,0) NOT NULL,
 MENU_CODE VARCHAR2(50 BYTE) NOT NULL,
 MENU_NAME VARCHAR2(60 CHAR) NOT NULL,
 MENU_TYPE VARCHAR2(5 BYTE) NOT NULL,
 MENU_URL VARCHAR2(300 BYTE),
 SORT_ORDER NUMBER(5,0) DEFAULT 0 NOT NULL,
 ENABLED_YN CHAR(1 BYTE) DEFAULT 'Y' NOT NULL,
 ACCESS_ROLE VARCHAR2(12 BYTE) DEFAULT 'MEMBER' NOT NULL,
 DESCRIPTION VARCHAR2(1000 CHAR),
 CREATED_AT DATE DEFAULT SYSDATE NOT NULL,
 UPDATED_AT DATE DEFAULT SYSDATE NOT NULL,
 CONSTRAINT PK_MP_MENU PRIMARY KEY (MENU_ID),
 CONSTRAINT UK_MP_MENU_CODE UNIQUE (MENU_CODE),
 CONSTRAINT UK_MP_MENU_DEPTH UNIQUE (MENU_ID,MENU_DEPTH),
 CONSTRAINT FK_MP_MENU_PARENT FOREIGN KEY (PARENT_ID,PARENT_DEPTH) REFERENCES MP_MENU(MENU_ID,MENU_DEPTH),
 CONSTRAINT CK_MP_MENU_DEPTH CHECK (MENU_DEPTH BETWEEN 1 AND 3),
 CONSTRAINT CK_MP_MENU_PARENT CHECK ((MENU_DEPTH=1 AND PARENT_ID IS NULL AND PARENT_DEPTH IS NULL) OR (MENU_DEPTH IN (2,3) AND PARENT_ID IS NOT NULL AND PARENT_DEPTH IS NOT NULL AND PARENT_DEPTH=MENU_DEPTH-1)),
 CONSTRAINT CK_MP_MENU_TYPE CHECK (MENU_TYPE IN ('GROUP','PAGE')),
 CONSTRAINT CK_MP_MENU_URL CHECK ((MENU_TYPE='GROUP' AND MENU_URL IS NULL) OR (MENU_TYPE='PAGE' AND MENU_URL IS NOT NULL AND SUBSTR(MENU_URL,1,1)='/')),
 CONSTRAINT CK_MP_MENU_ENABLED CHECK (ENABLED_YN IN ('Y','N')),
 CONSTRAINT CK_MP_MENU_ROLE CHECK (ACCESS_ROLE IN ('MEMBER','CHORD_ADMIN')),
 CONSTRAINT CK_MP_MENU_NAME CHECK (TRIM(MENU_NAME) IS NOT NULL)
);
CREATE SEQUENCE MP_MENU_SEQ START WITH 1000 INCREMENT BY 1 NOCYCLE CACHE 20;
CREATE INDEX IX_MP_MENU_PARENT_SORT ON MP_MENU(PARENT_ID,PARENT_DEPTH,SORT_ORDER,MENU_ID);
COMMENT ON TABLE MP_MENU IS '로그인 사용자의 좌측 서비스 메뉴 원장. 최대 3단계의 상하위 구조, 메뉴 표시명, 내부 이동 URL, 정렬 순서, 사용 여부와 권한을 DB에서 조회해 화면에 반영한다. 하위 메뉴는 부모의 깊이와 결합 외래키로 연결하여 4단계 등록과 순환 참조를 방지한다.';
COMMENT ON COLUMN MP_MENU.MENU_ID IS '메뉴 고유 식별번호이자 기본키. 최초 구성 데이터는 1000 미만의 고정 번호를 쓰며 추가 메뉴는 MP_MENU_SEQ.NEXTVAL을 사용한다.';
COMMENT ON COLUMN MP_MENU.PARENT_ID IS '직속 상위 메뉴의 MENU_ID. 최상위 메뉴는 NULL이며 2·3단계 메뉴는 반드시 존재하는 상위 메뉴를 참조한다. 부모 메뉴 삭제는 하위 메뉴가 있으면 외래키로 제한된다.';
COMMENT ON COLUMN MP_MENU.PARENT_DEPTH IS '직속 상위 메뉴의 단계. 최상위는 NULL이며 나머지는 MENU_DEPTH-1이어야 한다. PARENT_ID와 결합하여 상위 메뉴의 실제 단계와 일치하도록 검증한다.';
COMMENT ON COLUMN MP_MENU.MENU_DEPTH IS '현재 메뉴의 단계. 1=최상위, 2=하위, 3=최하위이며 4단계 이상은 CHECK 제약으로 등록할 수 없다. 부모 단계와의 관계를 DB에서 함께 검증한다.';
COMMENT ON COLUMN MP_MENU.MENU_CODE IS '메뉴의 변경되지 않는 업무 식별 코드. 영문 대문자와 밑줄 등으로 구성하는 고유 값이며 초기 메뉴 중복 등록 방지와 업무별 식별에 사용한다.';
COMMENT ON COLUMN MP_MENU.MENU_NAME IS '사용자에게 표시할 메뉴 이름. 최대 60자이며 공백만 입력할 수 없다. 좌측 메뉴와 DB 연결 화면의 제목·탭 이름에 사용한다.';
COMMENT ON COLUMN MP_MENU.MENU_TYPE IS '메뉴 유형. GROUP=하위 메뉴를 묶는 펼침 그룹, PAGE=클릭 시 본문 탭으로 여는 화면이다. GROUP은 이동 URL을 가지지 않는다.';
COMMENT ON COLUMN MP_MENU.MENU_URL IS 'PAGE 메뉴가 여는 애플리케이션 내부 경로. 컨텍스트 경로를 제외한 /board/list, /chords, /workspace/menu/22 등의 절대 경로이며 외부 URL은 서비스에서 차단한다. GROUP은 NULL이다.';
COMMENT ON COLUMN MP_MENU.SORT_ORDER IS '같은 부모 아래에서 표시할 오름차순 정렬 번호. 같은 값이면 MENU_ID 오름차순으로 표시한다. 기본값 0이다.';
COMMENT ON COLUMN MP_MENU.ENABLED_YN IS '메뉴 사용 여부. Y=사용, N=숨김이며 기본값 Y이다. 부모가 숨김이거나 권한이 없으면 그 하위 메뉴도 화면과 메뉴 연결 화면에서 노출하지 않는다.';
COMMENT ON COLUMN MP_MENU.ACCESS_ROLE IS '메뉴 접근 구분. MEMBER=로그인 회원 공통, CHORD_ADMIN=MP_CHORD_ADMIN에 지정된 회원 전용이다. 관리 화면 API는 메뉴 노출 여부와 별도로 동일 권한을 재검증한다.';
COMMENT ON COLUMN MP_MENU.DESCRIPTION IS '메뉴가 담당할 업무 범위 설명. 최대 1000자로 저장하며 신규 주식·일정·가계부 메뉴의 연결 화면에서 구현 예정 업무를 안내한다.';
COMMENT ON COLUMN MP_MENU.CREATED_AT IS '메뉴 최초 등록 일시. Oracle 서버 현지 시각의 DATE이며 INSERT 시 SYSDATE가 기본 적용된다.';
COMMENT ON COLUMN MP_MENU.UPDATED_AT IS '메뉴 최종 수정 일시. 최초 값은 SYSDATE이고 메뉴 정보 수정 SQL에서 명시적으로 갱신해야 한다.';
