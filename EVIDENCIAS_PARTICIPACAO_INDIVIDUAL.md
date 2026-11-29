# IrrigaTech — Evidências de Participação Individual da Equipe (Sprints 1, 2 e 3)

Este documento registra e comprova a participação individual, as responsabilidades técnicas, os artefatos produzidos e os módulos desenvolvidos por cada um dos **6 integrantes** da equipe **IrrigaTech** ao longo das Sprints 1, 2 e 3 do Projeto Integrador Interdisciplinar II (ADS — SENAI Félix Guisard).

---

## 1. Visão Geral da Equipe e Governança Ágil

O desenvolvimento utilizou a metodologia ágil **Scrum** estruturada em 3 Sprints, com divisão clara de responsabilidades entre Engenharia de Requisitos, Modelagem UML/Banco de Dados, Desenvolvimento Back-End, Desenvolvimento Front-End, Automação IoT/Ciência de Dados e Garantia de Qualidade (QA).

| Nº | Integrante | Papel Principal no Projeto | Foco nas Unidades Curriculares |
| :-: | :--- | :--- | :--- |
| **01** | **Enrico Augusto Pereira Naba** | Analista de Requisitos & Documentação Técnica | Engenharia de Requisitos, ERS v1.0–v3.0 e Cenários de Verificação de RNFs |
| **02** | **João Gustavo Mota Ramos** | Arquiteto UML, Modelagem de Processos & UX | Diagramas UML (Casos de Uso, Sequência, Atividade), Fluxos de RFs e Protótipo |
| **03** | **João Pedro da Cunha Machado** | Engenheiro de Dados, Telemetria IoT & Relatórios BI | Scripts Python de Telemetria, Agregações Temporais e Cálculos de ROI / ESG |
| **04** | **Rodrigo Santos Graça** | Desenvolvedor Front-End Flutter & Responsividade | Componentes Visuais Flutter, Gráficos `fl_chart`, Telas de Monitoramento e Relatórios |
| **05** | **Victor Luiz Koba Batista** | Tech Lead, Desenvolvedor Full-Stack, DBA & DevOps | Arquitetura Back-End Node.js, PostgreSQL (15 tabelas e 8 Migrations), Integração Flutter e Suíte de 78 Testes Automatizados |
| **06** | **Vitório Fraga Motta** | Especialista em Automação, Regras de Negócio & QA | Regras Agronômicas (`RN01`–`RN13`), Protocolos Fail-Safe, Validação de Requisitos e Roteiro da Mostra |

---

## 2. Detalhamento Individual das Contribuições e Evidências

### 2.1. Enrico Augusto Pereira Naba
* **Entregas na Sprint 1:**
  * Levantamento e registro da demanda ativa na plataforma SAGA SENAI (`AGRO TECH GOIÁS` — ID `11889`).
  * Redação da Introdução, Escopo do Produto, Missão, Tabela de Viabilidade Econômica e Justificativa de Negócio no `Documento_ERS_IrrigaTech`.
  * Elaboração do documento **Cenários textuais de verificação para todos os requisitos não funcionais (`RNF01` a `RNF17`)**.
* **Entregas na Sprint 2:**
  * Revisão da conformidade do fluxo principal com os requisitos de alta prioridade (`RF01` a `RF13`) e apoio na documentação executiva (`FLUXO_PRINCIPAL.pdf`).
* **Entregas na Sprint 3:**
  * Consolidação do **Backlog Final (`BACKLOG_FINAL.md`)** com itens concluídos, retirados/adaptados e futuros.
  * Revisão e consolidação final do **Documento ERS v3.0 (`DOCUMENTO_ERS_FINAL.md`)** e verificação de atendimento dos 17 RNFs.

---

### 2.2. João Gustavo Mota Ramos
* **Entregas na Sprint 1:**
  * Elaboração do documento **Especificação textual dos fluxos, subfluxos, alternativas e exceções dos requisitos funcionais (`RF01` a `RF24`)**.
  * Construção do **Diagrama de Casos de Uso**, **Diagrama de Classes** e **Diagramas de Sequência (`Seq01` a `Seq06`)** no Draw.io.
  * Desenvolvimento do documento **Protótipo das 3 principais interfaces e navegação** (Dashboard, Monitoramento, Controle e Relatórios).
