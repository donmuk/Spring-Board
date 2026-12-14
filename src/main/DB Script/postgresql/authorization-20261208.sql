-- 권한관리 설계서(업무체인/역할/메뉴/Function/사용자/즐겨찾기)의 Spring-Board PostgreSQL 적용.
-- 기존 데이터 보존. 1회 적용하며 전체 스크립트를 하나의 트랜잭션으로 실행한다.
BEGIN;

CREATE TABLE mp_auth_chain (
 chain_code varchar(20) PRIMARY KEY,
 chain_name varchar(100) NOT NULL,
 sort_order integer NOT NULL DEFAULT 10 CHECK(sort_order BETWEEN 0 AND 99999),
 enabled_yn char(1) NOT NULL DEFAULT 'Y' CHECK(enabled_yn IN ('Y','N')),
 auto_enroll_yn char(1) NOT NULL DEFAULT 'N' CHECK(auto_enroll_yn IN ('Y','N')),
 description varchar(1000),
 created_by varchar(40),
 created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_by varchar(40),
 updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
 version_no integer NOT NULL DEFAULT 0 CHECK(version_no>=0),
 CHECK(chain_code ~ '^[A-Z][A-Z0-9_]{0,19}$')
);

COMMENT ON TABLE mp_auth_chain IS '업무체인 기준정보. 역할과 메뉴의 업무 범위를 구분하며 비활성 체인의 일반 사용자 접근을 차단한다.';

COMMENT ON COLUMN mp_auth_chain.chain_code IS '업무체인 고유 코드. 대문자 영문·숫자·밑줄, 등록 후 변경 불가.';

COMMENT ON COLUMN mp_auth_chain.chain_name IS '화면에 표시하는 업무체인 이름.';

COMMENT ON COLUMN mp_auth_chain.sort_order IS '업무체인 그리드 및 선택 목록의 표시 순서.';

COMMENT ON COLUMN mp_auth_chain.enabled_yn IS '업무체인 사용 여부. N이면 일반 회원의 해당 체인 메뉴·버튼 접근을 차단한다.';

COMMENT ON COLUMN mp_auth_chain.auto_enroll_yn IS 'Y이면 개별 체인 배정이 없는 회원도 참여 가능. 기존 TOY 체인만 Y로 초기화한다.';

COMMENT ON COLUMN mp_auth_chain.description IS '업무체인의 담당 업무 및 운영 설명.';

COMMENT ON COLUMN mp_auth_chain.created_by IS '등록한 관리자 회원 아이디. 회원 삭제 후에도 변경 이력 식별을 위해 문자열로 보관한다.';

COMMENT ON COLUMN mp_auth_chain.created_at IS '최초 등록 시각. PostgreSQL 서버의 트랜잭션 시각을 사용한다.';

COMMENT ON COLUMN mp_auth_chain.updated_by IS '마지막으로 수정한 관리자 회원 아이디.';

COMMENT ON COLUMN mp_auth_chain.updated_at IS '마지막 수정 시각.';

COMMENT ON COLUMN mp_auth_chain.version_no IS '낙관적 잠금 버전. 조회한 버전과 저장 버전이 다르면 덮어쓰지 않는다.';

CREATE TABLE mp_auth_user_profile (
 userid varchar(40) PRIMARY KEY REFERENCES mp_member(userid) ON DELETE CASCADE,
 user_type char(1) NOT NULL DEFAULT 'I' CHECK(user_type IN ('I','O')),
 employee_no varchar(40),
 department varchar(100),
 start_date date NOT NULL DEFAULT CURRENT_DATE,
 end_date date NOT NULL DEFAULT DATE '9999-12-31',
 enabled_yn char(1) NOT NULL DEFAULT 'Y' CHECK(enabled_yn IN ('Y','N')),
 permission_mode varchar(6) NOT NULL DEFAULT 'LEGACY' CHECK(permission_mode IN ('LEGACY','ROLE')),
 created_by varchar(40),
 created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_by varchar(40),
 updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
 version_no integer NOT NULL DEFAULT 0 CHECK(version_no>=0),
 CHECK(end_date>=start_date)
);

