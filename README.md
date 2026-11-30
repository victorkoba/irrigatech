# IrrigaTech — Sistema Inteligente de Irrigação e Automação Agrícola (MVP Final — Sprint 3)

Plataforma integrada de **Internet das Coisas (IoT)**, automação de pivôs e válvulas por setor, telemetria em tempo real (solo, clima, água e energia), inteligência financeira de **Retorno sobre Investimento (ROI em R$)** e exportação auditável (**PDF, XLSX e CSV**) para o agronegócio sustentável.

> **Origem da Demanda SAGA SENAI:** Projeto desenvolvido para atender à demanda real da indústria **AGRO TECH GOIÁS (GO)** — *"Sistema Inteligente para o Agronegócio"* (ID SAGA `11889`), no Curso Superior de Tecnologia em Análise e Desenvolvimento de Sistemas (ADS — 2º Semestre / 2026) da **Faculdade de Tecnologia SENAI Félix Guisard (Taubaté/SP)**, sob orientação dos **Profs. Wesley Fioreze e Marcelo Tuba**.

---

## 1. Problema Industrial

Empresas e produtores do agronegócio que utilizam sistemas de irrigação manuais enfrentam gargalos operacionais e financeiros severos decorrentes da ausência de automação e monitoramento baseado em dados:
* **Alto desperdício de água:** Irrigação acionada empiricamente sem medição precisa da umidade do solo por talhão ou sem suspensão imediata em caso de chuva.
* **Custos elevados de energia elétrica:** Bombeamento hídrico excessivo e falta de controle horário e de eficiência energética (`kWh`).
* **Baixa precisão agronômica e perda de produtividade:** Atrasos no manejo manual provocam estresse hídrico ou saturação excessiva do solo, reduzindo o rendimento da safra (`sacas/ha`).
* **Falta de rastreabilidade e relatórios auditáveis:** Dificuldade em comprovar economia hídrica e energética para obtenção de certificações ambientais e linhas de **Crédito Rural Sustentável**.
* **Alto custo das soluções importadas:** Equipamentos automatizados disponíveis no mercado são majoritariamente importados, inviabilizando a adoção por pequenos e médios produtores nacionais.

---

## 2. Escopo do Produto

O **IrrigaTech** entrega um MVP completo, funcional e de baixo custo que automatiza o ciclo de irrigação de ponta a ponta:

### 2.1. Escopo Obrigatório Entregue no MVP
1. **Monitoramento Telemétrico em Tempo Real (`RF01` a `RF05`, `RF09`, `RF18`):** Coleta e validação física de umidade do solo (`%`), temperatura ambiente (`°C`), umidade relativa do ar (`%`), precipitação (`mm`), consumo de água (`m³/h`) e energia elétrica (`kWh`), com agregação inteligente em janelas de **1 hora** (umidade e energia) e **10 minutos** (temperatura e precipitação), gráfico horário de colunas e histórico completo do dia.
2. **Automação por Setor, Suspensão por Chuva e Controle Remoto (`RF06` a `RF08`, `RF10`, `RF15`, `RN01` a `RN09`):** Cadastro, edição e exclusão de setores agrícolas com parâmetros individuais (umidade ideal, gatilho mínimo, corte máximo e chave Liga/Desliga); acionamento automático quando a umidade cai abaixo da ideal; suspensão automática sob precipitação suficiente (`>= 10 mm`); bloqueio *fail-safe* de setores em falha/vazamento (`Setor C`); **Parada de Emergência (Desligar Tudo)** com snapshot dos setores ativos e restauração fiel ao reativar; e múltiplos agendamentos programados.
3. **Dashboard Executivo e Alertas Condicionais (`RF09`, `RF10`, `RF19`, `RNF07`):** Painel geral com status do sistema (`ATIVO`/`SUSPENSO`), próxima irrigação agendada, cards de média consolidada de 1 em 1 hora (estáticos por 59 minutos) e mural de alertas críticos disparados exclusivamente quando um setor apresenta valores muito altos de água (`>= 80 m³/h`), energia (`>= 100 kWh`) ou temperatura (`>= 35°C`).
4. **Relatórios Gerenciais, ROI Financeiro (R$) e Exportação (`RF11`, `RF12`, `RF16`, `RF17`, `RF21` a `RF24`, `RNF17`):** Histórico mensal real no banco de dados com cálculo de economia de água (`R$ 3,85/m³`), energia (`R$ 0,78/kWh`) e **ROI Mensal em R$**, registro de eventos de acionamento, comparativo de produtividade (`sacas/ha`) e exportação nativa em **PDF Vetorial**, **XLSX (Excel)** e **CSV**.
5. **Segurança e Controle de Níveis de Acesso — RBAC (`RF13`, `RF20`, `RNF05`, `RN06`, `RN11`):** Autenticação via `bcrypt` e `JWT`, separação estrita no banco entre **ADMIN Master Único** (`victor@gmail.com`) e **Operador** (`operador@irrigatech.com`), remoção de auto-cadastro público no login e gerenciamento de novos operadores exclusivo na aba **Perfil** pelo ADMIN.