* **Entregas na Sprint 2:**
  * Validação de aderência visual das telas implementadas no Flutter frente ao protótipo de alta fidelidade.
* **Entregas na Sprint 3:**
  * Atualização dos **Diagramas UML e Diagrama DER** para refletir fielmente a arquitetura final implementada na Sprint 3 (15 tabelas relacionais, RBAC ADMIN/Operador, exportação PDF/XLSX/CSV e automação por setor).
  * Elaboração da **Matriz de Rastreabilidade Final das Unidades Curriculares (`MATRIZ_RASTREABILIDADE_FINAL.md`)**.

---

### 2.3. João Pedro da Cunha Machado
* **Entregas na Sprint 1:**
  * Pesquisa técnica de componentes IoT (ESP32, sensores capacitivos de solo, DHT22, pluviômetro) e definição das métricas de eficiência hídrica e energética (`RF12`, `RF16`, `RF21`–`RF24`).
  * Apoio na construção da **Matriz de integração das unidades curriculares** (Ciência de Dados e Computação em Nuvem).
* **Entregas na Sprint 2:**
  * Modelagem dos dados iniciais de séries temporais (`sensor_readings`, `weekly_consumption`, `productivity_metrics`) no `seeder.sql`.
* **Entregas na Sprint 3:**
  * Desenvolvimento e validação dos scripts em Python para simulação de telemetria IoT em tempo real (`scripts/populate_telemetry.py` e `scripts/clear_telemetry.py`).
  * Estruturação das janelas de agregação temporal de 1 hora (Umidade e Energia) e 10 minutos (Temperatura e Precipitação) e modelagem do cálculo de **ROI Financeiro Mensal em R$** (`monthly_consumption_history`).

---

### 2.4. Rodrigo Santos Graça
* **Entregas na Sprint 1:**
  * Definição da identidade visual, paleta de cores agronômica e estrutura de navegação mobile/web nos protótipos de tela.
* **Entregas na Sprint 2:**
  * Implementação de componentes visuais compartilhados em Flutter (`lib/core/theme/app_theme.dart`, `lib/widgets/shared/metric_card.dart`, `alert_tile.dart`, `bottom_nav_bar.dart` e `productivity_bar_chart.dart`).
  * Correção de responsividade com `Wrap` e `SingleChildScrollView` para eliminar estouros de tela (*RenderFlex overflow*) (`RNF09`).
* **Entregas na Sprint 3:**
  * Evolução das interfaces `MonitoringScreen` (gráfico horário em colunas e modal de histórico completo do dia), `ReportsScreen` (gráfico mensal de economia em R$ e botões de exportação PDF/XLSX/CSV) e `ProfileScreen` (painel de gerenciamento de usuários para o perfil ADMIN).

---

### 2.5. Victor Luiz Koba Batista
* **Entregas na Sprint 1:**
  * Arquitetura de software da solução, modelagem do Diagrama de Entidade-Relacionamento (DER) e configuração inicial do repositório Git/GitHub.
* **Entregas na Sprint 2:**
  * Implementação completa da API REST em Node.js/Express (`backend/src/server.js`, controllers e routes) com arquitetura de dupla resiliência (*PostgreSQL + In-Memory Fallback*).
  * Criação do schema PostgreSQL (`schema.sql`), sistema de Migrations automáticas (`migrate.js`, `001` e `002`), autenticação `bcrypt`/`JWT` e integração HTTP completa com o Flutter (`ApiService`, `AuthService`, `IrrigationService`).
  * Criação da suíte inicial de testes automatizados (`backend/test/api.test.js` e `test/*.dart`) e documentação da API (`DOCUMENTACAO_API.md`).
