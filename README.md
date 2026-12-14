# Toy Project / Spring-Board

Java 8, Spring MVC, MyBatis, PostgreSQL 기반 개인 관리 웹 애플리케이션입니다.

- 게시판(MEMO), 첨부파일·댓글, 회원정보 관리
- 코드악보 검색·등록·키 조절, 최대 10개 작업 탭
- DB 기반 3단 메뉴, 사용자별 메뉴·버튼권한, 공통코드 master/detail
- 수입·지출·계좌이체·월별예산·결산, 일정 달력·할 일·반복일정
- 무료 TOAST UI Grid, Chart.js, Day.js, FullCalendar Standard

## 실행 환경

- Java 8+, Maven, Tomcat 9, PostgreSQL 17
- 현재 개발 서버: `http://localhost:8083/`
- 현재 DB: `127.0.0.1:5432`, DB `board`, 계정 `board`, 스키마 `public`
- PostgreSQL 설치 위치: `D:/IDE_HOME/DB_HOME/PostgreSQL/17`
- 현재 사용자 로그인 시 PostgreSQL 자동 시작. Windows 시스템 서비스는 아닙니다.

연결정보는 소스 밖의 `~/.spring-board/database.properties`에서 읽습니다. Windows에서는 `%USERPROFILE%/.spring-board/database.properties`입니다. 형식은 [설정 예시](src/main/resources/database-postgresql.properties.example)를 참고하세요. 비밀번호와 실제 접속설정은 커밋하지 않습니다.

`SPRING_BOARD_DB_URL`, `SPRING_BOARD_DB_USER`, `SPRING_BOARD_DB_PASSWORD` 환경변수 또는 동일한 JVM `-D` 값으로 재정의할 수 있습니다. DB 연결은 초기 2개·최대 12개의 커넥션 풀을 재사용합니다.

## 새 DB 구성

PostgreSQL 계정과 빈 `board` DB를 먼저 생성하고, 해당 DB의 소유 계정으로 연결합니다. 초기화 SQL은 [PostgreSQL 스크립트 안내](src/main/DB%20Script/postgresql/README.md)를 따르세요.

1. `schema.sql`: 21개 테이블, 제약조건, 인덱스, 시퀀스, 테이블·컬럼 주석 생성
2. `authorization-20261208.sql`: 권한관리 테이블 9개와 업무체인·Function 기준정보 생성
3. Spring-Board를 실행하고 회원가입 화면에서 자신의 계정을 등록
4. SQL 세션에서 `SET spring_board.bootstrap_user = '등록한_아이디';` 실행
5. 같은 세션에서 `seed.sql` 실행: 메뉴·버튼·기본 공통코드·직접 만든 연습용 악보와 초기 관리자 권한 구성
6. `authorization-initial-data.sql`로 기본 메뉴에 권한관리 화면과 조회 역할을 연결
7. `verify.sql`로 스키마 및 초기 데이터 확인

초기 데이터에는 실제 회원정보·비밀번호 해시·게시글·첨부파일·가계부·일정이 없습니다. 기존 설정 테이블에 데이터가 있으면 seed는 중단하며 덮어쓰지 않습니다. 운영 DB에 초기화 SQL을 반복 적용하지 마세요.

## 빌드와 검사

```text
mvn package
node src/test/js/chord-sheet-core.test.js
node src/test/js/common-code-grid.test.js
node src/test/js/grid-alignment.test.js
node src/test/js/workspace-tab-policy.test.js
node src/test/js/workspace-tabs.test.js
```

Maven 빌드에는 DB 접속이 필요 없는 컨트롤러·권한 테스트가 포함됩니다. 실제 PostgreSQL 통합 검증은 `tools/db/PostgresIntegrationCheck.java`를 기존 관리자 아이디 인자와 함께 실행합니다. 검증 데이터는 모두 롤백합니다. 실행 클래스패스에는 `target/classes`, WAR의 라이브러리, 컴파일한 `tools/db` 클래스가 필요합니다.

