-- ====================================================================
-- 🌱 IRRIGATECH — BANCO DE DADOS COMPLETO (POSTGRESQL - SPRINT 3 FINAL)
-- ====================================================================
-- Compatível com PostgreSQL 14+, DBeaver, pgAdmin 4, psql e Docker
-- Contempla todas as 15 estruturas relacionais das Migrations 001 a 008
-- ====================================================================

BEGIN;

-- 1. Limpeza preventiva de estruturas existentes
DROP TABLE IF EXISTS iot_devices CASCADE;
DROP TABLE IF EXISTS monthly_consumption_history CASCADE;
DROP TABLE IF EXISTS irrigation_schedules CASCADE;
DROP TABLE IF EXISTS sector_monitoring_snapshots CASCADE;
DROP TABLE IF EXISTS dashboard_hourly_snapshots CASCADE;
DROP TABLE IF EXISTS system_features CASCADE;
DROP TABLE IF EXISTS system_metadata CASCADE;
DROP TABLE IF EXISTS weekly_consumption CASCADE;
DROP TABLE IF EXISTS productivity_metrics CASCADE;
DROP TABLE IF EXISTS irrigation_events CASCADE;
DROP TABLE IF EXISTS sensor_readings CASCADE;
DROP TABLE IF EXISTS alerts CASCADE;
DROP TABLE IF EXISTS sectors CASCADE;
DROP TABLE IF EXISTS automation_settings CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- 2.1 Metadados e Descrições Oficiais do Sistema
CREATE TABLE system_metadata (
    id SERIAL PRIMARY KEY,
    summary_description TEXT NOT NULL,
    expected_benefits TEXT NOT NULL,
    detailed_description TEXT NOT NULL,
    status_card_description TEXT NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 2.2 Catálogo de Funcionalidades Salvas no Banco
CREATE TABLE system_features (
    id VARCHAR(50) PRIMARY KEY,
    module VARCHAR(50) NOT NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 2.3 Tabela de Usuários e Controle de Níveis de Acesso (RF13, RF20, RNF05, RN06, RN11)
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(50) NOT NULL DEFAULT 'Operador' CHECK (role IN ('ADMIN', 'Operador')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE UNIQUE INDEX idx_users_single_master_admin ON users (role) WHERE role = 'ADMIN';

-- 2.4 Configurações Gerais de Automação (RF05, RF06, RF07, RF15)
CREATE TABLE automation_settings (
    id SERIAL PRIMARY KEY,
    is_system_active BOOLEAN NOT NULL DEFAULT TRUE,
    operation_mode VARCHAR(20) NOT NULL DEFAULT 'Automático', -- 'Automático' ou 'Manual'
    min_moisture_trigger NUMERIC(5, 2) NOT NULL DEFAULT 30.00,
    max_moisture_cutoff NUMERIC(5, 2) NOT NULL DEFAULT 75.00,
    next_irrigation_time VARCHAR(10) DEFAULT '14:30',
    next_irrigation_sectors VARCHAR(150) DEFAULT 'Setores B e D (Milho)',
    daily_progress_pct NUMERIC(5, 2) DEFAULT 65.00,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 2.5 Setores e Áreas Agrícolas Monitoradas (RF08, RF10, RF15, RN01, RN02, RN09)
CREATE TABLE sectors (
    id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    region VARCHAR(50) NOT NULL,
    crop VARCHAR(100) DEFAULT 'Milho',
    status VARCHAR(20) NOT NULL DEFAULT 'idle', -- 'irrigating', 'idle', 'error'
    is_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    ideal_moisture NUMERIC(5, 2) NOT NULL DEFAULT 60.00,
    min_moisture_trigger NUMERIC(5, 2) NOT NULL DEFAULT 35.00,
    max_moisture_cutoff NUMERIC(5, 2) NOT NULL DEFAULT 75.00,
    flow_rate NUMERIC(6, 2) NOT NULL DEFAULT 0.00, -- m³/h
    energy_consumption NUMERIC(8, 2) NOT NULL DEFAULT 35.00, -- kWh
    moisture NUMERIC(5, 2) NOT NULL DEFAULT 45.00, -- %
    temperature NUMERIC(5, 2) NOT NULL DEFAULT 28.00, -- °C
    water_alert_threshold NUMERIC(8, 2) NOT NULL DEFAULT 80.00,
    energy_alert_threshold NUMERIC(8, 2) NOT NULL DEFAULT 100.00,
    temperature_alert_threshold NUMERIC(5, 2) NOT NULL DEFAULT 35.00,
    alert_message VARCHAR(255),
    last_activated_at TIMESTAMP WITH TIME ZONE,
    activation_reason VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 2.6 Dispositivos IoT e Monitoramento de Falhas de Sensores (RF14, RF19)
CREATE TABLE iot_devices (
    id VARCHAR(64) PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    device_type VARCHAR(50) NOT NULL DEFAULT 'SENSOR_SOLO',
    model VARCHAR(80) NOT NULL DEFAULT 'ESP32 + Capacitivo v2',
    sector_id VARCHAR(50) NOT NULL REFERENCES sectors(id) ON DELETE CASCADE,
    status VARCHAR(30) NOT NULL DEFAULT 'ONLINE', -- 'ONLINE', 'OFFLINE', 'FAILURE'
    last_communication TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 2.7 Leituras Telemétricas de Sensores IoT em Tempo Real e Histórico (RF01, RF02, RF03, RF04, RF09, RF18)
CREATE TABLE sensor_readings (
    id BIGSERIAL PRIMARY KEY,
    sector_id VARCHAR(50) NOT NULL REFERENCES sectors(id) ON DELETE CASCADE,
    moisture NUMERIC(5, 2) NOT NULL,
    temperature NUMERIC(5, 2) NOT NULL,
    air_humidity NUMERIC(5, 2) NOT NULL DEFAULT 65.00,
    precipitation NUMERIC(5, 2) NOT NULL DEFAULT 0.00,
    water_consumption NUMERIC(8, 2) NOT NULL DEFAULT 45.00,
    energy_consumption NUMERIC(8, 2) NOT NULL DEFAULT 42.00,
    efficiency NUMERIC(5, 2) NOT NULL DEFAULT 94.00,
    recorded_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_sensor_readings_sector_time ON sensor_readings(sector_id, recorded_at DESC);

-- 2.8 Alertas Operacionais e Condicionais (RF19, RNF04, RNF07)
CREATE TABLE alerts (
    id VARCHAR(50) PRIMARY KEY,
    sector_id VARCHAR(50) REFERENCES sectors(id) ON DELETE SET NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    severity VARCHAR(20) NOT NULL DEFAULT 'warning', -- 'critical', 'warning', 'info'
    metric_type VARCHAR(30) DEFAULT 'threshold',
    water_value NUMERIC(8, 2),
    energy_value NUMERIC(8, 2),
    temperature_value NUMERIC(5, 2),
    is_resolved BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 2.9 Snapshot Horário da Dashboard (1 em 1 hora, estático por 59 min)
CREATE TABLE dashboard_hourly_snapshots (
    id SERIAL PRIMARY KEY,
    avg_water_consumption NUMERIC(8, 2) NOT NULL DEFAULT 45.00,
    avg_energy_consumption NUMERIC(8, 2) NOT NULL DEFAULT 42.00,
    avg_temperature NUMERIC(5, 2) NOT NULL DEFAULT 27.50,
    avg_moisture NUMERIC(5, 2) NOT NULL DEFAULT 48.00,
    avg_efficiency NUMERIC(5, 2) NOT NULL DEFAULT 94.00,
    water_trend VARCHAR(80) DEFAULT 'Média consolidada (última 1h)',
    energy_trend VARCHAR(80) DEFAULT 'Média consolidada (última 1h)',
    efficiency_trend VARCHAR(80) DEFAULT 'Ciclo de 60 min (estático por 59 min)',
    samples_count INT NOT NULL DEFAULT 1,
    window_start TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT (NOW() - INTERVAL '1 hour'),
    window_end TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    calculated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    next_update_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT (NOW() + INTERVAL '1 hour')
);

-- 2.10 Snapshots de Janelas de Monitoramento por Setor (1h e 10min)
CREATE TABLE sector_monitoring_snapshots (
    sector_id VARCHAR(50) PRIMARY KEY REFERENCES sectors(id) ON DELETE CASCADE,
    avg_moisture_1h NUMERIC(5, 2),
    avg_energy_1h NUMERIC(8, 2),
    hourly_samples_count INT DEFAULT 0,
    hourly_calculated_at TIMESTAMP WITH TIME ZONE,
    hourly_next_update_at TIMESTAMP WITH TIME ZONE,
    avg_temperature_10m NUMERIC(5, 2),
    avg_precipitation_10m NUMERIC(5, 2),
    ten_min_samples_count INT DEFAULT 0,
    ten_min_calculated_at TIMESTAMP WITH TIME ZONE,
    ten_min_next_update_at TIMESTAMP WITH TIME ZONE
);

-- 2.11 Múltiplos Agendamentos de Irrigação
CREATE TABLE irrigation_schedules (
    id VARCHAR(64) PRIMARY KEY,
    scheduled_time VARCHAR(10) NOT NULL,
    sector_ids TEXT NOT NULL DEFAULT '["ALL"]',
    sectors_label VARCHAR(255) NOT NULL DEFAULT 'Todos os Setores',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 2.12 Histórico Mensal de Consumo Hídrico, Energia e Tarifas para Economia e ROI (RF16, RF24, RNF17)
CREATE TABLE monthly_consumption_history (
    id SERIAL PRIMARY KEY,
    month_key VARCHAR(7) NOT NULL UNIQUE,
    month_label VARCHAR(20) NOT NULL,
    water_consumed_m3 NUMERIC(12, 2) NOT NULL DEFAULT 0,
    energy_consumed_kwh NUMERIC(12, 2) NOT NULL DEFAULT 0,
    water_tariff_brl NUMERIC(8, 2) NOT NULL DEFAULT 3.85,
    energy_tariff_brl NUMERIC(8, 2) NOT NULL DEFAULT 0.78,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 2.13 Histórico e Auditoria de Eventos de Irrigação (RF11, RF12, RF17, RNF14, RN07, RN08)
CREATE TABLE irrigation_events (
    id SERIAL PRIMARY KEY,
    sector_id VARCHAR(50) NOT NULL REFERENCES sectors(id) ON DELETE CASCADE,
    start_time TIMESTAMP WITH TIME ZONE NOT NULL,
    end_time TIMESTAMP WITH TIME ZONE,
    duration_minutes INT,
    water_volume_m3 NUMERIC(8, 2) DEFAULT 0.00,
    triggered_by VARCHAR(120) DEFAULT 'Automático'
);

-- 2.14 Métricas de Produtividade Agrícola (Sacas/ha) (RF21, RF22)
CREATE TABLE productivity_metrics (
    id SERIAL PRIMARY KEY,
    plot_label VARCHAR(50) NOT NULL,
    current_cycle_yield NUMERIC(6, 2) NOT NULL,
    previous_cycle_yield NUMERIC(6, 2) NOT NULL,
    crop VARCHAR(100) DEFAULT 'Milho',
    year INT DEFAULT 2026
);

-- 2.15 Comparativo Semanal de Consumo Hídrico (RF12, RF16)
CREATE TABLE weekly_consumption (
    id SERIAL PRIMARY KEY,
    sector_name VARCHAR(50) NOT NULL,
    previous_week_m3 NUMERIC(8, 2) NOT NULL,
    current_week_m3 NUMERIC(8, 2) NOT NULL,
    variation_pct NUMERIC(5, 2) NOT NULL,
    is_decrease BOOLEAN NOT NULL DEFAULT TRUE
);

-- ====================================================================
-- 3. DADOS INICIAIS (SEED / DML)
-- ====================================================================

INSERT INTO system_metadata (id, summary_description, expected_benefits, detailed_description, status_card_description)
VALUES (
    1,
    'Clientes corporativos no segmento agrícola enfrentam dificuldades em controlar o uso eficiente da água e energia, pois o manejo é feito com base em monitoramento manual. Isso ocasiona desperdício de água, custos crescentes de energia elétrica, baixa precisão na irrigação que compromete a produtividade e dificuldade em mensurar resultados com base em dados concretos.',
    'Monitoramento da umidade do solo e variáveis climáticas em tempo real; Acionamento inteligente e automático; Geração de relatórios automáticos de economia de água, energia e produtividade; Controle remoto via aplicativo mobile, dispensando deslocamentos até o campo; Garantia de conformidade ambiental, facilitando certificações e acesso a linhas de crédito rural sustentáveis.',
    'Empresas agrícolas com sistemas de irrigação manuais enfrentam altos custos operacionais e desperdício de recursos naturais por falta de automação e monitoramento inteligente. Elas precisam de uma solução acessível e integrada que otimize o uso de água e energia, aumente a produtividade e garanta conformidade ambiental.',
    'Estado em que o controle de irrigação está definido pelo cliente.'
);

INSERT INTO system_features (id, module, title, description, is_active) VALUES
('feat_status_geral', 'Dashboard', 'Status Geral do Sistema', 'Exibe se o sistema está Ativo ou Suspenso, representando o estado em que o controle de irrigação foi definido pelo cliente.', TRUE),
('feat_alertas_condicionais', 'Dashboard', 'Alertas de Consumo e Temperatura', 'Exibe alertas na Dashboard exclusivamente quando algum setor monitorado apresentar valores muito altos de consumo de água, energia elétrica e/ou temperatura.', TRUE),
('feat_proxima_irrigacao', 'Dashboard / Controle', 'Próxima Irrigação Agendada', 'Resgata do banco de dados o próximo horário e setores programados para irrigação, configurados na aba de Controle.', TRUE),
('feat_cards_media_horaria', 'Dashboard / Monitoramento', 'Cards de Média Consolidada (1 em 1 hora)', 'Resgata do banco de dados as leituras geradas pelo monitoramento (script Python) a cada 1 hora, calcula a média do período e mantém os indicadores estáticos durante os 59 minutos seguintes.', TRUE),
('feat_monitoramento_janelas', 'Monitoramento', 'Janelas de Agregação (1h e 10min) e Consumo de Energia', 'Umidade do solo e Consumo de Energia calculam a média de 1 em 1 hora; Temperatura e Precipitação calculam a média de 10 em 10 minutos.', TRUE),
('feat_iot_devices_rf14_rf19', 'Monitoramento / IoT', 'Gerenciamento de Dispositivos IoT e Detecção de Falhas (RF14 / RF19)', 'Permite cadastrar, listar e monitorar o status de comunicação dos sensores e atuadores ESP32 por setor, sinalizando falhas de transmissão.', TRUE),
('feat_rnf04_rn04_validation', 'Automação / Telemetria', 'Filtragem de Leituras Inválidas (RNF04/RN05) e Suspensão por Chuva (RN04)', 'Rejeita leituras fora da faixa física possível e suspende automaticamente a irrigação quando há precipitação suficiente.', TRUE),
('profile_master_user_management', 'Perfil', 'Controle de Permissões (ADMIN Master e Operador) e Cadastro de Usuários', 'Separação de usuários no banco de dados entre ADMIN (exclusivo para victor@gmail.com) e Operador.', TRUE);

-- Usuários Padrão (Senha: 123456)
INSERT INTO users (name, email, password_hash, role) VALUES
('Victor Koba', 'victor@gmail.com', '$2b$10$iCAmiKUfYuCnsZqcu9xeVO0wPMhAzVDHR4RNPI0H0e2ALNUiHZ2F2', 'ADMIN'),
('Operador IrrigaTech', 'operador@irrigatech.com', '$2b$10$iCAmiKUfYuCnsZqcu9xeVO0wPMhAzVDHR4RNPI0H0e2ALNUiHZ2F2', 'Operador');

-- Configurações de Automação
INSERT INTO automation_settings (is_system_active, operation_mode, min_moisture_trigger, max_moisture_cutoff, next_irrigation_time, next_irrigation_sectors, daily_progress_pct)
VALUES (TRUE, 'Automático', 30.00, 75.00, '14:30', 'Setor B, Setor D', 65.00);

-- Setores Agrícolas
INSERT INTO sectors (id, name, region, crop, status, is_enabled, ideal_moisture, min_moisture_trigger, max_moisture_cutoff, flow_rate, energy_consumption, moisture, temperature, alert_message, last_activated_at, activation_reason) VALUES
('setor_a', 'Setor A', 'Norte', 'Soja', 'irrigating', TRUE, 60.00, 35.00, 75.00, 45.00, 42.00, 45.00, 28.00, NULL, NOW() - INTERVAL '45 minutes', 'Acionamento Automático: Umidade abaixo da ideal (45% < 60%)'),
('setor_b', 'Setor B', 'Leste', 'Milho', 'idle', TRUE, 60.00, 35.00, 75.00, 0.00, 0.00, 60.00, 26.50, NULL, NULL, NULL),
('setor_c', 'Setor C', 'Sul', 'Café Especial', 'error', TRUE, 60.00, 35.00, 75.00, 0.00, 0.00, 18.00, 31.00, 'Vazamento Detectado na Linha Principal', NULL, NULL),
('setor_d', 'Setor D', 'Oeste', 'Algodão', 'idle', TRUE, 50.00, 30.00, 75.00, 0.00, 0.00, 52.00, 27.00, NULL, NULL, NULL),
('setor_e', 'Setor E', 'Central', 'Feijão Irrigado', 'idle', TRUE, 55.00, 30.00, 75.00, 0.00, 0.00, 58.00, 26.00, NULL, NULL, NULL);

-- Dispositivos IoT
INSERT INTO iot_devices (id, name, device_type, model, sector_id, status, last_communication) VALUES
('iot_esp32_a01', 'Nó Sensor Solo & Clima A-01', 'SENSOR_SOLO', 'ESP32-WROOM + Sonda Capacitiva', 'setor_a', 'ONLINE', NOW() - INTERVAL '5 minutes'),
('iot_valv_a01', 'Atuador Válvula Solenoide A-01', 'ATUADOR_VALVULA', 'Solenoide Industrial 24V', 'setor_a', 'ONLINE', NOW() - INTERVAL '5 minutes'),
('iot_esp32_b01', 'Nó Sensor Solo & Clima B-01', 'SENSOR_SOLO', 'ESP32-WROOM + DHT22', 'setor_b', 'ONLINE', NOW() - INTERVAL '8 minutes'),
('iot_esp32_c01', 'Sensor de Fluxo e Pressão C-01', 'SENSOR_CLIMA', 'ESP32 + YF-S201', 'setor_c', 'FAILURE', NOW() - INTERVAL '45 minutes'),
('iot_esp32_d01', 'Estação Pluviométrica D-01', 'SENSOR_CLIMA', 'ESP32 + Pluviômetro Basculante', 'setor_d', 'ONLINE', NOW() - INTERVAL '10 minutes');

-- Agendamentos
INSERT INTO irrigation_schedules (id, scheduled_time, sector_ids, sectors_label, is_active) VALUES
('sched_default_1', '14:30', '["setor_b","setor_d"]', 'Setor B, Setor D', TRUE),
('sched_default_2', '06:00', '["ALL"]', 'Todos os Setores', TRUE);

-- Leituras de Sensores IoT (Últimas 24h)
INSERT INTO sensor_readings (sector_id, moisture, temperature, air_humidity, precipitation, water_consumption, energy_consumption, efficiency, recorded_at) VALUES
('setor_a', 35.0, 24.0, 72.0, 0.0, 40.0, 38.0, 93.0, NOW() - INTERVAL '21 hours'),
('setor_a', 38.0, 23.5, 74.0, 0.0, 42.0, 39.0, 94.0, NOW() - INTERVAL '18 hours'),
('setor_a', 42.0, 25.0, 68.0, 1.0, 44.0, 41.0, 94.0, NOW() - INTERVAL '15 hours'),
('setor_a', 50.0, 27.0, 63.0, 0.0, 46.0, 43.0, 95.0, NOW() - INTERVAL '12 hours'),
('setor_a', 55.0, 29.5, 58.0, 0.0, 48.0, 45.0, 94.0, NOW() - INTERVAL '9 hours'),
('setor_a', 48.0, 28.0, 62.0, 2.0, 45.0, 42.0, 94.0, NOW() - INTERVAL '6 hours'),
('setor_a', 42.0, 27.5, 64.0, 1.5, 44.0, 41.0, 95.0, NOW() - INTERVAL '3 hours'),
('setor_a', 45.0, 28.0, 65.0, 0.0, 45.0, 42.0, 94.0, NOW() - INTERVAL '30 minutes'),
('setor_a', 46.0, 27.5, 66.0, 0.0, 48.0, 44.0, 95.0, NOW() - INTERVAL '15 minutes');

-- Eventos de Irrigação
INSERT INTO irrigation_events (sector_id, start_time, end_time, duration_minutes, water_volume_m3, triggered_by) VALUES
('setor_a', NOW() - INTERVAL '2 days' - INTERVAL '4 hours', NOW() - INTERVAL '2 days', 240, 180.00, 'Automático: Umidade abaixo da ideal (34% < 60%)'),
('setor_b', NOW() - INTERVAL '1 day' - INTERVAL '3 hours', NOW() - INTERVAL '1 day', 180, 135.00, 'Automático: Umidade abaixo da ideal (38% < 60%)'),
('setor_d', NOW() - INTERVAL '18 hours', NOW() - INTERVAL '15 hours', 180, 120.00, 'Agendamento Programado (06:00)'),
('setor_e', NOW() - INTERVAL '12 hours', NOW() - INTERVAL '10 hours', 120, 90.00, 'Acionamento Manual (Operador)'),
('setor_a', NOW() - INTERVAL '45 minutes', NULL, 45, 33.75, 'Automático: Umidade abaixo da ideal (45% < 60%)');

-- Histórico Mensal de Consumo e Tarifas (Abr/26 a Out/26)
INSERT INTO monthly_consumption_history (month_key, month_label, water_consumed_m3, energy_consumed_kwh, water_tariff_brl, energy_tariff_brl) VALUES
('2026-04', 'Abr/26', 1850.00, 1620.00, 3.85, 0.78),
('2026-05', 'Mai/26', 1720.00, 1510.00, 3.85, 0.78),
('2026-06', 'Jun/26', 1610.00, 1420.00, 3.85, 0.78),
('2026-07', 'Jul/26', 1540.00, 1360.00, 3.85, 0.78),
('2026-08', 'Ago/26', 1490.00, 1290.00, 3.85, 0.78),
('2026-09', 'Set/26', 1420.00, 1240.00, 3.85, 0.78),
('2026-10', 'Out/26', 1120.00, 995.00, 3.85, 0.78);

-- Produtividade Comparativa (Sacas/ha)
INSERT INTO productivity_metrics (plot_label, current_cycle_yield, previous_cycle_yield, crop, year) VALUES
('Talhão A', 68.0, 60.0, 'Soja', 2026),
('Talhão B', 74.0, 64.0, 'Milho', 2026),
('Talhão C', 56.0, 52.0, 'Café', 2026),
('Talhão D', 78.0, 68.0, 'Algodão', 2026),
('Talhão E', 62.0, 55.0, 'Feijão', 2026);

-- Comparativo Semanal de Consumo de Água
INSERT INTO weekly_consumption (sector_name, previous_week_m3, current_week_m3, variation_pct, is_decrease) VALUES
('Setor A', 120.0, 105.0, -12.5, TRUE),
('Setor B', 95.0, 102.0, 7.3, FALSE),
('Setor C', 150.0, 148.0, -1.3, TRUE),
('Setor D', 110.0, 98.0, -10.9, TRUE),
('Setor E', 85.0, 80.0, -5.8, TRUE);

COMMIT;