COMMENT ON TABLE mp_auth_user_profile IS '기존 MP_MEMBER와 연결한 사용자 권한 프로필. 비밀번호를 복제하지 않고 사용기간·상태·역할 적용 모드를 관리한다.';

COMMENT ON COLUMN mp_auth_user_profile.userid IS '기존 회원 아이디. 사용자·권한 화면에서 읽기 전용이다.';

COMMENT ON COLUMN mp_auth_user_profile.user_type IS '사용자 구분. I=내부, O=외부.';

COMMENT ON COLUMN mp_auth_user_profile.employee_no IS '직번. 인사 시스템 연동 없이 관리자가 입력하는 선택 정보.';

COMMENT ON COLUMN mp_auth_user_profile.department IS '부서명. 현재 프로젝트의 사용자 관리용 선택 정보.';

COMMENT ON COLUMN mp_auth_user_profile.start_date IS '시스템 권한 사용 시작일. 시작일 당일부터 유효하다.';

COMMENT ON COLUMN mp_auth_user_profile.end_date IS '시스템 권한 사용 종료일. 종료일까지 유효하며 기본값은 무기한이다.';

COMMENT ON COLUMN mp_auth_user_profile.enabled_yn IS '사용자 시스템 사용 여부. N이면 기존 로그인 세션도 업무 요청 시 차단한다.';

COMMENT ON COLUMN mp_auth_user_profile.permission_mode IS 'LEGACY=기존 메뉴·버튼 기본 접근 유지. ROLE=배정한 유효 역할의 허용 목록으로 접근을 제한한다.';

COMMENT ON COLUMN mp_auth_user_profile.created_by IS '등록한 관리자 회원 아이디. 회원 삭제 후에도 변경 이력 식별을 위해 문자열로 보관한다.';

COMMENT ON COLUMN mp_auth_user_profile.created_at IS '최초 등록 시각. PostgreSQL 서버의 트랜잭션 시각을 사용한다.';

COMMENT ON COLUMN mp_auth_user_profile.updated_by IS '마지막으로 수정한 관리자 회원 아이디.';

COMMENT ON COLUMN mp_auth_user_profile.updated_at IS '마지막 수정 시각.';

COMMENT ON COLUMN mp_auth_user_profile.version_no IS '낙관적 잠금 버전. 조회한 버전과 저장 버전이 다르면 덮어쓰지 않는다.';

CREATE TABLE mp_auth_user_chain (
 userid varchar(40) NOT NULL REFERENCES mp_member(userid) ON DELETE CASCADE,
 chain_code varchar(20) NOT NULL REFERENCES mp_auth_chain(chain_code),
 enabled_yn char(1) NOT NULL DEFAULT 'Y' CHECK(enabled_yn IN ('Y','N')),
 created_by varchar(40),
 created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_by varchar(40),
 updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
 version_no integer NOT NULL DEFAULT 0 CHECK(version_no>=0),
 PRIMARY KEY(userid,chain_code)
);

COMMENT ON TABLE mp_auth_user_chain IS '사용자의 업무체인 참여·차단 상태. 자동참여 체인도 N을 명시하면 사용자별 차단이 우선한다.';

COMMENT ON COLUMN mp_auth_user_chain.userid IS '업무체인을 배정받은 기존 회원 아이디.';

COMMENT ON COLUMN mp_auth_user_chain.chain_code IS '배정 대상 업무체인 코드.';

COMMENT ON COLUMN mp_auth_user_chain.enabled_yn IS 'Y=체인 참여, N=체인 차단. 역할 배정과 별개로 상위 접근을 통제한다.';

COMMENT ON COLUMN mp_auth_user_chain.created_by IS '등록한 관리자 회원 아이디. 회원 삭제 후에도 변경 이력 식별을 위해 문자열로 보관한다.';

COMMENT ON COLUMN mp_auth_user_chain.created_at IS '최초 등록 시각. PostgreSQL 서버의 트랜잭션 시각을 사용한다.';

COMMENT ON COLUMN mp_auth_user_chain.updated_by IS '마지막으로 수정한 관리자 회원 아이디.';

COMMENT ON COLUMN mp_auth_user_chain.updated_at IS '마지막 수정 시각.';

COMMENT ON COLUMN mp_auth_user_chain.version_no IS '낙관적 잠금 버전. 조회한 버전과 저장 버전이 다르면 덮어쓰지 않는다.';

