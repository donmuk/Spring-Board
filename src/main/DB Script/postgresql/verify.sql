-- Read-only verification. Connect to board / public before running.
SELECT current_database() AS database_name, current_user AS database_user,
       current_schema() AS schema_name, version() AS engine;

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
ORDER BY table_name;

SELECT 'menus' AS item, COUNT(*) AS rows FROM mp_menu
UNION ALL SELECT 'button_definitions', COUNT(*) FROM mp_button
UNION ALL SELECT 'code_groups', COUNT(*) FROM mp_code_master
UNION ALL SELECT 'code_details', COUNT(*) FROM mp_code_detail
UNION ALL SELECT 'chord_sheets', COUNT(*) FROM mp_chord_sheet;

-- Fresh install: 30 application tables, 34 menus, 22 buttons, 7 authorization menus.
-- Counts can grow after administrators add their own settings.
SELECT 'authorization_tables' AS item, COUNT(*) AS rows
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE' AND table_name LIKE 'mp_auth_%'
UNION ALL SELECT 'authorization_menus', COUNT(*) FROM mp_menu WHERE menu_code LIKE 'COMMON_AUTH_%'
UNION ALL SELECT 'chains', COUNT(*) FROM mp_auth_chain
UNION ALL SELECT 'roles', COUNT(*) FROM mp_auth_role
UNION ALL SELECT 'functions', COUNT(*) FROM mp_auth_function
UNION ALL SELECT 'reader_menus', COUNT(*) FROM mp_auth_role_menu WHERE chain_code = 'TOY' AND role_code = 'READER'
UNION ALL SELECT 'reader_buttons', COUNT(*) FROM mp_auth_role_button WHERE chain_code = 'TOY' AND role_code = 'READER';

SELECT relname AS table_name, obj_description(oid, 'pg_class') AS table_comment
FROM pg_class
WHERE relnamespace = 'public'::regnamespace AND relkind = 'r' AND relname LIKE 'mp_%'
ORDER BY relname;
