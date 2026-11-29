# IrrigaTech — Registro de Dificuldades, Decisões Técnicas e Mudanças de Escopo (Versão Final — Sprint 3)

Documento de Engenharia de Software, Arquitetura, Evolução Incremental e Gestão Operacional do Projeto.

---

## 1. Sumário Executivo

Este documento consolida o histórico completo de engenharia do projeto **IrrigaTech** ao longo das **Sprints 1, 2 e 3**, registrando os desafios técnicos enfrentados pela equipe, as decisões arquiteturais adotadas para superá-los e os refinamentos de escopo realizados até a entrega do MVP final.

O ecossistema final entregue na Sprint 3 é composto por:
* **Aplicativo Multiplataforma (Web/Mobile/Desktop):** Interface responsiva em **Flutter** com gerenciamento de estado reativo (`Provider`), gráficos analíticos e exportador multiplataforma de arquivos.
* **Backend de Automação e BI:** API REST em **Node.js/Express** (28 endpoints) com dupla resiliência de dados (*PostgreSQL + In-Memory Fallback*) e 8 migrations automáticas.
* **Banco de Dados Relacional:** **PostgreSQL 14+** estruturado em **15 tabelas relacionais** com integridade referencial, snapshots horários e constraints de segurança RBAC.
* **Simulador de Telemetria IoT:** Scripts em **Python 3** (`populate_telemetry.py` e `clear_telemetry.py`) para ingestão contínua e testes de carga/monitoramento.
* **Garantia de Qualidade:** Bateria de **78 testes automatizados** (49 testes de integração no Backend + 29 testes unitários e de widgets no Frontend, com **100% de aprovação**).

---

## 2. Registro de Dificuldades Enfrentadas e Soluções Implementadas

### 2.1. Paridade de Estado entre PostgreSQL e Fallback In-Memory (Sprints 2 e 3)
* **Descrição do Problema:** Em paradas de emergência (`POST /api/irrigation/emergency-stop`), atualizações de parâmetros de setores (`PUT /api/sectors/:id`), ingestão de leituras críticas (`POST /api/monitoring/readings`) e limpeza/repopulação de histórico (`DELETE /api/monitoring/clear` e `POST /api/monitoring/seed-history`), pequenas diferenças entre o fluxo SQL e o fluxo em memória podiam causar divergências quando o PostgreSQL estava desligado.
* **Solução Implementada:** Implementou-se paridade estrita entre as funções `evaluateSectorAutomationDb` e `evaluateSectorAutomationFallback` no `sectorController.js`, sincronização direta de `fallbackSectors` durante a ingestão de telemetria no `monitoringController.js` e restauração determinística de `fallbackReadings` e `fallbackWeekly`, garantindo que todos os 49 testes da API passem com 100% de sucesso tanto com PostgreSQL ativo quanto em modo *In-Memory*.

### 2.2. Evolução Incremental de Schema em Instâncias PostgreSQL Pré-existentes
* **Descrição do Problema:** À medida que o projeto evoluiu de 8 tabelas na Sprint 2 para **15 tabelas na Sprint 3** (adicionando snapshots horários, janelas de 1h/10min, múltiplos agendamentos, histórico mensal de ROI, controle RBAC de único ADMIN e dispositivos IoT), bancos PostgreSQL já criados precisavam ser atualizados sem perda de dados.
* **Solução Implementada:** Expansão do pipeline nativo de migrations (`backend/database/migrations/001` até `008`), controlado pela tabela `schema_migrations` e executado automaticamente no boot do servidor (`db.js`), além da consolidação do script transacional completo em `backend/database/schema.sql`.