CREATE TABLE mp_auth_role (
 chain_code varchar(20) NOT NULL REFERENCES mp_auth_chain(chain_code),
 role_code varchar(30) NOT NULL,
 role_name varchar(100) NOT NULL,
 enabled_yn char(1) NOT NULL DEFAULT 'Y' CHECK(enabled_yn IN ('Y','N')),
 sort_order integer NOT NULL DEFAULT 10 CHECK(sort_order BETWEEN 0 AND 99999),
 description varchar(1000),
 created_by varchar(40),
 created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_by varchar(40),
 updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
 version_no integer NOT NULL DEFAULT 0 CHECK(version_no>=0),
 PRIMARY KEY(chain_code,role_code), CHECK(role_code ~ '^[A-Z][A-Z0-9_]{0,29}$')
);

COMMENT ON TABLE mp_auth_role IS '업무체인별 역할 기준정보. 일반 역할은 시스템 관리자 전용 메뉴 접근을 부여할 수 없다.';

COMMENT ON COLUMN mp_auth_role.chain_code IS '역할이 속한 업무체인 코드.';

COMMENT ON COLUMN mp_auth_role.role_code IS '체인 내 역할 고유 코드. 대문자 영문·숫자·밑줄, 등록 후 변경 불가.';

COMMENT ON COLUMN mp_auth_role.role_name IS '화면에 표시하는 역할 이름.';

COMMENT ON COLUMN mp_auth_role.enabled_yn IS '역할 사용 여부. N이면 해당 역할의 메뉴·기능 허용은 적용하지 않는다.';

COMMENT ON COLUMN mp_auth_role.sort_order IS '체인 내 역할 표시 순서.';

COMMENT ON COLUMN mp_auth_role.description IS '역할의 업무 범위와 부여 기준.';

COMMENT ON COLUMN mp_auth_role.created_by IS '등록한 관리자 회원 아이디. 회원 삭제 후에도 변경 이력 식별을 위해 문자열로 보관한다.';

COMMENT ON COLUMN mp_auth_role.created_at IS '최초 등록 시각. PostgreSQL 서버의 트랜잭션 시각을 사용한다.';

COMMENT ON COLUMN mp_auth_role.updated_by IS '마지막으로 수정한 관리자 회원 아이디.';

COMMENT ON COLUMN mp_auth_role.updated_at IS '마지막 수정 시각.';

COMMENT ON COLUMN mp_auth_role.version_no IS '낙관적 잠금 버전. 조회한 버전과 저장 버전이 다르면 덮어쓰지 않는다.';

CREATE TABLE mp_auth_function (
 function_code varchar(30) PRIMARY KEY,
 function_name varchar(100) NOT NULL,
 enabled_yn char(1) NOT NULL DEFAULT 'Y' CHECK(enabled_yn IN ('Y','N')),
 sort_order integer NOT NULL DEFAULT 10 CHECK(sort_order BETWEEN 0 AND 99999),
 description varchar(1000),
 created_by varchar(40),
 created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_by varchar(40),
 updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
 version_no integer NOT NULL DEFAULT 0 CHECK(version_no>=0),
 CHECK(function_code ~ '^[A-Z][A-Z0-9_]{0,29}$')
);

COMMENT ON TABLE mp_auth_function IS 'Function 기준정보. 조회·저장 등 기능 유형을 정의하고 실제 실행 버튼 MP_BUTTON과 연결한다.';

COMMENT ON COLUMN mp_auth_function.function_code IS '기능 유형 고유 코드. 실제 URL 실행 권한은 기존 버튼 코드로 검사한다.';

COMMENT ON COLUMN mp_auth_function.function_name IS '기능 유형 표시 이름. 예: 조회·등록·수정·삭제·저장.';

COMMENT ON COLUMN mp_auth_function.enabled_yn IS '기능 유형 사용 여부. N이면 연결된 실제 버튼을 실행할 수 없다.';

COMMENT ON COLUMN mp_auth_function.sort_order IS '메뉴 Function 관리 화면의 기능 표시 순서.';

COMMENT ON COLUMN mp_auth_function.description IS '기능 유형 정의 및 운영 설명.';