---

## 3. Arquitetura da Solução

A plataforma é estruturada em **4 camadas integradas** com arquitetura de dupla resiliência (*Zero Downtime*):

```mermaid
flowchart LR
    subgraph IoT["1. Camada IoT & Telemetria"]
        ESP["Sensores Solo & Clima (ESP32)"]
        PY["Scripts Python (populate / clear)"]
    end
    subgraph API["2. Back-End (Node.js / Express)"]
        REST["API REST (28 Endpoints)"]
        ENG["Motor de Automação, RNF04 & Fail-Safe"]
        AUTH["Auth Bcrypt/JWT & RBAC"]
    end
    subgraph DB["3. Persistência Relacional"]
        PG[("PostgreSQL 14+\n15 Tabelas | 8 Migrations")]
        MEM["Fallback In-Memory\n(Paridade 100%)"]
    end
    subgraph UI["4. Front-End (Flutter 3.13+)"]
        APP["App Responsivo (Web / Android / Desktop)"]
        EXP["Exportador Nativo PDF / XLSX / CSV"]
    end

    ESP --> REST
    PY --> REST
    REST --> ENG
    REST --> AUTH
    ENG --> PG
    ENG -.-> MEM
    APP <--> REST
    APP --> EXP
```

* **Banco de Dados Relacional (`PostgreSQL 14+`):** 15 tabelas relacionais (`users`, `automation_settings`, `sectors`, `iot_devices`, `sensor_readings`, `alerts`, `dashboard_hourly_snapshots`, `sector_monitoring_snapshots`, `irrigation_schedules`, `monthly_consumption_history`, `irrigation_events`, `productivity_metrics`, `weekly_consumption`, `system_metadata`, `system_features`) gerenciadas por 8 migrations automáticas (`001` a `008`).
* **Back-End (`Node.js / Express`):** API REST modular na porta `3000` com chaveamento transparente para modo *In-Memory Fallback* caso o PostgreSQL local esteja offline.
* **Front-End (`Flutter / Provider`):** Aplicativo multiplataforma com sincronização reativa automática a cada 5 segundos.
* **Simulação de Telemetria (`Python 3`):** Scripts de ingestão contínua e disparo de cenários críticos para demonstração em tempo real.

---

## 4. Como Executar a Aplicação Completa

