-- ИСПРАВЛЕНИЕ ВСЕХ 6 АНОМАЛИЙ

-- NOT NULL на внешние ключи
ALTER TABLE memberships ALTER COLUMN member_id SET NOT NULL;
ALTER TABLE payments ALTER COLUMN member_id SET NOT NULL;
ALTER TABLE payments ALTER COLUMN membership_id SET NOT NULL;
ALTER TABLE visits ALTER COLUMN member_id SET NOT NULL;
ALTER TABLE class_bookings ALTER COLUMN member_id SET NOT NULL;
ALTER TABLE class_bookings ALTER COLUMN class_id SET NOT NULL;
ALTER TABLE group_classes ALTER COLUMN trainer_id SET NOT NULL;
ALTER TABLE trainer_schedule ALTER COLUMN trainer_id SET NOT NULL;
ALTER TABLE equipment_usage ALTER COLUMN member_id SET NOT NULL;
ALTER TABLE equipment_usage ALTER COLUMN equipment_id SET NOT NULL;

-- CHECK и NOT NULL на price
ALTER TABLE memberships ALTER COLUMN price SET NOT NULL;
ALTER TABLE memberships ADD CONSTRAINT memberships_price_check CHECK (price > 0);

-- Индексы на внешние ключи
CREATE INDEX idx_memberships_member_id ON memberships(member_id);
CREATE INDEX idx_payments_member_id ON payments(member_id);
CREATE INDEX idx_payments_membership_id ON payments(membership_id);
CREATE INDEX idx_visits_member_id ON visits(member_id);
CREATE INDEX idx_visits_trainer_id ON visits(trainer_id);
CREATE INDEX idx_class_bookings_member_id ON class_bookings(member_id);
CREATE INDEX idx_class_bookings_class_id ON class_bookings(class_id);
CREATE INDEX idx_group_classes_trainer_id ON group_classes(trainer_id);
CREATE INDEX idx_trainer_schedule_trainer_id ON trainer_schedule(trainer_id);
CREATE INDEX idx_equipment_usage_member_id ON equipment_usage(member_id);
CREATE INDEX idx_equipment_usage_equipment_id ON equipment_usage(equipment_id);

-- Триггеры для автообновления статуса членов
CREATE OR REPLACE FUNCTION update_member_status()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE members
    SET status = CASE
        WHEN EXISTS (
            SELECT 1 FROM memberships 
            WHERE member_id = COALESCE(NEW.member_id, OLD.member_id)
            AND end_date > CURRENT_DATE
        ) THEN 'active'
        ELSE 'blocked'
    END
    WHERE id = COALESCE(NEW.member_id, OLD.member_id);
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_member_status
AFTER INSERT OR UPDATE OR DELETE ON memberships
FOR EACH ROW
EXECUTE FUNCTION update_member_status();

CREATE TRIGGER trg_update_member_status_payment
AFTER INSERT OR UPDATE ON payments
FOR EACH ROW
EXECUTE FUNCTION update_member_status();

-- Пересоздание представления active_members
DROP VIEW active_members;

CREATE VIEW active_members AS
SELECT DISTINCT
    m.id,
    m.full_name,
    m.email,
    ms.type AS membership_type,
    ms.end_date,
    EXISTS (
        SELECT 1 FROM visits v 
        WHERE v.member_id = m.id 
        AND v.visit_datetime > CURRENT_DATE - INTERVAL '30 days'
    ) AS has_recent_visits
FROM members m
LEFT JOIN memberships ms ON m.id = ms.member_id AND ms.end_date > CURRENT_DATE
WHERE m.status = 'active'
  AND (ms.id IS NOT NULL OR EXISTS (
      SELECT 1 FROM visits v 
      WHERE v.member_id = m.id 
      AND v.visit_datetime > CURRENT_DATE - INTERVAL '30 days'
  ));

-- Исправление функции calculate_bmi
CREATE OR REPLACE FUNCTION calculate_bmi(weight_kg numeric, height_m numeric)
RETURNS numeric
LANGUAGE plpgsql
AS $$
BEGIN
    IF weight_kg IS NULL OR height_m IS NULL THEN
        RETURN NULL;
    END IF;
    IF weight_kg <= 0 OR height_m <= 0 THEN
        RETURN NULL;
    END IF;
    RETURN ROUND(weight_kg / (height_m * height_m), 2);
END;
$$;

-- дополнительные улучшения
ALTER TABLE trainer_schedule ALTER COLUMN day_of_week SET NOT NULL;
CREATE INDEX idx_visits_visit_datetime ON visits(visit_datetime);
ALTER TABLE payments ALTER COLUMN payment_date SET DEFAULT CURRENT_DATE;