COMMENT ON COLUMN mp_auth_function.created_by IS '등록한 관리자 회원 아이디. 회원 삭제 후에도 변경 이력 식별을 위해 문자열로 보관한다.';

COMMENT ON COLUMN mp_auth_function.created_at IS '최초 등록 시각. PostgreSQL 서버의 트랜잭션 시각을 사용한다.';

COMMENT ON COLUMN mp_auth_function.updated_by IS '마지막으로 수정한 관리자 회원 아이디.';

COMMENT ON COLUMN mp_auth_function.updated_at IS '마지막 수정 시각.';

COMMENT ON COLUMN mp_auth_function.version_no IS '낙관적 잠금 버전. 조회한 버전과 저장 버전이 다르면 덮어쓰지 않는다.';

INSERT INTO mp_auth_chain(chain_code,chain_name,auto_enroll_yn,description) VALUES('TOY','Toy Project','Y','기존 Spring-Board 메뉴를 보존한 기본 업무체인');

ALTER TABLE mp_menu ADD COLUMN chain_code varchar(20) NOT NULL DEFAULT 'TOY' REFERENCES mp_auth_chain(chain_code);

ALTER TABLE mp_menu ADD CONSTRAINT uq_mp_menu_chain UNIQUE(chain_code,menu_id);

ALTER TABLE mp_menu ADD CONSTRAINT fk_mp_menu_parent_chain FOREIGN KEY(chain_code,parent_id) REFERENCES mp_menu(chain_code,menu_id);

COMMENT ON COLUMN mp_menu.chain_code IS '메뉴가 속한 업무체인. 상하위 메뉴는 같은 체인에 속해야 하며 기존 메뉴는 TOY로 유지한다.';

ALTER TABLE mp_button ADD COLUMN function_code varchar(30) REFERENCES mp_auth_function(function_code);

ALTER TABLE mp_button ADD CONSTRAINT uq_mp_button_menu UNIQUE(button_code,menu_id);

COMMENT ON COLUMN mp_button.function_code IS 'Function 기준정보 코드. 실제 버튼과 기능 유형을 연결하며 유형이 미사용이면 버튼 실행을 차단한다.';

CREATE TABLE mp_auth_role_menu (
 chain_code varchar(20) NOT NULL,
 role_code varchar(30) NOT NULL,
 menu_id numeric(19,0) NOT NULL,
 created_by varchar(40),
 created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_by varchar(40),
 updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
 version_no integer NOT NULL DEFAULT 0 CHECK(version_no>=0),
 PRIMARY KEY(chain_code,role_code,menu_id), FOREIGN KEY(chain_code,role_code) REFERENCES mp_auth_role(chain_code,role_code) ON DELETE CASCADE, FOREIGN KEY(chain_code,menu_id) REFERENCES mp_menu(chain_code,menu_id) ON DELETE CASCADE
);

COMMENT ON TABLE mp_auth_role_menu IS '역할별 허용 메뉴 매핑. 화면출력과 서버 접근 검사에 함께 사용하며 상위 메뉴도 같이 허용한다.';

COMMENT ON COLUMN mp_auth_role_menu.chain_code IS '역할 및 메뉴가 속한 동일 업무체인 코드.';

COMMENT ON COLUMN mp_auth_role_menu.role_code IS '허용 대상 역할 코드.';

COMMENT ON COLUMN mp_auth_role_menu.menu_id IS '허용하는 기존 메뉴 번호. 상위 그룹은 저장 시 자동 포함한다.';

COMMENT ON COLUMN mp_auth_role_menu.created_by IS '등록한 관리자 회원 아이디. 회원 삭제 후에도 변경 이력 식별을 위해 문자열로 보관한다.';

COMMENT ON COLUMN mp_auth_role_menu.created_at IS '최초 등록 시각. PostgreSQL 서버의 트랜잭션 시각을 사용한다.';

COMMENT ON COLUMN mp_auth_role_menu.updated_by IS '마지막으로 수정한 관리자 회원 아이디.';

COMMENT ON COLUMN mp_auth_role_menu.updated_at IS '마지막 수정 시각.';

