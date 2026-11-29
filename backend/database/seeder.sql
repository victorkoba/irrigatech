-- ====================================================================
-- 🌱 IRRIGATECH — DATABASE SEEDER (POSTGRESQL - SPRINT 3 FINAL)
-- ====================================================================

BEGIN;

TRUNCATE TABLE iot_devices CASCADE;
TRUNCATE TABLE monthly_consumption_history CASCADE;
TRUNCATE TABLE irrigation_schedules CASCADE;
TRUNCATE TABLE sector_monitoring_snapshots CASCADE;
TRUNCATE TABLE dashboard_hourly_snapshots CASCADE;
TRUNCATE TABLE weekly_consumption CASCADE;
TRUNCATE TABLE productivity_metrics CASCADE;
TRUNCATE TABLE irrigation_events CASCADE;
TRUNCATE TABLE sensor_readings CASCADE;
TRUNCATE TABLE alerts CASCADE;
TRUNCATE TABLE sectors CASCADE;
TRUNCATE TABLE automation_settings CASCADE;
TRUNCATE TABLE users CASCADE;

-- 1. Usuários Padrão (Senha: 123456)
INSERT INTO users (name, email, password_hash, role) VALUES
('Victor Koba', 'victor@gmail.com', '$2b$10$iCAmiKUfYuCnsZqcu9xeVO0wPMhAzVDHR4RNPI0H0e2ALNUiHZ2F2', 'ADMIN'),
('Operador IrrigaTech', 'operador@irrigatech.com', '$2b$10$iCAmiKUfYuCnsZqcu9xeVO0wPMhAzVDHR4RNPI0H0e2ALNUiHZ2F2', 'Operador');

-- 2. Configurações de Automação
INSERT INTO automation_settings (
    is_system_active,
    operation_mode,
    min_moisture_trigger,
    max_moisture_cutoff,
    next_irrigation_time,
    next_irrigation_sectors,
    daily_progress_pct
) VALUES (
    TRUE,
    'Automático',
    30.00,
    75.00,
    '14:30',
    'Setor B, Setor D',
    65.00
);

-- 3. Setores Agrícolas
INSERT INTO sectors (id, name, region, crop, status, is_enabled, ideal_moisture, min_moisture_trigger, max_moisture_cutoff, flow_rate, energy_consumption, moisture, temperature, alert_message, last_activated_at, activation_reason) VALUES
('setor_a', 'Setor A', 'Norte', 'Soja', 'irrigating', TRUE, 60.00, 35.00, 75.00, 45.00, 42.00, 45.00, 28.00, NULL, NOW() - INTERVAL '45 minutes', 'Acionamento Automático: Umidade abaixo da ideal (45% < 60%)'),
('setor_b', 'Setor B', 'Leste', 'Milho', 'idle', TRUE, 60.00, 35.00, 75.00, 0.00, 0.00, 60.00, 26.50, NULL, NULL, NULL),
('setor_c', 'Setor C', 'Sul', 'Café Especial', 'error', TRUE, 60.00, 35.00, 75.00, 0.00, 0.00, 18.00, 31.00, 'Vazamento Detectado na Linha Principal', NULL, NULL),
('setor_d', 'Setor D', 'Oeste', 'Algodão', 'idle', TRUE, 50.00, 30.00, 75.00, 0.00, 0.00, 52.00, 27.00, NULL, NULL, NULL),
('setor_e', 'Setor E', 'Central', 'Feijão Irrigado', 'idle', TRUE, 55.00, 30.00, 75.00, 0.00, 0.00, 58.00, 26.00, NULL, NULL, NULL);

-- 4. Dispositivos IoT
INSERT INTO iot_devices (id, name, device_type, model, sector_id, status, last_communication) VALUES
('iot_esp32_a01', 'Nó Sensor Solo & Clima A-01', 'SENSOR_SOLO', 'ESP32-WROOM + Sonda Capacitiva', 'setor_a', 'ONLINE', NOW() - INTERVAL '5 minutes'),
('iot_valv_a01', 'Atuador Válvula Solenoide A-01', 'ATUADOR_VALVULA', 'Solenoide Industrial 24V', 'setor_a', 'ONLINE', NOW() - INTERVAL '5 minutes'),
('iot_esp32_b01', 'Nó Sensor Solo & Clima B-01', 'SENSOR_SOLO', 'ESP32-WROOM + DHT22', 'setor_b', 'ONLINE', NOW() - INTERVAL '8 minutes'),
('iot_esp32_c01', 'Sensor de Fluxo e Pressão C-01', 'SENSOR_CLIMA', 'ESP32 + YF-S201', 'setor_c', 'FAILURE', NOW() - INTERVAL '45 minutes'),
('iot_esp32_d01', 'Estação Pluviométrica D-01', 'SENSOR_CLIMA', 'ESP32 + Pluviômetro Basculante', 'setor_d', 'ONLINE', NOW() - INTERVAL '10 minutes');

