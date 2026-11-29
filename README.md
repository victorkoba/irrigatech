# IrrigaTech — Sistema Inteligente de Irrigação e Automação Agrícola (MVP Final — Sprint 3)

Plataforma integrada de **Internet das Coisas (IoT)**, automação de pivôs e válvulas por setor, telemetria em tempo real (solo, clima, água e energia), inteligência financeira de **Retorno sobre Investimento (ROI em R$)** e exportação auditável (**PDF, XLSX e CSV**) para o agronegócio sustentável.

> **Origem da Demanda:** Projeto desenvolvido no âmbito da **Plataforma SAGA SENAI de Inovação** (Demanda ID `11889` — **AGRO TECH GOIÁS / GO**) pelo Curso Superior de Tecnologia em Análise e Desenvolvimento de Sistemas (ADS) da **Faculdade de Tecnologia SENAI Félix Guisard (Taubaté/SP)**.

---

## 1. Arquitetura da Solução (4 Camadas Integradas)

1. **Banco de Dados Relacional (`PostgreSQL 14+`):** Estruturado em **15 tabelas relacionais** (`backend/database/schema.sql`) com pipeline autônomo de **8 Migrations Versionadas (`001` a `008`)** executadas automaticamente na inicialização.
2. **Back-End de Automação e BI (`Node.js / Express`):** API REST na porta `3000` com **28 endpoints**, validação de faixa física de sensores (`RNF04`), suspensão automática por precipitação (`RN04`), protocolo *Fail-Safe* de Parada de Emergência com snapshot e arquitetura de **Dupla Resiliência** (*PostgreSQL + Fallback In-Memory com Zero Downtime*).
3. **Telemetria e Simulação IoT (`Python 3 / ESP32`):** Scripts (`scripts/populate_telemetry.py` e `scripts/clear_telemetry.py`) que simulam nós sensores enviando leituras contínuas de umidade do solo, temperatura, umidade do ar, precipitação, consumo de água e energia elétrica.
4. **Front-End Multiplataforma (`Flutter 3.13+`):** Aplicativo responsivo compatível com **Google Chrome (Web)**, **Android** e **Windows Desktop**, organizado em 5 módulos: **Dashboard**, **Controle**, **Monitoramento**, **Relatórios** e **Perfil (RBAC)**.

---

## 2. Como Executar a Aplicação Completa