COMMENT ON COLUMN mp_auth_role_menu.version_no IS '낙관적 잠금 버전. 조회한 버전과 저장 버전이 다르면 덮어쓰지 않는다.';

CREATE TABLE mp_auth_role_button (
 chain_code varchar(20) NOT NULL,
 role_code varchar(30) NOT NULL,
 menu_id numeric(19,0) NOT NULL,
 button_code varchar(50) NOT NULL,
 created_by varchar(40),
 created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_by varchar(40),
 updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
 version_no integer NOT NULL DEFAULT 0 CHECK(version_no>=0),
 PRIMARY KEY(chain_code,role_code,button_code), FOREIGN KEY(chain_code,role_code,menu_id) REFERENCES mp_auth_role_menu(chain_code,role_code,menu_id) ON DELETE CASCADE, FOREIGN KEY(button_code,menu_id) REFERENCES mp_button(button_code,menu_id) ON DELETE CASCADE
);

COMMENT ON TABLE mp_auth_role_button IS '역할별 메뉴 Function 매핑. 허용 메뉴에 속한 실제 버튼 단위로 조회·저장·삭제 권한을 부여한다.';

COMMENT ON COLUMN mp_auth_role_button.chain_code IS '역할별 메뉴 허용에 연결하는 업무체인 코드.';

COMMENT ON COLUMN mp_auth_role_button.role_code IS '버튼 실행을 허용할 역할 코드.';

COMMENT ON COLUMN mp_auth_role_button.menu_id IS '버튼이 속한 메뉴 번호. 역할별 메뉴 허용이 선행되어야 한다.';

COMMENT ON COLUMN mp_auth_role_button.button_code IS '실제 화면 및 서버 검사와 일치하는 MP_BUTTON 버튼 코드.';

COMMENT ON COLUMN mp_auth_role_button.created_by IS '등록한 관리자 회원 아이디. 회원 삭제 후에도 변경 이력 식별을 위해 문자열로 보관한다.';

COMMENT ON COLUMN mp_auth_role_button.created_at IS '최초 등록 시각. PostgreSQL 서버의 트랜잭션 시각을 사용한다.';

COMMENT ON COLUMN mp_auth_role_button.updated_by IS '마지막으로 수정한 관리자 회원 아이디.';

COMMENT ON COLUMN mp_auth_role_button.updated_at IS '마지막 수정 시각.';

COMMENT ON COLUMN mp_auth_role_button.version_no IS '낙관적 잠금 버전. 조회한 버전과 저장 버전이 다르면 덮어쓰지 않는다.';

CREATE TABLE mp_auth_user_role (
 userid varchar(40) NOT NULL,
 chain_code varchar(20) NOT NULL,
 role_code varchar(30) NOT NULL,
 enabled_yn char(1) NOT NULL DEFAULT 'Y' CHECK(enabled_yn IN ('Y','N')),
 start_date date NOT NULL DEFAULT CURRENT_DATE,
 end_date date NOT NULL DEFAULT DATE '9999-12-31',
 created_by varchar(40),
 created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_by varchar(40),
 updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
 version_no integer NOT NULL DEFAULT 0 CHECK(version_no>=0),
 PRIMARY KEY(userid,chain_code,role_code), FOREIGN KEY(userid,chain_code) REFERENCES mp_auth_user_chain(userid,chain_code) ON DELETE CASCADE, FOREIGN KEY(chain_code,role_code) REFERENCES mp_auth_role(chain_code,role_code) ON DELETE CASCADE, CHECK(end_date>=start_date)
);

COMMENT ON TABLE mp_auth_user_role IS '사용자별 역할 배정 및 유효기간. 여러 역할의 허용을 합산하며 사용자별 명시적 거부가 우선한다.';

COMMENT ON COLUMN mp_auth_user_role.userid IS '역할을 배정받는 기존 회원 아이디.';

COMMENT ON COLUMN mp_auth_user_role.chain_code IS '사용자가 참여하는 업무체인 코드.';

COMMENT ON COLUMN mp_auth_user_role.role_code IS '배정할 역할 코드.';

COMMENT ON COLUMN mp_auth_user_role.enabled_yn IS '사용자 역할 적용 여부. N이면 이 배정의 허용은 계산하지 않는다.';