### 2.3. Estabilidade Visual dos Indicadores da Dashboard vs. Alta Frequência do Script Python
* **Descrição do Problema:** Com o script Python (`populate_telemetry.py`) enviando novas leituras a cada 5 segundos, os cards principais da Dashboard oscilavam continuamente a cada atualização, dificultando a leitura executiva pelo gestor agrícola.
* **Solução Implementada:** Criou-se a tabela `dashboard_hourly_snapshots` (`Migration 003`) e a rotina `getOrCalculateHourlySnapshot`: a Dashboard calcula a média consolidada das leituras da última 1 hora e mantém esse snapshot estático durante os 59 minutos seguintes, enquanto a aba de Monitoramento exibe janelas específicas de 1 hora (umidade do solo e energia) e 10 minutos (temperatura e precipitação) (`Migration 004`).

### 2.4. Geração e Download Multiplataforma de Arquivos PDF, XLSX e CSV
* **Descrição do Problema:** O requisito `RF23` exigia exportação de relatórios em múltiplos formatos (PDF, XLSX e CSV) funcionando tanto no Flutter Web (Chrome) quanto em dispositivos nativos (Android/Windows), sem depender de bibliotecas binárias externas pesadas no backend.
* **Solução Implementada:** No backend (`reportController.js`), desenvolveu-se um gerador nativo de **PDF vetorial (`%PDF-1.4`)** que desenha o gráfico de barras de Economia Mensal em R$ e a tabela analítica, além de um construtor **XML SpreadsheetML (`.xlsx`)** compatível com Microsoft Excel e exportador **CSV**. No Flutter (`lib/services/file_downloader/`), implementou-se exportação condicional multiplataforma (`file_downloader_web.dart` e `file_downloader_io.dart`).

### 2.5. Controle de Segurança contra Auto-Cadastro Público Não Autorizado (`RNF05` e `RN06`)
* **Descrição do Problema:** Na versão inicial, a tela de Login permitia que qualquer visitante clicasse em "Cadastre-se" e criasse uma conta com acesso aos controles de irrigação.
* **Solução Implementada:** Na `Migration 007`, aplicou-se uma constraint relacional e índice único parcial no PostgreSQL garantindo que apenas o usuário master (`victor@gmail.com`) possua o perfil `ADMIN`, enquanto todos os demais recebem o perfil `Operador`. O link de auto-cadastro público foi removido da tela de Login, e o cadastro de novos operadores foi transferido exclusivamente para a aba **Perfil** quando autenticada pelo `ADMIN`.

---

## 3. Matriz Resumo de Decisões Arquiteturais (Sprints 1 a 3)

| ID | Área Afetada | Decisão Técnica Adotada | Resultado Obtido |
| :--- | :--- | :--- | :--- |
| **D1** | Backend / DB | Arquitetura *Dual-Mode* (PostgreSQL + In-Memory Fallback com paridade 100%) | *Zero Downtime* em qualquer ambiente de teste ou demonstração |
| **D2** | Banco de Dados | Pipeline autônomo de 8 Migrations (`001` a `008`) + `schema.sql` consolidado | Evolução limpa para 15 tabelas relacionais sem quebra de dados |
| **D3** | Qualidade (QA) | Uso de `node:test` nativo (49 testes) + `flutter test` (29 testes) | 78 testes automatizados executados em menos de 4 segundos |
| **D4** | Segurança / RBAC | Hash `bcrypt`, token `JWT` e índice único de `ADMIN` Master no PostgreSQL | Atendimento rigoroso a `RF13`, `RF20`, `RNF05`, `RN06` e `RN11` |
| **D5** | Telemetria IoT | Scripts Python + validação de faixa física (`RNF04`) e corte por chuva (`RN04`) | Proteção contra leituras corrompidas e economia automática sob chuva |
| **D6** | Dashboard / BI | Snapshots horários estáticos por 59 min e alertas condicionais por limiar | Eliminação de alertas falsos e estabilidade visual dos KPIs |
| **D7** | Relatórios | Cálculo real de ROI em R$ (`R$ 3,85/m³` e `R$ 0,78/kWh`) + PDF/XLSX/CSV nativos | Suporte auditável para certificações ambientais e Crédito Rural Verde |

---
*IrrigaTech — Registro Oficial de Dificuldades, Decisões Técnicas e Mudanças de Escopo (Sprint 3 Final).*
