-- ПРОВЕРКА РЕЗУЛЬТАТОВ ИСПРАВЛЕНИЙ

-- Проверка NOT NULL (должно быть 0 строк)
SELECT column_name, is_nullable
FROM information_schema.columns
WHERE table_name = 'memberships' AND column_name = 'member_id';

-- Проверка индексов
SELECT indexname, tablename 
FROM pg_indexes 
WHERE schemaname = 'public' AND indexname LIKE 'idx_%'
ORDER BY indexname;

-- Проверка триггеров
SELECT trigger_name, event_object_table 
FROM information_schema.triggers;

-- Проверка функции calculate_bmi
SELECT calculate_bmi(70, 1.75);
SELECT calculate_bmi(0, 0);
SELECT calculate_bmi(-70, 1.75);

-- Проверка представления
SELECT * FROM active_members LIMIT 5;