COMMENT ON COLUMN mp_auth_user_role.start_date IS '역할 사용 시작일. 당일 포함.';

COMMENT ON COLUMN mp_auth_user_role.end_date IS '역할 사용 종료일. 당일 포함. 기본 무기한.';

COMMENT ON COLUMN mp_auth_user_role.created_by IS '등록한 관리자 회원 아이디. 회원 삭제 후에도 변경 이력 식별을 위해 문자열로 보관한다.';

COMMENT ON COLUMN mp_auth_user_role.created_at IS '최초 등록 시각. PostgreSQL 서버의 트랜잭션 시각을 사용한다.';

COMMENT ON COLUMN mp_auth_user_role.updated_by IS '마지막으로 수정한 관리자 회원 아이디.';

COMMENT ON COLUMN mp_auth_user_role.updated_at IS '마지막 수정 시각.';

COMMENT ON COLUMN mp_auth_user_role.version_no IS '낙관적 잠금 버전. 조회한 버전과 저장 버전이 다르면 덮어쓰지 않는다.';

CREATE TABLE mp_auth_favorite (
 userid varchar(40) NOT NULL REFERENCES mp_member(userid) ON DELETE CASCADE,
 menu_id numeric(19,0) NOT NULL REFERENCES mp_menu(menu_id) ON DELETE CASCADE,
 sort_order integer NOT NULL DEFAULT 10 CHECK(sort_order BETWEEN 0 AND 99999),
 created_by varchar(40),
 created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_by varchar(40),
 updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
 version_no integer NOT NULL DEFAULT 0 CHECK(version_no>=0),
 PRIMARY KEY(userid,menu_id)
);

COMMENT ON TABLE mp_auth_favorite IS '사용자별 즐겨찾기 메뉴와 표시 순서. 등록 후 권한을 회수하면 목록과 실제 접근에서 즉시 제외한다.';

COMMENT ON COLUMN mp_auth_favorite.userid IS '즐겨찾기 소유 회원 아이디. 개인 API는 세션 아이디만 사용한다.';

COMMENT ON COLUMN mp_auth_favorite.menu_id IS '즐겨찾기 대상 화면 메뉴. 그룹 메뉴는 저장할 수 없다.';

COMMENT ON COLUMN mp_auth_favorite.sort_order IS '사용자별 즐겨찾기 표시 순서.';

COMMENT ON COLUMN mp_auth_favorite.created_by IS '등록한 관리자 회원 아이디. 회원 삭제 후에도 변경 이력 식별을 위해 문자열로 보관한다.';

COMMENT ON COLUMN mp_auth_favorite.created_at IS '최초 등록 시각. PostgreSQL 서버의 트랜잭션 시각을 사용한다.';

COMMENT ON COLUMN mp_auth_favorite.updated_by IS '마지막으로 수정한 관리자 회원 아이디.';

COMMENT ON COLUMN mp_auth_favorite.updated_at IS '마지막 수정 시각.';

COMMENT ON COLUMN mp_auth_favorite.version_no IS '낙관적 잠금 버전. 조회한 버전과 저장 버전이 다르면 덮어쓰지 않는다.';

CREATE INDEX ix_mp_auth_user_role_role ON mp_auth_user_role(chain_code,role_code,userid);

CREATE INDEX ix_mp_auth_favorite_menu ON mp_auth_favorite(menu_id);

CREATE INDEX ix_mp_menu_chain ON mp_menu(chain_code,menu_depth,sort_order);

INSERT INTO mp_auth_function(function_code,function_name,sort_order) VALUES('VIEW','조회',10);

INSERT INTO mp_auth_function(function_code,function_name,sort_order) VALUES('CREATE','등록',20);

INSERT INTO mp_auth_function(function_code,function_name,sort_order) VALUES('UPDATE','수정',30);

INSERT INTO mp_auth_function(function_code,function_name,sort_order) VALUES('DELETE','삭제',40);

INSERT INTO mp_auth_function(function_code,function_name,sort_order) VALUES('SAVE','저장',50);

INSERT INTO mp_auth_function(function_code,function_name,sort_order) VALUES('DOWNLOAD','다운로드',60);

INSERT INTO mp_auth_function(function_code,function_name,sort_order) VALUES('REPLY','댓글',70);