### Pré-requisitos
* [Node.js](https://nodejs.org/) (v18.x ou superior) e `npm`
* [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.13.3 ou superior)
* [Docker Desktop](https://www.docker.com/) ou **PostgreSQL 14+** local na porta `5432` *(opcional graças ao modo In-Memory Fallback)*
* [Python 3.8+](https://www.python.org/) *(para executar os scripts de simulação de telemetria IoT)*

---

### Passo 1 — Inicializar o Banco de Dados e Migrations

```bash
# 1. Entre na pasta do backend
cd backend

# 2. Suba o container PostgreSQL via Docker (opcional)
docker compose up -d

# 3. Instale as dependências do Node.js
npm install

# 4. Execute as 8 migrations para criar/atualizar as 15 tabelas e dados iniciais
npm run migrate
```

---

### Passo 2 — Iniciar e Testar o Back-End (API REST)

No diretório `backend`:
```bash
# Iniciar a API em modo desenvolvimento (auto-reload na porta 3000)
npm run dev

# Ou iniciar em modo produção
npm start

# Executar a suíte de 49 testes automatizados de integração da API
npm test
```
* **URL Base da API:** `http://localhost:3000/api`
* **Health Check:** `http://localhost:3000/api/health`

---

### Passo 3 — Executar o Simulador Python de Telemetria IoT (Opcional)

Em outro terminal na raiz do projeto (`irrigatech`):
```bash
# Popula o histórico inicial de 24h e envia novas leituras a cada 5 segundos
python scripts/populate_telemetry.py

# Ou executa apenas 1 ciclo de ingestão:
python scripts/populate_telemetry.py --once

# Para limpar toda a telemetria do banco:
python scripts/clear_telemetry.py
```

---

### Passo 4 — Executar e Testar o Front-End (Flutter)

Em outro terminal na raiz do projeto (`irrigatech`):
```bash
# 1. Instalar dependências do Flutter
flutter pub get

# 2. Executar a suíte de 29 testes automatizados (Modelos, Serviços e Widgets)
flutter test

# 3. Executar o aplicativo no Google Chrome (Web)
flutter run -d chrome

# Ou no Windows Desktop / Android:
# flutter run -d windows
# flutter run -d android
```

---

## 3. Credenciais de Acesso e Controle de Permissões (RBAC)

O sistema separa os níveis de acesso no banco de dados entre **ADMIN (Master Único)** e **Operador**:

| Perfil | E-mail | Senha | Permissões |
| :--- | :--- | :---: | :--- |
| **ADMIN (Master)** | `victor@gmail.com` | `123456` | Acesso total + **Cadastro e listagem de novos operadores na aba Perfil** |
| **Operador** | `operador@irrigatech.com` | `123456` | Monitoramento, controle de setores, agendamentos, parada de emergência e relatórios |

---

## 4. Entregáveis Oficiais e Documentação Técnica (Sprint 3 Final)

Todos os documentos exigidos nas Sprints 1, 2 e 3 estão versionados no repositório e sincronizados no Google Drive do projeto:

| Entregável da Sprint 3 | Arquivo no Repositório | Descrição |
| :--- | :---: | :--- |
| **ERS Final (Versão 3.0)** | [DOCUMENTO_ERS_FINAL.md](./DOCUMENTO_ERS_FINAL.md) | Especificação completa (24 RFs, 17 RNFs, 13 RNs), 15 tabelas e diagramas UML/DER atualizados |
| **Documentação da API REST** | [DOCUMENTACAO_API.md](./DOCUMENTACAO_API.md) | Catálogo técnico dos 28 endpoints REST, payloads JSON, códigos HTTP e DER |
| **Relatório e Evidências de Testes** | [EVIDENCIAS_TESTES.md](./EVIDENCIAS_TESTES.md) | Resultado das **78 verificações automatizadas** (49 Backend + 29 Frontend — 100% aprovadas) e validação dos 17 RNFs |
| **Matriz de Rastreabilidade (UCs)** | [MATRIZ_RASTREABILIDADE_FINAL.md](./MATRIZ_RASTREABILIDADE_FINAL.md) | Integração das Unidades Curriculares com requisitos, código-fonte e testes |
| **Manual de Instalação e Execução** | [MANUAL_INSTALACAO_EXECUCAO.md](./MANUAL_INSTALACAO_EXECUCAO.md) | Guia passo a passo de instalação, banco PostgreSQL/Docker, scripts Python e execução |
| **Backlog Final do Produto** | [BACKLOG_FINAL.md](./BACKLOG_FINAL.md) | Itens concluídos (Sprints 1–3), itens retirados/adaptados com justificativa e backlog futuro |
| **Limitações e Propostas de Evolução** | [REGISTRO_LIMITACOES_EVOLUCAO.md](./REGISTRO_LIMITACOES_EVOLUCAO.md) | Limitações técnicas do MVP e roadmap de evolução para produção (LoRaWAN, MQTT, IA, Multi-Tenant) |
| **Registro de Dificuldades e Decisões** | [REGISTRO_DIFICULDADES_DECISOES.md](./REGISTRO_DIFICULDADES_DECISOES.md) | Histórico de engenharia, decisões arquiteturais e lições aprendidas |
| **Apresentação da Mostra** | [APRESENTACAO_MOSTRA.md](./APRESENTACAO_MOSTRA.md) | Estrutura de 12 slides, pitch executivo e roteiro de demonstração ao vivo para a Mostra |
| **Participação Individual** | [EVIDENCIAS_PARTICIPACAO_INDIVIDUAL.md](./EVIDENCIAS_PARTICIPACAO_INDIVIDUAL.md) | Detalhamento das entregas, módulos e commits de cada integrante nas Sprints 1, 2 e 3 |
| **Banco de Dados Consolidado (SQL)** | [backend/database/schema.sql](./backend/database/schema.sql) | DDL + Seed completo das 15 tabelas relacionais compatível com DBeaver, pgAdmin e psql |

---

## 5. Resumo das Funcionalidades Implementadas

* **Dashboard Executivo:** Status geral (`ATIVO`/`SUSPENSO`), próxima irrigação agendada, cards de média consolidada de **1 em 1 hora** (estáticos por 59 minutos via `dashboard_hourly_snapshots`) e alertas críticos gerados exclusivamente quando algum setor ultrapassa limites reais de água (`>= 80 m³/h`), energia (`>= 100 kWh`) ou temperatura (`>= 35°C`).
* **Controle Agronômico por Setor & Fail-Safe:** Cadastro, edição e exclusão de setores; configuração individual de umidade ideal, gatilho mínimo e corte máximo; acionamento automático imediato quando `umidade < ideal`; suspensão automática sob precipitação suficiente (`>= 10 mm`, `RN04`); bloqueio de setores com vazamento (`Setor C`); **Parada de Emergência** com snapshot e restauração dos setores ativos; CRUD de múltiplos agendamentos (`irrigation_schedules`).
* **Monitoramento IoT em Janelas de 1h e 10min:** Médias de 1 hora para Umidade do Solo e Consumo de Energia; médias de 10 minutos para Temperatura e Precipitação; gráfico horário em colunas; modal **Ver Todo o Histórico do Dia**; gerenciamento de dispositivos IoT e detecção de falhas (`RF14`, `RF19`); filtragem de leituras fora da faixa física (`RNF04`).
* **Relatórios Financeiros (ROI em R$) e Exportação:** Histórico mensal (`Abr/26` a `Out/26`) com cálculo real de economia hídrica (`R$ 3,85/m³`) e energética (`R$ 0,78/kWh`), log de eventos de acionamento, comparativo de produtividade (`sacas/ha`) e download nativo em **PDF Vetorial**, **XLSX (Excel)** e **CSV**.

---

## 6. Equipe de Desenvolvimento

| Nº | Integrante | Papel Principal |
| -: | :--- | :--- |
| 01 | **Enrico Augusto Pereira Naba** | Engenharia de Requisitos, ERS & Backlog |
| 02 | **João Gustavo Mota Ramos** | Modelagem UML, Fluxos de RFs, Prototipação & Matriz de UCs |
| 03 | **João Pedro da Cunha Machado** | Ciência de Dados, Scripts Python IoT & Modelagem de ROI |
| 04 | **Rodrigo Santos Graça** | Front-End Flutter, Gráficos & Responsividade |
| 05 | **Victor Luiz Koba Batista** | Arquitetura Full-Stack, Back-End Node.js, PostgreSQL & Testes Automatizados |
| 06 | **Vitório Fraga Motta** | Automação, Regras de Negócio, QA & Documentação de Implantação |

---
**IrrigaTech** — *Tecnologia aplicada para uma irrigação mais inteligente, eficiente e sustentável.*