### Pré-requisitos
* [Node.js](https://nodejs.org/) (v18.x ou superior) e `npm`
* [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.13.3 ou superior)
* [Docker Desktop](https://www.docker.com/) ou **PostgreSQL 14+** local na porta `5432` *(opcional graças ao modo In-Memory Fallback)*
* [Python 3.8+](https://www.python.org/) *(para executar os scripts de telemetria ao vivo)*

---

### Passo 1 — Inicializar o Banco de Dados e o Back-End (Terminal 1)

```bash
# 1. Acesse a pasta do backend
cd backend

# 2. (Opcional) Suba o container PostgreSQL via Docker
docker compose up -d

# 3. Instale as dependências e execute as 8 migrations
npm install
npm run migrate

# 4. Inicie o servidor da API REST na porta 3000
npm run dev
```
* **API ativa em:** `http://localhost:3000/api` | **Health Check:** `http://localhost:3000/api/health`

---

### Passo 2 — Iniciar o Aplicativo Front-End Flutter (Terminal 2)

Na raiz do projeto (`irrigatech`):
```bash
# 1. Instalar pacotes do Flutter
flutter pub get

# 2. Executar o aplicativo no Google Chrome
flutter run -d chrome
```

#### Credenciais de Acesso (RBAC)
| Perfil | E-mail | Senha | Permissões |
| :--- | :--- | :---: | :--- |
| **ADMIN (Master Único)** | `victor@gmail.com` | `123456` | Acesso total + **Cadastro e listagem de operadores na aba Perfil** |
| **Operador de Campo** | `operador@irrigatech.com` | `123456` | Monitoramento, controle de setores, agendamentos, emergência e relatórios |

---

### Passo 3 — Executar os Scripts Python de Telemetria Ao Vivo (Terminal 3)

Na raiz do projeto (`irrigatech`):
```bash
# Modo Contínuo (envia leituras a cada 10s e simula pico crítico a cada 3 ciclos):
python scripts/populate_telemetry.py

# Disparo Imediato de Alerta Crítico na Dashboard + Acionamento Automático no Setor B:
python scripts/populate_telemetry.py --critico

# Normalização Imediata (remove alertas críticos da Dashboard):
python scripts/populate_telemetry.py --normal

# Limpeza Total da Telemetria no Banco:
python scripts/clear_telemetry.py
```

---

### Passo 4 — Executar a Suíte de 78 Testes Automatizados

```bash
# 1. Testes de Integração da API e Banco de Dados (49 testes em 9 suítes)
cd backend && npm test

# 2. Testes Unitários, Regras de Negócio e Widgets do Flutter (29 testes em 4 suítes)
flutter test
```

---

## 5. Evolução e Pendências da Sprint 2 Resolvidas na Sprint 3

| Módulo | Evolução Implementada e Validada na Sprint 3 |
| :--- | :--- |
| **Dashboard** | Status geral integrado ao banco; alertas críticos condicionais (disparam apenas quando água, energia ou temperatura ultrapassam o limite e somem ao normalizar); cards de média de 1 em 1 hora estáticos por 59 min (`Migration 003`). |
| **Monitoramento** | Scripts Python (`populate_telemetry.py` e `clear_telemetry.py`); janelas reais de 1h (umidade e energia) e 10min (temperatura e precipitação); gráfico horário em colunas e modal de histórico completo do dia (`Migration 004`). |
| **Controle** | Automação individual por setor (umidade ideal, gatilho, corte, chave Liga/Desliga); exclusão com modal de confirmação; Parada de Emergência com snapshot e restauração; CRUD de múltiplos agendamentos com relógio (`Migration 005`). |
| **Relatórios** | Histórico mensal no banco (`monthly_consumption_history`), cálculo real de economia e ROI em R$ vs. mês anterior, exportação do gráfico em **PDF vetorial** e exportação de relatórios reais em **XLSX** e **CSV** (`Migration 006`). |
| **Perfil & Segurança** | Separação no banco entre `ADMIN` único (`victor@gmail.com`) e `Operador`; remoção do auto-cadastro público no login e inclusão do gerenciamento/cadastro de operadores na aba Perfil pelo ADMIN (`Migration 007`). |
| **Validações & IoT** | Rejeição de leituras fora da faixa física (`RNF04`/`RN05`), suspensão automática por precipitação (`RN04`), umidade do ar (`RF03`), gestão de dispositivos IoT e falhas (`RF14`/`RF19`) e registro de produtividade (`RF21`) (`Migration 008`). |

---

## 6. Documentação Técnica e Entregáveis

| Documento | Formato | Descrição |
|:---|:---:|:---|
| **Manual da API REST** | [MD](./DOCUMENTACAO_API.md) | Catálogo dos 28 endpoints REST, contratos JSON e modelagem das 15 tabelas PostgreSQL |
| **Evidências de Testes e Rastreabilidade** | [MD](./EVIDENCIAS_TESTES.md) | Relatório dos 78 testes automatizados (funcionais, integração, limites, RNF, usabilidade) e Matriz Problema × Requisito × Teste |
| **Registro de Engenharia** | [MD](./REGISTRO_DIFICULDADES_DECISOES.md) | Dificuldades enfrentadas, decisões de arquitetura e evolução de escopo |
| **Banco de Dados Consolidado** | [SQL](./backend/database/schema.sql) | DDL + Seed completo das 15 tabelas relacionais compatível com DBeaver, pgAdmin e psql |

> **Nota:** Os demais entregáveis da Sprint 3 (ERS Final v3.0, 11 Diagramas UML/DER atualizados, Matriz de Rastreabilidade das UCs, Manual de Instalação, Backlog Final, Registro de Limitações e Propostas de Evolução, Apresentação da Mostra e Evidências de Participação Individual) estão organizados na pasta `SPRINT 3` do Google Drive da equipe.

---

## 7. Equipe de Desenvolvimento

| Nº | Integrante | Papel Principal e Contribuições |
| -: | :--- | :--- |
| 01 | **Enrico Augusto Pereira Naba** | Engenharia de Requisitos, ERS v1.0–v3.0, Cenários de RNF & Backlog Final |
| 02 | **João Gustavo Mota Ramos** | Modelagem UML (Casos de Uso, Classes, Sequência), Fluxos de RF, Protótipo & Matriz de UCs |
| 03 | **João Pedro da Cunha Machado** | Ciência de Dados, Scripts Python de Telemetria IoT, Janelas Temporais & Cálculo de ROI |
| 04 | **Rodrigo Santos Graça** | Front-End Flutter, Gráficos Analíticos, Exportação & Responsividade de Interfaces |
| 05 | **Victor Luiz Koba Batista** | Arquitetura Full-Stack, API Node.js, PostgreSQL (15 Tabelas / 8 Migrations) & 78 Testes Automatizados |
| 06 | **Vitório Fraga Motta** | Regras de Negócio Agronômicas, Protocolos Fail-Safe, QA, Manual de Implantação & Mostra |

---
**IrrigaTech** — *Tecnologia aplicada para uma irrigação mais inteligente, eficiente e sustentável.*
