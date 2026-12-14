# 무료 라이브러리

서버에서 직접 제공하는 고정 버전입니다. 유료 라이선스 키가 필요하지 않습니다.

| 라이브러리 | 버전 | 라이선스 | 용도 |
| --- | --- | --- | --- |
| TOAST UI Grid | 4.21.22 | MIT | 메뉴·권한·공통코드·악보·가계부 그리드 |
| Chart.js | 4.4.8 | MIT | 가계부 월별결산 차트 |
| Day.js | 1.11.13 | MIT | 공통 날짜 처리 |
| FullCalendar Standard | 6.1.15 | MIT | 일정 달력과 한국어 표시 |

라이선스 원문은 `src/main/webapp/resources/vendor`의 LICENSE 파일에 보관합니다. TOAST UI Grid의 사용 통계 전송은 `usageStatistics: false`로 비활성화했습니다.

공통 UI 유틸리티는 `resources/js/app-ui.js`이며 금액 표시, JSON/CSRF 요청, 그리드 생성 및 기존 폼 컨트롤 연결을 제공합니다.

가계부 스키마는 `src/main/DB Script/postgresql/schema.sql`에 포함되어 있습니다. 신규 설치 순서는 [DB 안내](src/main/DB%20Script/postgresql/README.md)를 따릅니다. 계좌·분류·거래·예산을 사용자별로 분리하며 계좌이체는 결산 수입·지출에서 제외합니다. 모든 금액은 원화 정수입니다. 카드 사용은 지출, 카드대금 납부는 은행→카드 계좌이체로 입력하면 중복 지출을 피할 수 있습니다. 계좌/분류는 미사용 처리로 과거 내역을 보존합니다. 초기 계좌·기본 분류는 최초 방문 시 생성되며 가상의 거래는 등록하지 않습니다.
