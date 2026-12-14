-- 신규 설치 전용: schema.sql → authorization-20261208.sql → 앱에서 회원가입 → seed.sql → 이 파일.
-- 기존 설치의 확장 스크립트는 아래 설정을 이미 생성한다. 운영 권한을 재설정하는 용도로 실행하지 않는다.
BEGIN;

UPDATE mp_button SET function_code=CASE WHEN button_code LIKE '%DOWNLOAD' THEN 'DOWNLOAD' WHEN button_code LIKE '%DELETE' THEN 'DELETE' WHEN button_code LIKE '%CREATE' THEN 'CREATE' WHEN button_code LIKE '%UPDATE' OR button_code LIKE '%EDIT' THEN 'UPDATE' WHEN button_code LIKE '%VIEW' THEN 'VIEW' ELSE 'SAVE' END WHERE function_code IS NULL;

INSERT INTO mp_auth_role_menu(chain_code,role_code,menu_id) SELECT 'TOY','READER',menu_id FROM mp_menu WHERE access_role='MEMBER' ON CONFLICT DO NOTHING;

INSERT INTO mp_auth_role_button(chain_code,role_code,menu_id,button_code) SELECT 'TOY','READER',b.menu_id,b.button_code FROM mp_button b JOIN mp_auth_role_menu m ON m.menu_id=b.menu_id AND m.chain_code='TOY' AND m.role_code='READER' WHERE b.function_code IN ('VIEW','DOWNLOAD') ON CONFLICT DO NOTHING;

INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,chain_code,description) SELECT nextval('mp_menu_seq'),menu_id,menu_depth,menu_depth+1,'COMMON_AUTH_CHAINS','업무체인관리','PAGE','/common/authorization/chains',40,'Y','SYSTEM_ADMIN',chain_code,'문서 기반 권한관리' FROM mp_menu WHERE menu_code='COMMON_MANAGEMENT' ON CONFLICT(menu_code) DO NOTHING;

INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,chain_code,description) SELECT nextval('mp_menu_seq'),menu_id,menu_depth,menu_depth+1,'COMMON_AUTH_ROLES','역할관리','PAGE','/common/authorization/roles',50,'Y','SYSTEM_ADMIN',chain_code,'문서 기반 권한관리' FROM mp_menu WHERE menu_code='COMMON_MANAGEMENT' ON CONFLICT(menu_code) DO NOTHING;

INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,chain_code,description) SELECT nextval('mp_menu_seq'),menu_id,menu_depth,menu_depth+1,'COMMON_AUTH_FUNCTIONS','Function관리','PAGE','/common/authorization/functions',60,'Y','SYSTEM_ADMIN',chain_code,'문서 기반 권한관리' FROM mp_menu WHERE menu_code='COMMON_MANAGEMENT' ON CONFLICT(menu_code) DO NOTHING;

INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,chain_code,description) SELECT nextval('mp_menu_seq'),menu_id,menu_depth,menu_depth+1,'COMMON_AUTH_ROLE_MENUS','권한별 메뉴관리','PAGE','/common/authorization/role-menus',70,'Y','SYSTEM_ADMIN',chain_code,'문서 기반 권한관리' FROM mp_menu WHERE menu_code='COMMON_MANAGEMENT' ON CONFLICT(menu_code) DO NOTHING;

INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,chain_code,description) SELECT nextval('mp_menu_seq'),menu_id,menu_depth,menu_depth+1,'COMMON_AUTH_ROLE_FUNCTIONS','메뉴별 Function관리','PAGE','/common/authorization/role-functions',80,'Y','SYSTEM_ADMIN',chain_code,'문서 기반 권한관리' FROM mp_menu WHERE menu_code='COMMON_MANAGEMENT' ON CONFLICT(menu_code) DO NOTHING;

INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,chain_code,description) SELECT nextval('mp_menu_seq'),menu_id,menu_depth,menu_depth+1,'COMMON_AUTH_USERS','사용자별 역할관리','PAGE','/common/authorization/users',90,'Y','SYSTEM_ADMIN',chain_code,'문서 기반 권한관리' FROM mp_menu WHERE menu_code='COMMON_MANAGEMENT' ON CONFLICT(menu_code) DO NOTHING;

INSERT INTO mp_menu(menu_id,parent_id,parent_depth,menu_depth,menu_code,menu_name,menu_type,menu_url,sort_order,enabled_yn,access_role,chain_code,description) SELECT nextval('mp_menu_seq'),menu_id,menu_depth,menu_depth+1,'COMMON_AUTH_FAVORITES','사용자 즐겨찾기관리','PAGE','/common/authorization/favorites',100,'Y','SYSTEM_ADMIN',chain_code,'문서 기반 권한관리' FROM mp_menu WHERE menu_code='COMMON_MANAGEMENT' ON CONFLICT(menu_code) DO NOTHING;

COMMIT;