-- 5. Agendamentos de Irrigação
INSERT INTO irrigation_schedules (id, scheduled_time, sector_ids, sectors_label, is_active) VALUES
('sched_default_1', '14:30', '["setor_b","setor_d"]', 'Setor B, Setor D', TRUE),
('sched_default_2', '06:00', '["ALL"]', 'Todos os Setores', TRUE);

-- 6. Série Temporal de Leituras de Sensores
INSERT INTO sensor_readings (sector_id, moisture, temperature, air_humidity, precipitation, water_consumption, energy_consumption, efficiency, recorded_at) VALUES
('setor_a', 32.0, 22.0, 75.0, 0.0, 38.0, 36.0, 93.0, NOW() - INTERVAL '24 hours'),
('setor_a', 33.5, 21.5, 76.0, 0.0, 39.0, 37.0, 93.0, NOW() - INTERVAL '21 hours'),
('setor_a', 35.0, 23.0, 72.0, 0.0, 40.0, 38.0, 94.0, NOW() - INTERVAL '18 hours'),
('setor_a', 38.0, 25.5, 68.0, 0.0, 42.0, 39.0, 94.0, NOW() - INTERVAL '15 hours'),
('setor_a', 42.0, 27.0, 64.0, 0.0, 44.0, 41.0, 94.0, NOW() - INTERVAL '12 hours'),
('setor_a', 50.0, 29.0, 60.0, 0.0, 46.0, 43.0, 95.0, NOW() - INTERVAL '9 hours'),
('setor_a', 55.0, 30.5, 56.0, 0.0, 48.0, 45.0, 94.0, NOW() - INTERVAL '6 hours'),
('setor_a', 48.0, 29.0, 61.0, 1.5, 45.0, 42.0, 94.0, NOW() - INTERVAL '3 hours'),
('setor_a', 45.0, 28.0, 65.0, 2.0, 45.0, 42.0, 94.0, NOW());

-- 7. Histórico de Eventos de Irrigação
INSERT INTO irrigation_events (sector_id, start_time, end_time, duration_minutes, water_volume_m3, triggered_by) VALUES
('setor_a', NOW() - INTERVAL '2 days' - INTERVAL '4 hours', NOW() - INTERVAL '2 days', 240, 180.00, 'Automático'),
('setor_b', NOW() - INTERVAL '1 day' - INTERVAL '3 hours', NOW() - INTERVAL '1 day', 180, 135.00, 'Automático'),
('setor_d', NOW() - INTERVAL '18 hours', NOW() - INTERVAL '15 hours', 180, 120.00, 'Agendamento'),
('setor_e', NOW() - INTERVAL '12 hours', NOW() - INTERVAL '10 hours', 120, 90.00, 'Manual'),
('setor_a', NOW() - INTERVAL '1 hour', NULL, 60, 45.00, 'Automático');

-- 8. Histórico Mensal de Consumo e Tarifas
INSERT INTO monthly_consumption_history (month_key, month_label, water_consumed_m3, energy_consumed_kwh, water_tariff_brl, energy_tariff_brl) VALUES
('2026-04', 'Abr/26', 1850.00, 1620.00, 3.85, 0.78),
('2026-05', 'Mai/26', 1720.00, 1510.00, 3.85, 0.78),
('2026-06', 'Jun/26', 1610.00, 1420.00, 3.85, 0.78),
('2026-07', 'Jul/26', 1540.00, 1360.00, 3.85, 0.78),
('2026-08', 'Ago/26', 1490.00, 1290.00, 3.85, 0.78),
('2026-09', 'Set/26', 1420.00, 1240.00, 3.85, 0.78),
('2026-10', 'Out/26', 1120.00, 995.00, 3.85, 0.78);

-- 9. Métricas de Produtividade (Sacas/ha)
INSERT INTO productivity_metrics (plot_label, current_cycle_yield, previous_cycle_yield, crop, year) VALUES
('Talhão A', 68.0, 60.0, 'Soja', 2026),
('Talhão B', 74.0, 64.0, 'Milho', 2026),
('Talhão C', 56.0, 52.0, 'Café', 2026),
('Talhão D', 78.0, 68.0, 'Algodão', 2026),
('Talhão E', 62.0, 55.0, 'Feijão', 2026);

-- 10. Comparativo Semanal de Consumo de Água
INSERT INTO weekly_consumption (sector_name, previous_week_m3, current_week_m3, variation_pct, is_decrease) VALUES
('Setor A', 120.00, 105.00, -12.50, TRUE),
('Setor B', 95.00, 102.00, 7.30, FALSE),
('Setor C', 150.00, 148.00, -1.30, TRUE),
('Setor D', 110.00, 98.00, -10.90, TRUE),
('Setor E', 85.00, 80.00, -5.80, TRUE);

COMMIT;