* **Entregas na Sprint 3:**
  * Implementação das **Migrations `003` a `008`** no PostgreSQL (totalizando 15 tabelas relacionais).
  * Desenvolvimento dos novos endpoints e regras de backend: snapshots de 1h estáticos por 59 min, alertas condicionais por limiar, automação por setor, múltiplos agendamentos, gerador nativo de PDF vetorial e planilhas XLSX/CSV, separação `ADMIN` Master (`victor@gmail.com`) vs. `Operador`, gerenciamento de dispositivos IoT (`RF14`/`RF19`) e validação física de leituras (`RNF04`/`RN04`).
  * Expansão e execução da suíte final de **78 testes automatizados (49 Backend + 29 Frontend com 100% de aprovação)** e versionamento final na branch `main`.

---

### 2.6. Vitório Fraga Motta
* **Entregas na Sprint 1:**
  * Elaboração da **Lista priorizada de requisitos funcionais (`RF01`–`RF24`), requisitos não funcionais (`RNF01`–`RNF17`) e regras de negócio (`RN01`–`RN13`)**.
  * Modelagem dos Diagramas de Atividade (Detecção de Falha no Sensor e Visualizar Relatório de Funcionamento).
* **Entregas na Sprint 2:**
  * Especificação e validação das regras de segurança crítica: bloqueio de setores em falha mecânica/vazamento (`Setor C`) e protocolo de Parada de Emergência com snapshot e restauração de setores.
  * Redação do `REGISTRO_DIFICULDADES_DECISOES.md`.
* **Entregas na Sprint 3:**
  * Validação das regras agronômicas de suspensão por precipitação (`RN04`), filtragem de dados inválidos (`RN05`) e rastreabilidade de eventos (`RN07`, `RN08`).
  * Elaboração do **Registro das Limitações e Propostas de Evolução (`REGISTRO_LIMITACOES_EVOLUCAO.md`)**, **Manual de Instalação e Execução (`MANUAL_INSTALACAO_EXECUCAO.md`)** e **Roteiro de Apresentação da Mostra (`APRESENTACAO_MOSTRA.md`)**.

---

## 3. Evidências de Commits e Histórico de Versionamento no Git

O histórico de commits na branch `main` do repositório comprova a evolução incremental e contínua do projeto desde a concepção até a conclusão da Sprint 3:

| Hash / Marco | Descrição da Entrega Versionada | Sprint |
| :--- | :--- | :---: |
| `d7a18f2` / `3f7c643` | Estruturação inicial do repositório, proposta do projeto e setup Flutter multiplataforma | Sprint 1 |
| `2c63589` / `f278331` | Implementação das telas baseadas no protótipo, tema visual e estado reativo (`Provider`) | Sprint 2 |
| `93df4b1` / `0e33b37` | Desenvolvimento da API REST Node.js, schema PostgreSQL para DBeaver e seeders iniciais | Sprint 2 |
| `796f8d2` / `25b1da7` | Módulo de Login/Perfil, sistema de migrations automáticas, documentação técnica e suíte de testes | Sprint 2 |
| `589c36e` | Organização da Dashboard: status geral, alertas condicionais do banco e snapshots horários de 1h (`Migration 003`) | Sprint 3 |
| `4bc0c05` | Monitoramento: scripts Python de telemetria, médias de 1h/10min, consumo de energia e histórico diário (`Migration 004`) | Sprint 3 |
| `514876a` | Controle: automação individual por setor, exclusão com confirmação e múltiplos agendamentos (`Migration 005`) | Sprint 3 |
| `4f32bc8` | Relatórios: resumo mensal do banco, cálculo de ROI em R$, gráfico vetorial em PDF e exportação XLSX/CSV (`Migration 006`) | Sprint 3 |
| `c7240ba` | Perfil & RBAC: separação de permissões ADMIN Master e Operador no banco e cadastro de usuários pelo ADMIN (`Migration 007`) | Sprint 3 |
| **Entrega Final Sprint 3** | Conformidade completa ERS v3.0 (`Migration 008`: RNF04, RN04, RF03, RF14, RF19, RF21), 78 testes automatizados 100% aprovados e pacote completo de documentação final da Sprint 3 | Sprint 3 |

---
*IrrigaTech — Registro Oficial de Evidências de Participação Individual (Sprint 3).*