## DB 도구

| 파일 | 용도 |
| --- | --- |
| `PostgresMigration.java`, `OracleSourceConnection.java` | 선택적 Oracle → 빈 PostgreSQL DB 이전. Oracle은 읽기 전용이며 데이터·행 수·해시 검증 후 대상만 커밋 |
| `PostgresDataScripts.java seed <new-file.sql>` | 공개 허용 초기 데이터만 생성 |
| `PostgresDataScripts.java backup <.local/path/data.sql>` | 전체 데이터 INSERT·시퀀스 상태와 검증 manifest를 비공개 로컬 파일로 생성 |
| `PostgresScriptCheck.java <schema.sql> <data.sql>` | 새 임시 검증 DB에서 SQL 복원 및 행 수·해시 검사 후 해당 임시 DB만 정리 |
| `PostgresIntegrationCheck.java <admin-id>` | PostgreSQL 기준 주요 업무와 게시글·첨부·댓글 통합 검증 |
| `PostgresPermissionCheck.java <admin-id>` | 역할·메뉴·버튼·기간·즐겨찾기 권한 시나리오 검사 후 롤백 |

신규 설치 SQL 전체 검증은 `PostgresScriptCheck <schema.sql> <seed.sql> <authorization-20261208.sql> <authorization-initial-data.sql>` 순서로 실행합니다. seed 행 수를 먼저 확인한 뒤 권한관리 초기 데이터를 적용하며, 임시 DB만 생성·삭제합니다.

도구는 환경변수·JVM 속성 또는 사용자 전용 연결설정을 사용합니다. Oracle 이전 때만 별도로 확보한 Oracle JDBC 드라이버와 비공개 Oracle 설정이 필요하며, 드라이버와 접속설정은 저장소·WAR에 넣지 않습니다. `PostgresScriptCheck`는 현재 PC의 비공개 `~/.spring-board/postgres-admin.password`를 사용해 검증용 임시 DB를 만듭니다. 다른 서버에서는 별도 검증 환경에서 실행하세요.

## 로컬 실데이터 백업

전체 실데이터는 `.local/backups/<일시>/`에 `schema.sql`, `data.sql`, `data.sql.manifest.tsv`로 보관합니다. 이 폴더는 Git 제외 대상입니다. `data.sql`에는 비밀번호 해시와 개인 데이터가 포함되므로 공개하거나 커밋하지 않습니다.

복원은 빈 DB에 백업의 `schema.sql` → `data.sql` 순서로 실행합니다. 공개용 `seed.sql`과 함께 실행하지 않습니다. 첨부파일 실제 바이트는 기존 파일 저장 폴더에 있으므로 해당 폴더는 별도로 백업해야 합니다.

## 저장소 정리 범위

`target/`, Oracle JDBC 바이너리·이전 완료한 Oracle DDL은 Git 추적에서 제외합니다. 중복 실행 JAR, 이전 완료한 검증 도구·과거 DB 연결 테스트, 미참조 JSP·CSS·JS와 불필요한 Maven 의존성·실행 설정은 제거했습니다. 개인 백업과 실행 중인 서버는 보존합니다. Maven 프로젝트 파일, 사용 중인 JSP·CSS·공통 JS와 무료 라이브러리·라이선스는 유지합니다. 과거 커밋 이력은 재작성하지 않습니다.

## 시스템 권한관리 확장

공통관리에서 업무체인, 역할, Function, 권한별 메뉴, 메뉴별 Function, 사용자별 역할·기간·체인 참여 및 즐겨찾기를 관리합니다. 기존 회원은 LEGACY 기본 접근을 유지하며 ROLE 적용을 선택한 사용자부터 역할 허용 목록으로 제한합니다. 기존 설치는 데이터 백업 후 `authorization-20261208.sql`만 한 번 적용합니다. 화면·관계·운영 절차는 [권한관리 적용 안내](docs/authorization-management.md)를 참고하세요.
