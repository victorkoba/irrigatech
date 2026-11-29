# IrrigaTech — Matriz de Rastreabilidade Final das Unidades Curriculares (Sprint 3)

## 1. Identificação do Projeto e Demanda SAGA

| Campo | Descrição |
| :--- | :--- |
| **Nome da Equipe / Produto** | IrrigaTech |
| **Título da Demanda SAGA** | Sistema Inteligente para o Agronegócio (ID SAGA: `11889`) |
| **Empresa Demandante** | AGRO TECH GOIÁS — Tecnologia da Informação / GO |
| **Instituição de Ensino** | Faculdade de Tecnologia SENAI Félix Guisard — Taubaté/SP |
| **Curso / Semestre** | Superior de Tecnologia em Análise e Desenvolvimento de Sistemas (ADS) — 2º Semestre / 2026 |
| **Professores Orientadores** | Prof.º Wesley Fioreze e Prof.º Marcello Benevides |

### Integrantes da Equipe
1. **Enrico Augusto Pereira Naba**
2. **João Gustavo Mota Ramos**
3. **João Pedro da Cunha Machado**
4. **Rodrigo Santos Graça**
5. **Victor Luiz Koba Batista**
6. **Vitório Fraga Motta**

---

## 2. Matriz de Integração e Rastreabilidade das Unidades Curriculares no MVP

A tabela abaixo relaciona cada **Unidade Curricular (UC)** do semestre com sua contribuição teórica, aplicação prática implementada no MVP, requisitos atendidos (RF/RNF/RN), artefatos de código-fonte e suítes de testes que comprovam sua implementação:

| Unidade Curricular | Contribuição para o Projeto | Aplicação Prática Implementada no MVP | Requisitos Rastreados | Arquivos / Artefatos no Repositório | Testes de Verificação |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Automação Industrial** | Fundamenta a lógica de controle em malha fechada, acionamento automático de válvulas solenoides/bombas a partir de sensores de solo e clima, protocolos *fail-safe* (parada de emergência com snapshot) e suspensão automática por chuva. | Motor de decisão por setor que compara umidade atual vs. umidade ideal/gatilho/corte e temperatura (`>= 32°C`), suspende irrigação sob precipitação (`>= 10 mm`), bloqueia setores em falha mecânica/vazamento e executa Parada de Emergência com restauração de estado. | `RF01` a `RF08`, `RF14`, `RF15`, `RF19`, `RNF04`, `RNF07`, `RN01` a `RN05`, `RN09` | `backend/src/controllers/sectorController.js`, `backend/src/controllers/irrigationController.js`, `scripts/populate_telemetry.py` | `backend/test/api.test.js` (Suítes 4, 5 e 6), `test/unit_services_test.dart` |
| **Ciência de Dados** | Trata, agrega e analisa séries temporais de telemetria (janelas móveis de 1 hora e 10 minutos), calcula variações semanais e mensais de consumo hídrico/energético e projeta o Retorno sobre Investimento (ROI em R$). | Scripts em Python para simulação estatística e ingestão contínua de telemetria; agregação SQL em janelas de 60 min (estática por 59 min) e 10 min; cálculo de economia financeira mensal (`R$ 3,85/m³` e `R$ 0,78/kWh`) e exportação vetorial em PDF, XLSX e CSV. | `RF05`, `RF09`, `RF12`, `RF16`, `RF17`, `RF18`, `RF21` a `RF24`, `RNF17`, `RN10`, `RN12`, `RN13` | `scripts/populate_telemetry.py`, `scripts/clear_telemetry.py`, `backend/src/controllers/dashboardController.js`, `backend/src/controllers/monitoringController.js`, `backend/src/controllers/reportController.js` | `backend/test/api.test.js` (Suítes 3, 6 e 7) |
| **Desenvolvimento Back-End** | Estrutura a arquitetura em camadas da API REST, persistência relacional no PostgreSQL, sistema de migrations automáticas, autenticação criptográfica (`bcrypt` + `JWT`) e controle de acesso baseado em papéis (`ADMIN` e `Operador`). | Servidor Node.js/Express com 28 endpoints REST, arquitetura *Dual-Mode* (PostgreSQL + fallback in-memory com 100% de paridade), 15 tabelas relacionais, 8 migrations versionadas (`001` a `008`) e validação física de payloads. | `RF01` a `RF24`, `RNF03` a `RNF07`, `RNF10` a `RNF14`, `RN01` a `RN13` | `backend/src/server.js`, `backend/src/config/db.js`, `backend/src/controllers/*.js`, `backend/src/routes/*.js`, `backend/database/migrations/001..008.sql`, `backend/database/schema.sql` | `backend/test/api.test.js` (49 testes de integração aprovados) |
| **Frameworks Front-End** | Constrói a interface multiplataforma (Mobile Android, Web Chrome e Desktop) com gerenciamento de estado reativo, gráficos interativos, feedbacks visuais em tempo real e design responsivo adaptativo. | Aplicativo em **Flutter** utilizando padrão `ChangeNotifierProvider`, 5 módulos principais (Dashboard, Controle, Monitoramento, Relatórios e Perfil), gráficos `fl_chart`, download multiplataforma de PDF/XLSX/CSV e controle de permissões na UI. | `RF08`, `RF09`, `RF10`, `RF13`, `RF15` a `RF24`, `RNF08`, `RNF09` | `lib/main.dart`, `lib/app.dart`, `lib/screens/**/*.dart`, `lib/services/*.dart`, `lib/models/*.dart`, `lib/widgets/**/*.dart` | `test/unit_models_test.dart`, `test/unit_services_test.dart`, `test/widget_auth_test.dart`, `test/widget_test.dart` (29 testes aprovados) |
| **Computação em Nuvem** | Fornece infraestrutura conteinerizada, escalável e de baixo custo para banco de dados, API e ingestão concorrente de nós IoT, eliminando a necessidade de servidores físicos dedicados na fazenda. | Containerização do banco PostgreSQL via Docker Compose (`docker-compose.yml`), configuração desacoplada por variáveis de ambiente (`.env`), pool de conexões assíncrono e resiliência contra quedas de conexão. | `RNF01`, `RNF02`, `RNF10`, `RNF12`, `RNF13`, `RNF15` | `backend/docker-compose.yml`, `backend/.env.example`, `backend/src/config/db.js` | `backend/test/api.test.js` (Suíte 1: Health Check & Status Cloud/DB) |
| **DevOps** | Garante versionamento estruturado de código e schema de banco de dados, automação de testes de regressão, rastreabilidade de entregas e implantação contínua sem tempo de inatividade (*Zero Downtime*). | Controle de versão Git/GitHub com commits semânticos, runner autônomo de migrations (`migrate.js`) integrado ao boot da API, suítes nativas de testes rápidos (`node:test` + `flutter test` totalizando 78 verificações) e scripts de automação. | `RNF02`, `RNF04`, `RNF06`, `RNF11`, `RNF13`, `RNF14` | `backend/database/migrate.js`, `backend/package.json`, `pubspec.yaml`, `.gitignore`, `EVIDENCIAS_TESTES.md` | Execução integrada `npm test` (49/49) + `flutter test` (29/29) |

