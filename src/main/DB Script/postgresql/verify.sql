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

SELECT relname AS table_name, obj_description(oid, 'pg_class') AS table_comment
FROM pg_class
WHERE relnamespace = 'public'::regnamespace AND relkind = 'r' AND relname LIKE 'mp_%'
ORDER BY relname;
