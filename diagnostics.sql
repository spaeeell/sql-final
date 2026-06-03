-- ДИАГНОСТИКА: ВЫЯВЛЕНИЕ 6 ТИПОВ АНОМАЛИЙ

-- Структурные ограничения
SELECT column_name, is_nullable, table_name
FROM information_schema.columns
WHERE column_name IN ('member_id', 'trainer_id', 'class_id', 'equipment_id', 'membership_id')
AND is_nullable = 'YES'
ORDER BY table_name;

-- Целостность данных (price)
SELECT column_name, is_nullable, data_type
FROM information_schema.columns
WHERE table_name = 'memberships' AND column_name = 'price';

-- Производительность (отсутствие индексов на FK)
SELECT conname as fk_name, conrelid::regclass as table_name
FROM pg_constraint
WHERE contype = 'f'
EXCEPT
SELECT indexname, tablename::regclass
FROM pg_indexes
WHERE schemaname = 'public';

-- Триггеры
SELECT trigger_name, event_object_table
FROM information_schema.triggers
WHERE event_object_table = 'members';

-- Представление active_members
SELECT definition FROM pg_views WHERE viewname = 'active_members';

-- Функция calculate_bmi (краевые случаи)
SELECT calculate_bmi(0, 0);
SELECT calculate_bmi(-70, 1.75);
SELECT calculate_bmi(70, 0);