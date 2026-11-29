# IrrigaTech — Manual de Referência da API REST (Versão 3.0 — Sprint 3 Final)

Documentação Técnica de Integração, Catálogo Completo de Endpoints, Regras de Negócio e Modelagem Relacional PostgreSQL.

---

## 1. Sumário Executivo

A **API REST do IrrigaTech** constitui o núcleo de processamento, automação agronômica, controle de permissões (RBAC) e ingestão de telemetria IoT da plataforma, conectando o aplicativo multiplataforma (**Flutter**) e os scripts de simulação/coleta IoT (**Python / ESP32**) ao banco de dados relacional (**PostgreSQL**).

A arquitetura opera em **Dupla Resiliência (Dual-Mode Backend)**:
1. **Modo Integrado PostgreSQL (DBeaver / Docker / Cloud):** Persistência relacional transacional via pool de conexões (`pg.Pool`) com sistema nativo de **8 Migrations Automáticas (`001` a `008`)** executadas na inicialização.
2. **Modo de Contingência (In-Memory Fallback):** Chaveamento automático e transparente em caso de indisponibilidade do banco local, mantendo 100% de paridade funcional e disponibilidade contínua (*Zero Downtime*).

---

## 2. Configuração e Execução

### 2.1. Variáveis de Ambiente (`backend/.env`)

```env
PORT=3000

# Conexão PostgreSQL (Local / DBeaver / Docker)
DB_HOST=localhost
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=postgrespassword
DB_NAME=irrigatech

# String de Conexão Unificada
DATABASE_URL=postgresql://postgres:postgrespassword@localhost:5432/irrigatech

# Segurança JWT
JWT_SECRET=irrigatech-dev-secret-troque-em-producao
```

### 2.2. Comandos Principais

```bash
cd backend
npm install
npm run migrate   # Executa as 8 migrations versionadas no PostgreSQL
npm run seed      # Popula dados iniciais
npm run dev       # Inicia servidor com auto-reload na porta 3000
npm start         # Inicia servidor em modo produção
npm test          # Executa as 49 verificações automatizadas de integração
```

---

## 3. Modelagem do Banco de Dados PostgreSQL (15 Tabelas)

O schema final da Sprint 3 (`backend/database/schema.sql` e migrations `001` a `008`) é composto por **15 tabelas relacionais**:

```mermaid
erDiagram
    users ||--o{ irrigation_events : "aciona / audita"
    sectors ||--o{ sensor_readings : "registra telemetria"
    sectors ||--o{ iot_devices : "possui sensores/atuadores"
    sectors ||--o{ alerts : "dispara alertas"
    sectors ||--o{ irrigation_events : "executa irrigacao"
    sectors ||--|| sector_monitoring_snapshots : "consolida janelas 1h/10m"
    sectors ||--o{ weekly_consumption : "compara consumo semanal"
    sectors ||--o{ productivity_metrics : "avalia safra"
    automation_settings ||--o{ irrigation_schedules : "coordena agendamentos"
    dashboard_hourly_snapshots }|--|| sensor_readings : "agrega media 1h"
    monthly_consumption_history }|--|| sensor_readings : "consolida ROI mensal"

    users {
        int id PK
        varchar name
        varchar email UK
        varchar password_hash
        varchar role "ADMIN | Operador"
        timestamptz created_at
    }

    sectors {
        varchar id PK
        varchar name
        varchar region
        varchar crop
        varchar status "irrigating | idle | error"
        boolean is_enabled
        numeric ideal_moisture
        numeric min_moisture_trigger
        numeric max_moisture_cutoff
        numeric flow_rate
        numeric energy_consumption
        numeric moisture
        numeric temperature
        numeric water_alert_threshold
        numeric energy_alert_threshold
        numeric temperature_alert_threshold
        varchar alert_message
        timestamptz last_activated_at
        varchar activation_reason
    }

    iot_devices {
        varchar id PK
        varchar name
        varchar device_type "SENSOR_SOLO | SENSOR_CLIMA | ATUADOR_VALVULA"
        varchar model
        varchar sector_id FK
        varchar status "ONLINE | OFFLINE | FAILURE"
        timestamptz last_communication
    }

    sensor_readings {
        bigint id PK
        varchar sector_id FK
        numeric moisture
        numeric temperature
        numeric air_humidity
        numeric precipitation
        numeric water_consumption
        numeric energy_consumption
        numeric efficiency
        timestamptz recorded_at
    }

    alerts {
        varchar id PK
        varchar sector_id FK
        varchar title
        text description
        varchar severity "critical | warning | info"
        varchar metric_type
        numeric water_value
        numeric energy_value
        numeric temperature_value
        boolean is_resolved
        timestamptz created_at
    }

    irrigation_schedules {
        varchar id PK
        varchar scheduled_time
        text sector_ids
        varchar sectors_label
        boolean is_active
    }

    irrigation_events {
        int id PK
        varchar sector_id FK
        timestamptz start_time
        timestamptz end_time
        int duration_minutes
        numeric water_volume_m3
        varchar triggered_by
    }

    monthly_consumption_history {
        int id PK
        varchar month_key UK
        varchar month_label
        numeric water_consumed_m3
        numeric energy_consumed_kwh
        numeric water_tariff_brl
        numeric energy_tariff_brl
    }

    productivity_metrics {
        int id PK
        varchar plot_label
        numeric current_cycle_yield
        numeric previous_cycle_yield
        varchar crop
        int year
    }

    weekly_consumption {
        int id PK
        varchar sector_name
        numeric previous_week_m3
        numeric current_week_m3
        numeric variation_pct
        boolean is_decrease
    }
```

