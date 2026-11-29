-- ==========================================================
-- Migration 008: Conformidade Completa Sprint 3 (ERS v3.0)
-- RF03 (Umidade do Ar), RF14/RF19 (Dispositivos IoT e Falhas de Sensores),
-- RNF04/RN05 (Validação de Faixa Física) e RN04 (Suspensão por Precipitação)
-- ==========================================================

-- 1. Coluna de Umidade Relativa do Ar em sensor_readings (RF03)
ALTER TABLE sensor_readings ADD COLUMN IF NOT EXISTS air_humidity NUMERIC(5, 2) NOT NULL DEFAULT 65.00;

-- 2. Tabela de Gerenciamento de Dispositivos IoT e Monitoramento de Falhas (RF14 e RF19)
CREATE TABLE IF NOT EXISTS iot_devices (
    id VARCHAR(64) PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    device_type VARCHAR(50) NOT NULL DEFAULT 'SENSOR_SOLO', -- 'SENSOR_SOLO', 'SENSOR_CLIMA', 'ATUADOR_VALVULA', 'ESP32_GATEWAY'
    model VARCHAR(80) NOT NULL DEFAULT 'ESP32 + Capacitivo v2',
    sector_id VARCHAR(50) NOT NULL REFERENCES sectors(id) ON DELETE CASCADE,
    status VARCHAR(30) NOT NULL DEFAULT 'ONLINE', -- 'ONLINE', 'OFFLINE', 'FAILURE'
    last_communication TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO iot_devices (id, name, device_type, model, sector_id, status, last_communication) VALUES
('iot_esp32_a01', 'Nó Sensor Solo & Clima A-01', 'SENSOR_SOLO', 'ESP32-WROOM + Sonda Capacitiva', 'setor_a', 'ONLINE', NOW() - INTERVAL '5 minutes'),
('iot_valv_a01', 'Atuador Válvula Solenoide A-01', 'ATUADOR_VALVULA', 'Solenoide Industrial 24V', 'setor_a', 'ONLINE', NOW() - INTERVAL '5 minutes'),
('iot_esp32_b01', 'Nó Sensor Solo & Clima B-01', 'SENSOR_SOLO', 'ESP32-WROOM + DHT22', 'setor_b', 'ONLINE', NOW() - INTERVAL '8 minutes'),
('iot_esp32_c01', 'Sensor de Fluxo e Pressão C-01', 'SENSOR_CLIMA', 'ESP32 + YF-S201', 'setor_c', 'FAILURE', NOW() - INTERVAL '45 minutes'),
('iot_esp32_d01', 'Estação Pluviométrica D-01', 'SENSOR_CLIMA', 'ESP32 + Pluviômetro Basculante', 'setor_d', 'ONLINE', NOW() - INTERVAL '10 minutes')
ON CONFLICT (id) DO NOTHING;

-- 3. Registrar novas funcionalidades no catálogo do sistema
INSERT INTO system_features (id, module, title, description, is_active) VALUES
('feat_iot_devices_rf14_rf19', 'Monitoramento / IoT', 'Gerenciamento de Dispositivos IoT e Detecção de Falhas (RF14 / RF19)', 'Permite cadastrar, listar e monitorar o status de comunicação dos sensores e atuadores ESP32 por setor, sinalizando falhas de transmissão.', TRUE),
('feat_rnf04_rn04_validation', 'Automação / Telemetria', 'Filtragem de Leituras Inválidas (RNF04/RN05) e Suspensão por Chuva (RN04)', 'Rejeita leituras fora da faixa física possível e suspende automaticamente a irrigação quando há precipitação suficiente.', TRUE)
ON CONFLICT (id) DO UPDATE SET
    title = EXCLUDED.title,
    description = EXCLUDED.description,
    updated_at = NOW();