---

## 3. Matriz de Rastreabilidade Completa: Requisitos Funcionais (RF01 a RF24) × Implementação

| ID | Requisito Funcional | Prioridade | Endpoint(s) Backend / Tabela(s) DB | Tela / Serviço Flutter | Status |
| :---: | :--- | :---: | :--- | :--- | :---: |
| **RF01** | Monitorar umidade do solo | Alta | `POST /api/monitoring/readings`, `GET /api/monitoring/sector-summary/:id` (`sensor_readings`, `sectors`) | `MonitoringScreen`, `DashboardScreen`, `IrrigationService` | **Concluído** |
| **RF02** | Monitorar temperatura ambiente | Alta | `POST /api/monitoring/readings`, `GET /api/monitoring/sector-summary/:id` (`sensor_readings`, `sectors`) | `MonitoringScreen`, `DashboardScreen` | **Concluído** |
| **RF03** | Monitorar umidade relativa do ar | Alta | `POST /api/monitoring/readings` (coluna `air_humidity` em `sensor_readings`) | `MonitoringScreen`, `ApiService` | **Concluído** |
| **RF04** | Monitorar precipitação | Alta | `POST /api/monitoring/readings`, `GET /api/monitoring/sector-summary/:id` (`precipitation` em `sensor_readings`) | `MonitoringScreen`, `IrrigationService` | **Concluído** |
| **RF05** | Processar dados dos sensores | Alta | `evaluateSectorAutomationDb` / `evaluateSectorThresholds` (`sectorController.js`, `alertController.js`) | `IrrigationService` | **Concluído** |
| **RF06** | Acionar irrigação automaticamente | Alta | `PUT /api/sectors/:id`, `POST /api/monitoring/readings` (`sectors.status = 'irrigating'`) | `IrrigationControlScreen`, `IrrigationService` | **Concluído** |
| **RF07** | Interromper irrigação automaticamente | Alta | `evaluateSectorAutomationDb` (corte por `max_moisture_cutoff` ou chuva `>= 10 mm`) | `IrrigationControlScreen`, `IrrigationService` | **Concluído** |
| **RF08** | Permitir controle remoto | Alta | `POST /api/sectors/:id/toggle`, `PUT /api/sectors/:id/enabled`, `POST /api/irrigation/emergency-stop` | `IrrigationControlScreen`, `DashboardScreen` | **Concluído** |
| **RF09** | Exibir dados em tempo real | Alta | `GET /api/dashboard/summary`, `GET /api/monitoring/sector-summary/:id` | `DashboardScreen`, `MonitoringScreen` | **Concluído** |
| **RF10** | Exibir status da irrigação | Alta | `GET /api/sectors`, `GET /api/dashboard/summary` (`isSystemActive`, `status`) | `DashboardScreen`, `IrrigationControlScreen` | **Concluído** |
| **RF11** | Registrar histórico de irrigação | Alta | `irrigation_events` (`start_time`, `end_time`, `duration_minutes`, `triggered_by`) | `ReportsScreen` (Mural de Eventos e Exportação) | **Concluído** |
| **RF12** | Registrar consumo de água | Alta | `sensor_readings.water_consumption`, `weekly_consumption`, `monthly_consumption_history` | `DashboardScreen`, `MonitoringScreen`, `ReportsScreen` | **Concluído** |
| **RF13** | Autenticar usuários | Alta | `POST /api/auth/login` (`users`, `bcrypt`, `JWT`) | `LoginScreen`, `AuthService` | **Concluído** |
| **RF14** | Gerenciar dispositivos IoT | Média | `GET /api/monitoring/devices`, `POST /api/monitoring/devices`, `DELETE /api/monitoring/devices/:id` (`iot_devices`) | `MonitoringScreen`, `IrrigationControlScreen` | **Concluído** |
| **RF15** | Configurar parâmetros de irrigação | Média | `PUT /api/sectors/:id`, `PUT /api/irrigation/parameters`, `CRUD /api/irrigation/schedules` | `IrrigationControlScreen` | **Concluído** |
| **RF16** | Gerar relatório de consumo de água | Média | `GET /api/reports/overview`, `GET /api/reports/export/water_report` | `ReportsScreen` | **Concluído** |
| **RF17** | Gerar relatório de funcionamento | Média | `GET /api/reports/overview` (`activationEvents`), `GET /api/reports/export/events_report` | `ReportsScreen` | **Concluído** |
| **RF18** | Consultar histórico dos sensores | Média | `GET /api/monitoring/readings/:sectorId`, `GET /api/monitoring/sector-summary/:sectorId` (`fullDayHistory`) | `MonitoringScreen` (Modal "Ver Todo o Histórico do Dia") | **Concluído** |
| **RF19** | Informar falhas de sensores | Média | `GET /api/monitoring/devices` (`failedDevices`), `GET /api/alerts`, `sectors.status = 'error'` | `DashboardScreen`, `IrrigationControlScreen`, `MonitoringScreen` | **Concluído** |
| **RF20** | Permitir diferentes níveis de acesso | Média | `GET /api/auth/users`, `POST /api/auth/register` (`role IN ('ADMIN', 'Operador')`) | `ProfileScreen` (Gestão exclusiva para `ADMIN`), `AuthService` | **Concluído** |
| **RF21** | Registrar produtividade | Baixa | `POST /api/reports/productivity` (`productivity_metrics`) | `ReportsScreen`, `ApiService` | **Concluído** |
| **RF22** | Gerar relatório de produtividade | Baixa | `GET /api/reports/overview` (`productivity` em `sacas/ha`) | `ReportsScreen`, `ProductivityBarChart` | **Concluído** |
| **RF23** | Exportar relatórios | Média | `GET /api/reports/export-pdf/monthly-savings` (PDF), `GET /api/reports/export/:id?format=xlsx\|csv` | `ReportsScreen`, `file_downloader.dart` | **Concluído** |
| **RF24** | Disponibilizar indicadores ambientais | Baixa | `GET /api/reports/overview` (`summary`, `monthlySavingsChart`, `compliance`) | `ReportsScreen` | **Concluído** |

---
*IrrigaTech — Matriz de Rastreabilidade Final (Sprint 3).*