---

## 4. Catálogo Completo de Endpoints (28 Rotas)

### 4.1. Diagnóstico do Sistema

#### `GET /api/health`
Retorna o status operacional da API, versão e estado da conexão com o PostgreSQL.
* **Retorno (`200 OK`):**
```json
{
  "status": "online",
  "appName": "IrrigaTech Backend API",
  "version": "1.0.0",
  "database": {
    "connected": true,
    "type": "PostgreSQL",
    "host": "localhost",
    "database": "irrigatech",
    "dbeaverReady": true
  },
  "timestamp": "2026-11-29T14:00:00.000Z"
}
```

---

### 4.2. Autenticação e Gestão de Usuários (RF13, RF20, RNF05, RN06)

#### `POST /api/auth/login`
Autentica um usuário cadastrado via `bcrypt` e emite token JWT válido por 7 dias.
* **Body:** `{ "email": "victor@gmail.com", "password": "123456" }`
* **Retorno (`200 OK`):**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": 1,
    "name": "Victor Koba",
    "email": "victor@gmail.com",
    "role": "ADMIN"
  }
}
```
* **Erros:** `400 Bad Request` (campos vazios), `401 Unauthorized` (credenciais inválidas).

#### `POST /api/auth/register`
Cadastra um novo operador no sistema (acionado pelo perfil `ADMIN` na tela de Perfil).
* **Body:** `{ "name": "Novo Operador", "email": "operador2@irrigatech.com", "password": "123456" }`
* **Retorno (`201 Created`):** `{ "message": "Usuário cadastrado com sucesso.", "user": { "id": 3, "name": "Novo Operador", "email": "operador2@irrigatech.com", "role": "Operador" } }`
* **Erros:** `400 Bad Request` (e-mail inválido ou senha < 6 caracteres), `409 Conflict` (e-mail duplicado).

#### `GET /api/auth/users`
Lista todos os usuários cadastrados, garantindo a separação de permissões (`ADMIN` único para `victor@gmail.com` e `Operador` para os demais).

---

### 4.3. Dashboard Executivo e Snapshots Horários (RF09, RF10)

#### `GET /api/dashboard/summary`
Retorna o status geral do sistema, metadados institucionais do banco (`system_metadata` e `system_features`), próximo agendamento ativo, KPIs consolidados em janela de 1 hora (mantidos estáticos por 59 minutos em `dashboard_hourly_snapshots`) e alertas críticos ativos.
* **Query opcional:** `?forceRefreshHourly=true` força o recálculo imediato do snapshot de 1 hora.

---

### 4.4. Gestão e Controle de Setores Agrícolas (RF06, RF07, RF08, RF10, RF15, RN01, RN02, RN09)

#### `GET /api/sectors`
Lista todos os setores cadastrados com telemetria atual, parâmetros de umidade ideal/gatilho/corte, motivo do último acionamento e estado operacional (`irrigating`, `idle`, `error`).

#### `POST /api/sectors`
Cadastra um novo setor agrícola.
* **Body:**
```json
{
  "name": "Setor F",
  "region": "Noroeste",
  "moisture": 48.0,
  "idealMoisture": 60.0,
  "minMoistureTrigger": 35.0,
  "maxMoistureCutoff": 75.0,
  "isEnabled": true
}
```
* **Retorno:** `201 Created`.

#### `PUT /api/sectors/:id`
Atualiza nome, região e parâmetros agronômicos individuais do setor (`idealMoisture`, `minMoistureTrigger`, `maxMoistureCutoff`, `isEnabled`) e avalia automaticamente a regra de decisão (acionando a irrigação se `moisture < idealMoisture`).

#### `PUT /api/sectors/:id/enabled`
Ativa ou desativa a chave mestre Liga/Desliga do setor (`isEnabled`). Caso desativado enquanto irrigava, interrompe imediatamente a irrigação do setor.

#### `POST /api/sectors/:id/toggle`
Aciona ou interrompe manualmente a irrigação de um setor específico (RF08). Bloqueia com `400 Bad Request` setores em estado `error` (RNF07). Registra o evento em `irrigation_events` (RF11, RNF14).

#### `PUT /api/sectors/:id/flow-rate`
Calibra a vazão hidráulica (`m³/h`) do setor e reavalia os limiares de alerta de consumo hídrico.

#### `DELETE /api/sectors/:id`
Exclui um setor agrícola e limpa seus registros dependentes de comparativo semanal e alertas.

---

### 4.5. Automação Global, Segurança (Fail-Safe) e Múltiplos Agendamentos (RNF07)

#### `GET /api/irrigation/settings`
Retorna configurações globais de automação (`isSystemActive`, `operationMode`, `minMoistureTrigger`, `maxMoistureCutoff`).

#### `POST /api/irrigation/emergency-stop`
Executa parada total de emergência (*Fail-Safe*): salva um snapshot em memória dos setores que estavam irrigando e suas vazões, desliga todas as válvulas (`status = 'idle'`, `flowRate = 0`) e marca `isSystemActive = false`.

#### `POST /api/irrigation/resume`
Reativa o sistema após parada de emergência, restaurando fielmente os setores e vazões salvos no snapshot anterior.

#### `PUT /api/irrigation/mode`
Alterna o modo de operação entre `"Automático"` e `"Manual"` (rejeita outros valores com `400 Bad Request`).

#### `PUT /api/irrigation/parameters`
Atualiza os limiares globais de umidade mínima e máxima.

#### `GET /api/irrigation/schedule` & `PUT /api/irrigation/schedule`
Consulta e atualiza o agendamento principal exibido no banner da Dashboard.

#### `GET /api/irrigation/schedules`
Lista todos os agendamentos múltiplos cadastrados na tabela `irrigation_schedules`.

#### `POST /api/irrigation/schedules`
Cria um novo agendamento programado (para todos os setores `["ALL"]` ou setores específicos).

#### `PUT /api/irrigation/schedules/:id`
Edita horário, setores vinculados e estado de um agendamento existente.

#### `PUT /api/irrigation/schedules/:id/toggle`
Ativa ou desativa um agendamento específico sem excluí-lo.

#### `DELETE /api/irrigation/schedules/:id`
Exclui um agendamento da tabela `irrigation_schedules`.

---

### 4.6. Monitoramento IoT, Validação Física (RNF04/RN05), Chuva (RN04) e Dispositivos (RF01–RF05, RF14, RF18, RF19)

#### `GET /api/monitoring/sector-summary/:sectorId`
Retorna os indicadores agregados por janela de tempo (`moisture1h` e `energy1h` calculados de 1 em 1 hora; `temperature10m` e `precipitation10m` calculados de 10 em 10 minutos), gráfico horário de colunas (`hourlyChart`) e histórico completo do dia (`fullDayHistory`).

#### `GET /api/monitoring/readings/:sectorId`
Retorna a série temporal de leituras do setor (`moisture`, `temperature`, `airHumidity`, `precipitation`, `waterConsumption`, `energyConsumption`, `efficiency`).

#### `GET /api/monitoring/weekly-comparison`
Retorna o balanço comparativo semanal de consumo de água (`m³`) de cada setor ativo.

#### `POST /api/monitoring/readings`
Endpoint de ingestão de telemetria IoT (utilizado pelos sensores ESP32 e pelo script `scripts/populate_telemetry.py`).
* **Validação de Confiabilidade (RNF04 / RN05):** Rejeita com `400 Bad Request` qualquer leitura fora da faixa física possível:
  * `moisture` fora de `0% a 100%`
  * `temperature` fora de `-20°C a 70°C`
  * `airHumidity` fora de `0% a 100%`
  * `precipitation < 0`
* **Suspensão Automática por Precipitação (RN04 / RF04):** Quando `precipitation >= 10.0 mm`, suspende automaticamente a irrigação ativa no setor e registra o motivo `Suspenso automaticamente por precipitação suficiente [RN04]`.
* **Avaliação de Alertas:** Caso `waterConsumption >= 80`, `energyConsumption >= 100` ou `temperature >= 35`, gera alerta automático na tabela `alerts`; caso os valores normalizem, resolve o alerta automaticamente.

#### `POST /api/monitoring/seed-history` & `DELETE /api/monitoring/clear`
Endpoints administrativos utilizados pelos scripts Python (`populate_telemetry.py` e `clear_telemetry.py`) para popular o histórico inicial de 24h ou limpar a telemetria para testes limpos.

#### `GET /api/monitoring/devices`
Lista todos os dispositivos IoT cadastrados (`iot_devices`) e retorna separadamente a lista `failedDevices` contendo sensores/atuadores com falha ou sem comunicação há mais de 30 minutos (RF14 e RF19).

#### `POST /api/monitoring/devices` & `DELETE /api/monitoring/devices/:id`
Cadastra novos sensores/microcontroladores/atuadores vinculados a um setor (RF14) ou remove dispositivos.

---

### 4.7. Relatórios Gerenciais, Produtividade (RF21/RF22), Indicadores Ambientais (RF24) e Exportação (RF23)

#### `GET /api/reports/overview`
Retorna o panorama completo de inteligência agronômica e financeira resgatado do banco (`monthly_consumption_history`, `irrigation_events`, `productivity_metrics`):
* `summary`: Economia percentual e volumétrica de água (`m³`) e energia (`kWh`), tarifas aplicadas (`R$ 3,85/m³` e `R$ 0,78/kWh`) e **ROI / Economia Financeira Mensal em R$** comparada ao mês anterior.
* `monthlySavingsChart`: Série histórica mês a mês (`Abr/26` a `Out/26`) com economia de água, energia e retorno financeiro total em R$.
* `activationEvents`: Log auditável dos acionamentos de irrigação com data/hora, setor, vazão e origem (RF11, RF17, RNF14).
* `productivity`: Comparativo de produtividade por talhão em `sacas/ha` (RF22).
* `compliance`: Indicadores de conformidade ambiental e meta de redução hídrica (RF24, RNF17).

#### `POST /api/reports/productivity`
Registra novos dados de produtividade agrícola por área/talhão e safra (`plotLabel`, `currentCycleYield`, `previousCycleYield`, `crop`, `year`), atendendo ao **RF21**.

#### `GET /api/reports/export-pdf/monthly-savings`
Gera e faz download de um arquivo **PDF vetorial (`%PDF-1.4`)** contendo o gráfico de barras de Economia Financeira Mensal em R$ e a tabela analítica de consumo e ROI (RF23).

#### `GET /api/reports/export/:id?format=csv|xlsx`
Exporta os relatórios analíticos reais do banco de dados (`water_report`, `events_report`, `energy_report`) nos formatos **CSV** ou **XLSX (Excel SpreadsheetML)** (RF16, RF17, RF23).

---

### 4.8. Gestão Relacional de Alertas

* `GET /api/alerts`: Lista alertas ativos (`?all=true` inclui resolvidos).
* `POST /api/alerts`: Cria um novo alerta operacional (`201 Created`).
* `PUT /api/alerts/:id/resolve`: Marca um alerta como resolvido (`is_resolved = true`).
* `DELETE /api/alerts/:id`: Exclui um alerta do banco de dados.

---
*IrrigaTech — Documentação Oficial da API REST (Sprint 3 Final).*