INSERT INTO mp_auth_function(function_code,function_name,sort_order) VALUES('APPROVE','결재',80);

UPDATE mp_button SET function_code=CASE WHEN button_code LIKE '%DOWNLOAD' THEN 'DOWNLOAD' WHEN button_code LIKE '%DELETE' THEN 'DELETE' WHEN button_code LIKE '%CREATE' THEN 'CREATE' WHEN button_code LIKE '%UPDATE' OR button_code LIKE '%EDIT' THEN 'UPDATE' WHEN button_code LIKE '%VIEW' THEN 'VIEW' ELSE 'SAVE' END;

INSERT INTO mp_auth_role(chain_code,role_code,role_name,description) VALUES('TOY','READER','조회 사용자','기본 예시 역할. 기존 회원에게 자동 배정하지 않는다.');

INSERT INTO mp_auth_role_menu(chain_code,role_code,menu_id) SELECT 'TOY','READER',menu_id FROM mp_menu WHERE access_role='MEMBER';

INSERT INTO mp_auth_role_button(chain_code,role_code,menu_id,button_code) SELECT 'TOY','READER',b.menu_id,b.button_code FROM mp_button b JOIN mp_auth_role_menu m ON m.menu_id=b.menu_id AND m.chain_code='TOY' AND m.role_code='READER' WHERE b.function_code IN ('VIEW','DOWNLOAD');

INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,chain_code,description) SELECT nextval('mp_menu_seq'),menu_id,menu_depth,menu_depth+1,'COMMON_AUTH_CHAINS','업무체인관리','PAGE','/common/authorization/chains',40,'Y','SYSTEM_ADMIN',chain_code,'문서 기반 권한관리' FROM mp_menu WHERE menu_code='COMMON_MANAGEMENT';

INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,chain_code,description) SELECT nextval('mp_menu_seq'),menu_id,menu_depth,menu_depth+1,'COMMON_AUTH_ROLES','역할관리','PAGE','/common/authorization/roles',50,'Y','SYSTEM_ADMIN',chain_code,'문서 기반 권한관리' FROM mp_menu WHERE menu_code='COMMON_MANAGEMENT';

INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,chain_code,description) SELECT nextval('mp_menu_seq'),menu_id,menu_depth,menu_depth+1,'COMMON_AUTH_FUNCTIONS','Function관리','PAGE','/common/authorization/functions',60,'Y','SYSTEM_ADMIN',chain_code,'문서 기반 권한관리' FROM mp_menu WHERE menu_code='COMMON_MANAGEMENT';

INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,chain_code,description) SELECT nextval('mp_menu_seq'),menu_id,menu_depth,menu_depth+1,'COMMON_AUTH_ROLE_MENUS','권한별 메뉴관리','PAGE','/common/authorization/role-menus',70,'Y','SYSTEM_ADMIN',chain_code,'문서 기반 권한관리' FROM mp_menu WHERE menu_code='COMMON_MANAGEMENT';

INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,chain_code,description) SELECT nextval('mp_menu_seq'),menu_id,menu_depth,menu_depth+1,'COMMON_AUTH_ROLE_FUNCTIONS','메뉴별 Function관리','PAGE','/common/authorization/role-functions',80,'Y','SYSTEM_ADMIN',chain_code,'문서 기반 권한관리' FROM mp_menu WHERE menu_code='COMMON_MANAGEMENT';

INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,chain_code,description) SELECT nextval('mp_menu_seq'),menu_id,menu_depth,menu_depth+1,'COMMON_AUTH_USERS','사용자별 역할관리','PAGE','/common/authorization/users',90,'Y','SYSTEM_ADMIN',chain_code,'문서 기반 권한관리' FROM mp_menu WHERE menu_code='COMMON_MANAGEMENT';

INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,chain_code,description) SELECT nextval('mp_menu_seq'),menu_id,menu_depth,menu_depth+1,'COMMON_AUTH_FAVORITES','사용자 즐겨찾기관리','PAGE','/common/authorization/favorites',100,'Y','SYSTEM_ADMIN',chain_code,'문서 기반 권한관리' FROM mp_menu WHERE menu_code='COMMON_MANAGEMENT';

COMMIT;
