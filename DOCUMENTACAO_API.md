# IrrigaTech — Manual de Referência da API REST
Documentação Técnica de Integração, Contrato de Endpoints e Conexão de Banco de Dados

---

## 1. Visão Geral e Arquitetura

A API REST do **IrrigaTech** provê a interface centralizada para o aplicativo mobile e web desenvolvido em Flutter e para os nós sensores IoT, permitindo controle telemétrico, ingestão de dados em tempo real, automação de pivôs agrícolas e geração de relatórios de eficiência e ROI.

> **Arquitetura de Resiliência Dupla:** O backend opera de forma integrada ao PostgreSQL via pool gerenciado (porta 5432) com 8 migrations automáticas e 15 tabelas relacionais. Caso a base relacional não esteja acessível no ambiente local, o sistema ativa automaticamente o modo de contingência in-memory transparente, garantindo disponibilidade ininterrupta sem bloqueio das funcionalidades do aplicativo.

---

## 2. Parâmetros de Conexão

| Parâmetro | Valor Padrão | Descrição |
| :--- | :--- | :--- |
| **Host / Porta** | `localhost:3000` | Servidor Node.js Express REST |
| **Banco de Dados** | `PostgreSQL 16+ (Porta 5432)` | Base transacional relacional (Docker / DBeaver) |
| **Nome da Base** | `irrigatech` | Banco de dados com 15 tabelas relacionais |
| **Usuário / Senha** | `postgres / postgrespassword` | Credenciais do pool local |
| **Autenticação** | `Bearer JWT` | Tokens criptografados com RBAC (`ADMIN` e `Operador`) |

---

## 3. Catálogo de Endpoints e Evidências Postman

### `GET` `/api/health`
Diagnóstico de disponibilidade da API, tempo de atividade (uptime) e integridade da conexão com o PostgreSQL.

![Postman GET /api/health](docs/postman/01_health.png)

---

### `POST` `/api/auth/register`
Registra novos operadores e técnicos no sistema com hash de senha seguro (bcrypt) e validação de duplicidade.

![Postman POST /api/auth/register](docs/postman/02_auth_register.png)

---

### `POST` `/api/auth/login`
Autentica usuários e retorna o token de acesso JWT com perfil de permissão RBAC (ADMIN ou Operador).

![Postman POST /api/auth/login](docs/postman/03_auth_login.png)

---

### `GET` `/api/auth/users`
Lista todos os usuários cadastrados separando permissões RBAC (único ADMIN victor@gmail.com e demais como Operador — RF20).

![Postman GET /api/auth/users](docs/postman/11_auth_users.png)

---

### `GET` `/api/dashboard/summary`
Retorna telemetria consolidada da Dashboard: status geral, metadados do banco, KPIs de média horária (1h) e alertas críticos ativos.

![Postman GET /api/dashboard/summary](docs/postman/04_dashboard_summary.jpg)

---

### `GET` `/api/sectors`
Lista todos os setores da lavoura com umidade atual, umidade ideal, gatilhos, temperatura, vazão e status de irrigação.

![Postman GET /api/sectors](docs/postman/05_sectors.png)

---

### `POST` `/api/sectors/:id/toggle`
Alterna o estado da válvula de um setor entre irrigando e ocioso. Bloqueia preventivamente setores com status error (RNF07).

![Postman POST /api/sectors/:id/toggle](docs/postman/06_sectors_toggle.png)

---

### `PUT` `/api/sectors/:id/flow-rate`
Ajusta finamente a vazão hidráulica (m³/h) de um setor em operação.

![Postman PUT /api/sectors/:id/flow-rate](docs/postman/07_sectors_flow_rate.png)

---

### `POST` `/api/irrigation/emergency-stop`
Protocolo fail-safe: desliga imediatamente todas as bombas/válvulas e salva snapshot dos setores ativos para restauração posterior.

![Postman POST /api/irrigation/emergency-stop](docs/postman/08_emergency_stop.png)

---

### `PUT` `/api/irrigation/mode`
Alterna o modo de operação global do sistema entre Automático e Manual.

![Postman PUT /api/irrigation/mode](docs/postman/09_irrigation_mode.png)

---

### `PUT` `/api/irrigation/parameters`
Configura os limites globais de umidade mínima de ativação (gatilho) e corte máximo de saturação.

![Postman PUT /api/irrigation/parameters](docs/postman/10_irrigation_parameters.png)

---

### `GET` `/api/irrigation/schedules`
Lista as múltiplas programações horárias de irrigação cadastradas por conjunto de setores (RF15).

![Postman GET /api/irrigation/schedules](docs/postman/12_irrigation_schedules.png)

---

### `POST` `/api/monitoring/readings`
Ingere leitura telemétrica IoT (umidade do solo, temperatura, umidade do ar e chuva) com filtro de faixa física (RNF04) e automação por chuva (RN04).

![Postman POST /api/monitoring/readings](docs/postman/13_monitoring_readings.png)

---

### `GET` `/api/monitoring/sector-summary/:sectorId`
Retorna médias móveis de 1 hora (umidade e energia), 10 minutos (temperatura e precipitação) e série horária de 24h do setor (RF09, RF18).

![Postman GET /api/monitoring/sector-summary/:sectorId](docs/postman/14_monitoring_sector_summary.png)

---

### `GET` `/api/monitoring/devices`
Lista todos os dispositivos e sensores IoT ESP32 vinculados aos setores e sinaliza falhas de comunicação (RF14, RF19).

![Postman GET /api/monitoring/devices](docs/postman/15_monitoring_devices.png)

---

### `GET` `/api/reports/overview`
Consolida o resumo mensal real do banco: economia de água (m³), energia (kWh), ROI estimado em R$, histórico de acionamentos e indicadores ESG (RF16, RF17, RF22, RF24).

![Postman GET /api/reports/overview](docs/postman/16_reports_overview.png)

---

### `POST` `/api/reports/productivity`
Registra métricas de produtividade agrícola (sacas/ha) por área/talhão e ciclo de safra para comparativo histórico (RF21).

![Postman POST /api/reports/productivity](docs/postman/17_reports_productivity.png)

---

### `GET` `/api/alerts`
Lista os alertas críticos ativos no banco de dados PostgreSQL disparados por limiares de consumo ou temperatura.

![Postman GET /api/alerts](docs/postman/18_alerts.png)

---

## 4. Tratamento Padronizado de Erros

| Código | Significado | Situação Típica |
| :--- | :--- | :--- |
| `200 OK` | Sucesso | Consulta, atualização ou ação executada |
| `201 Created` | Criado | Novo usuário, setor, produtividade ou leitura de sensor ingerida |
| `400 Bad Request` | Erro de Validação | Campos obrigatórios ausentes, leitura fora da faixa física (RNF04) ou setor em erro |
| `401 Unauthorized` | Não Autenticado | Credenciais incorretas ou token ausente/expirado |
| `404 Not Found` | Não Encontrado | Endpoint ou recurso inexistente |
| `409 Conflict` | Conflito | E-mail já cadastrado na base de dados |
| `500 Server Error` | Erro Interno | Falha inesperada de infraestrutura |

---
*IrrigaTech — Manual de Referência da API REST. Todos os direitos reservados.*
