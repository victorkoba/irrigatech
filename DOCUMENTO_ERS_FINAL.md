# Curso Superior de Tecnologia em Análise e Desenvolvimento de Sistemas
# Especificação dos Requisitos do Software e Análise do Projeto — IrrigaTech
## Versão 3.0 (Entrega Final — Sprint 3)

**Equipe:**
* Enrico Augusto Pereira Naba
* João Gustavo Mota Ramos
* João Pedro da Cunha Machado
* Rodrigo Santos Graça
* Victor Luiz Koba Batista
* Vitório Fraga Motta

**Professores Orientadores:** Prof.º Wesley Fioreze e Prof.º Marcello Benevides  
**Instituição:** Faculdade de Tecnologia SENAI Félix Guisard — Taubaté, 2026

---

## Histórico das Revisões

| Data | Versão | Descrição | Autor |
| :--- | :---: | :--- | :--- |
| **05/09/2026** | 1.0 | Criação inicial do documento de Especificação de Requisitos de Software (Sprint 1). | Equipe IrrigaTech |
| **25/10/2026** | 2.0 | Inserção de novos diagramas, implementação do fluxo principal e melhorias estruturais (Sprint 2). | Equipe IrrigaTech |
| **29/11/2026** | 3.0 | Consolidação final do MVP (Sprint 3): atualização da arquitetura implementada, 15 tabelas PostgreSQL (Migrations 001–008), 28 endpoints REST, scripts Python de telemetria, RBAC ADMIN/Operador, exportação PDF/XLSX/CSV, diagramas UML/DER coerentes com o código final e 78 testes automatizados aprovados. | Equipe IrrigaTech |

---

## 1. Introdução

O agronegócio brasileiro enfrenta um gargalo crítico na gestão de seus recursos hídricos e energéticos: a dependência de sistemas de irrigação manuais. No cenário tradicional, o manejo da água em propriedades rurais ainda depende de processos empíricos e decisões baseadas em percepção visual, gerando desperdício de água, consumo excessivo de energia elétrica e perda de produtividade agrícola.

Este projeto tem origem em uma demanda real de inovação identificada junto à empresa **AGRO TECH GOIÁS**, do setor de Tecnologia da Informação, sediada em Goiás (GO), por meio da **Plataforma SAGA de Inovação do SENAI** (Demanda ID `11889`, status Ativo).

Diante desse cenário, o **IrrigaTech** entrega uma plataforma integrada que transforma o manejo da irrigação em um processo automatizado, auditável e orientado por dados em tempo real. O sistema coleta variáveis de solo e clima, filtra leituras inconsistentes, aciona ou suspende automaticamente a irrigação de acordo com parâmetros agronômicos por setor, oferece controle remoto e protocolo *fail-safe* via aplicativo multiplataforma (**Flutter**) e gera relatórios financeiros de Retorno sobre Investimento (**ROI em R$**) e conformidade ambiental exportáveis em **PDF, XLSX e CSV**.

### 1.1 Objetivos deste Documento

Formalizar de maneira técnica, completa e rastreável todos os requisitos funcionais (`RF01` a `RF24`), requisitos não funcionais (`RNF01` a `RNF17`), regras de negócio (`RN001` a `RN013`), arquitetura de banco de dados (15 tabelas PostgreSQL), diagramas UML/DER atualizados e evidências de testes (78 verificações automatizadas) da versão final do MVP **IrrigaTech**.

* **Público-Alvo:** Produtores e gestores de propriedades agrícolas, equipe técnica e operacional de campo, gestores corporativos do agronegócio, órgãos de certificação ambiental e instituições financeiras de crédito rural sustentável.

### 1.2 Escopo do Produto

#### 1.2.1 Nome do Produto e de seus Componentes Principais
* **Nome do Produto:** IrrigaTech
* **Módulo de Sensoriamento e Telemetria IoT (ESP32 / Scripts Python):** Responsável pela captação e transmissão contínua em tempo real de umidade do solo, temperatura ambiente, umidade relativa do ar, precipitação, consumo de água (`m³/h`) e energia elétrica (`kWh`).
* **Módulo Back-End de Automação e Acionamento (Node.js / Express):** API REST com 28 endpoints que valida a faixa física dos dados, processa regras agronômicas individuais por setor, aciona/desliga válvulas automaticamente, suspende a irrigação sob precipitação suficiente (`>= 10 mm`), gerencia múltiplos agendamentos e executa Parada de Emergência com snapshot e restauração de estado.
* **Camada de Persistência Relacional de Dupla Resiliência (PostgreSQL 14+ / In-Memory Fallback):** Base de dados estruturada em 15 tabelas relacionais com 8 migrations automáticas (`001` a `008`) e chaveamento transparente para memória em caso de falha de conexão (*Zero Downtime*).
* **Aplicativo Multiplataforma de Controle Remoto (Flutter Web / Android / Desktop):** Interface responsiva organizada em 5 módulos (*Dashboard*, *Controle*, *Monitoramento*, *Relatórios* e *Perfil*) com gerenciamento de estado reativo via `Provider`.
* **Módulo de Inteligência Financeira (ROI) e Exportação ESG:** Calcula a economia mensal de água, energia e retorno financeiro em Reais (`R$`) aplicando tarifas agrícolas (`R$ 3,85/m³` e `R$ 0,78/kWh`) e exporta relatórios em **PDF vetorial**, **XLSX (Excel)** e **CSV**.

#### 1.2.2 Descrição Técnica da Solução Implementada
O **IrrigaTech** funciona como um centro de comando hídrico e energético:
1. **Dashboard com Snapshot Horário (1 em 1 hora):** Consolida a média das leituras da última 1 hora na tabela `dashboard_hourly_snapshots`, mantendo os indicadores estáticos por 59 minutos para leitura executiva estável, e exibe alertas críticos exclusivamente quando algum setor ultrapassa os limites de água (`>= 80 m³/h`), energia (`>= 100 kWh`) ou temperatura (`>= 35°C`).
2. **Controle Agronômico por Setor e Fail-Safe:** Permite cadastrar, editar e excluir setores agrícolas, configurar umidade ideal, gatilho mínimo e teto de corte por setor, gerenciar múltiplos agendamentos (`irrigation_schedules`) e acionar a **Parada de Emergência**, que salva o snapshot dos setores ativos e os restaura fielmente ao reativar o sistema.
3. **Monitoramento em Janelas de 1h e 10min:** Agrega umidade do solo e consumo de energia em janelas de **1 hora**, e temperatura e precipitação em janelas de **10 minutos** (`sector_monitoring_snapshots`), além de disponibilizar o gráfico horário em colunas, o histórico completo do dia e o status dos dispositivos IoT (`iot_devices`).
4. **Controle de Acesso Baseado em Papéis (RBAC):** Separa os usuários no banco de dados entre `ADMIN` Master único (`victor@gmail.com`) — único autorizado a cadastrar novos operadores na aba Perfil — e `Operador` de campo.

#### 1.2.3 Missão do Produto
Promover uma plataforma nacional, acessível e inteligente de monitoramento e automação da irrigação agrícola, garantindo a otimização do uso de água e energia elétrica, o aumento da produtividade das lavouras e a conformidade ambiental das propriedades rurais.

#### 1.2.4 Tabela de Viabilidade Econômica

| Item | Descrição | Valor Estimado |
| :--- | :--- | :--- |
| **Kit de Sensores IoT** | Sensores capacitivos de umidade do solo, temperatura/umidade do ar (DHT22), vazão e pluviometria | R$ 8.500,00 |
| **Microcontroladores e Conectividade** | Módulos ESP32/Arduino, válvulas solenoides 24V, antenas e conectividade Wi-Fi/LoRa | R$ 6.000,00 |
| **Desenvolvimento do Aplicativo Multiplataforma** | Interface Flutter (Mobile/Web/Desktop) de controle remoto, gráficos e UX | R$ 20.000,00 |
| **Desenvolvimento Back-End, Banco de Dados e Automação** | API REST Node.js, 15 tabelas PostgreSQL, regras de acionamento e exportador PDF/XLSX/CSV | R$ 26.000,00 |
| **Infraestrutura Cloud** | Hospedagem em nuvem, banco de dados PostgreSQL gerenciado e processamento em tempo real | R$ 280,00 / mês |
| **Segurança e Domínio** | Certificado SSL/TLS e registro de domínio oficial | R$ 350,00 / ano |
| **Suporte e Manutenção** | Atualizações contínuas de software, evolução e suporte técnico | R$ 1.400,00 / mês |
| **Instalação e Calibração em Campo** | Visita técnica para instalação dos sensores e calibração inicial por propriedade | R$ 1.200,00 / instalação |

* **Valor total estimado de desenvolvimento (hardware + software):** R$ 60.500,00
* **Custo recorrente mensal (infraestrutura, suporte e manutenção):** R$ 1.680,00
* **Custo de instalação por propriedade atendida:** R$ 1.200,00

---

## 2. Especificação Completa dos Requisitos

### 2.1 Requisitos Funcionais (RF01 a RF24)

Todos os **24 Requisitos Funcionais** foram integralmente implementados e validados no MVP:

| ID | Prioridade | Requisito Funcional | Especificação e Implementação no MVP Final | Status |
| :---: | :---: | :--- | :--- | :---: |
| **RF01** | Alta | **Monitorar Umidade do Solo** | Recebe, valida (`0% a 100%`) e armazena leituras de umidade do solo em `sensor_readings` e `sectors` via `POST /api/monitoring/readings`, calculando média horária em `sector_monitoring_snapshots`. | **Concluído** |
| **RF02** | Alta | **Monitorar Temperatura Ambiente** | Recebe, valida (`-20°C a 70°C`) e armazena leituras de temperatura ambiente em `sensor_readings`, consolidando média a cada 10 minutos. | **Concluído** |
| **RF03** | Alta | **Monitorar Umidade Relativa do Ar** | Recebe, valida (`0% a 100%`) e armazena o percentual de umidade relativa do ar na coluna `air_humidity` da tabela `sensor_readings`. | **Concluído** |
| **RF04** | Alta | **Monitorar Precipitação** | Registra o volume pluviométrico (`mm`) em `sensor_readings`, calcula média de 10 minutos e utiliza o dado no motor de decisão automática (`RN04`). | **Concluído** |
| **RF05** | Alta | **Processar Dados dos Sensores** | As funções `evaluateSectorAutomationDb` e `evaluateSectorThresholds` cruzam umidade, temperatura, chuva e consumo com os parâmetros do setor a cada leitura ingerida. | **Concluído** |
| **RF06** | Alta | **Acionar Irrigação Automaticamente** | Quando `moisture < ideal_moisture` (ou `<= min_moisture_trigger`) ou `temperature >= 32°C` (sem chuva impeditiva e com setor habilitado), altera `status = 'irrigating'`, define vazão e grava evento em `irrigation_events`. | **Concluído** |
| **RF07** | Alta | **Interromper Irrigação Automaticamente** | Quando `moisture >= max_moisture_cutoff` (e `>= ideal_moisture`) ou quando `precipitation >= 10.0 mm`, desliga a válvula (`status = 'idle'`, `flow_rate = 0`). | **Concluído** |
| **RF08** | Alta | **Permitir Controle Remoto** | Permite ligar/desligar setores individualmente (`POST /api/sectors/:id/toggle`), habilitar/desabilitar setores (`PUT /api/sectors/:id/enabled`), calibrar vazão (`PUT /api/sectors/:id/flow-rate`) e acionar Parada de Emergência (`POST /api/irrigation/emergency-stop`). | **Concluído** |
| **RF09** | Alta | **Exibir Dados em Tempo Real** | Exibe KPIs consolidados na `DashboardScreen` e leituras temporais, gráficos e médias de 1h/10min na `MonitoringScreen`. | **Concluído** |
| **RF10** | Alta | **Exibir Status da Irrigação** | Apresenta indicadores visuais claros do status global (`SISTEMA ATIVO` / `SUSPENSO`) e do estado de cada setor (`Irrigando`, `Ocioso`, `Erro / Vazamento`). | **Concluído** |
| **RF11** | Alta | **Registrar Histórico de Irrigação** | Registra na tabela `irrigation_events` cada acionamento com setor, `start_time`, `end_time`, `duration_minutes`, `water_volume_m3` e `triggered_by`. | **Concluído** |
| **RF12** | Alta | **Registrar Consumo de Água** | Armazena o consumo hídrico instantâneo (`water_consumption`), o balanço semanal por setor (`weekly_consumption`) e o histórico mensal consolidado (`monthly_consumption_history`). | **Concluído** |
| **RF13** | Alta | **Autenticar Usuários** | Valida credenciais via `POST /api/auth/login` com comparação criptográfica `bcrypt` e emissão de token `JWT` assinado. | **Concluído** |
| **RF14** | Média | **Gerenciar Dispositivos IoT** | Permite cadastrar, listar e excluir sensores, microcontroladores ESP32 e atuadores vinculados aos setores na tabela `iot_devices` (`GET/POST/DELETE /api/monitoring/devices`). | **Concluído** |
| **RF15** | Média | **Configurar Parâmetros de Irrigação** | Permite configurar `ideal_moisture`, `min_moisture_trigger` e `max_moisture_cutoff` por setor (`PUT /api/sectors/:id`), parâmetros globais (`PUT /api/irrigation/parameters`) e múltiplos agendamentos (`CRUD /api/irrigation/schedules`). | **Concluído** |
| **RF16** | Média | **Gerar Relatório de Consumo de Água** | Consolida consumo e economia hídrica mensal/semanal em `GET /api/reports/overview` e exporta `water_report` em XLSX/CSV. | **Concluído** |
| **RF17** | Média | **Gerar Relatório de Funcionamento** | Consolida o histórico de eventos e motivos de acionamento em `GET /api/reports/overview` (`activationEvents`) e exporta `events_report` em XLSX/CSV. | **Concluído** |
| **RF18** | Média | **Consultar Histórico dos Sensores** | Disponibiliza gráfico de colunas de 1 em 1 hora e modal com as leituras detalhadas das últimas 24h (`fullDayHistory` em `GET /api/monitoring/sector-summary/:sectorId`). | **Concluído** |
| **RF19** | Média | **Informar Falhas de Sensores** | Identifica dispositivos com `status = 'FAILURE'` ou sem comunicação há mais de 30 minutos em `GET /api/monitoring/devices` (`failedDevices`), além de alertas críticos na Dashboard. | **Concluído** |
| **RF20** | Média | **Permitir Diferentes Níveis de Acesso** | Aplica constraint no PostgreSQL separando `ADMIN` Master único (`victor@gmail.com`) e `Operador`, liberando o cadastro de novos operadores exclusivamente ao `ADMIN` na tela de Perfil. | **Concluído** |
| **RF21** | Baixa | **Registrar Produtividade** | Permite registrar dados de colheita (`sacas/ha`) por talhão, cultura e ano via `POST /api/reports/productivity` na tabela `productivity_metrics`. | **Concluído** |
| **RF22** | Baixa | **Gerar Relatório de Produtividade** | Relaciona e exibe a evolução de produtividade (`currentCycle` vs. `previousCycle`) em `GET /api/reports/overview` e no componente `ProductivityBarChart`. | **Concluído** |
| **RF23** | Média | **Exportar Relatórios** | Exporta o relatório gráfico de Economia Mensal em **PDF vetorial** (`GET /api/reports/export-pdf/monthly-savings`) e os relatórios analíticos em **XLSX (Excel)** e **CSV** (`GET /api/reports/export/:id?format=xlsx\|csv`). | **Concluído** |
| **RF24** | Baixa | **Disponibilizar Indicadores Ambientais** | Apresenta economia percentual e absoluta de água (`m³`), energia (`kWh`), ROI financeiro em `R$` e status de conformidade ambiental na `ReportsScreen`. | **Concluído** |

---

### 2.2 Requisitos Não Funcionais (RNF01 a RNF17)

1. **\[RNF01\] – Custo:** Solução projetada com microcontroladores ESP32, sensores nacionais e arquitetura cloud open-source, resultando em custo inferior às soluções importadas equivalentes.
2. **\[RNF02\] – Disponibilidade para Instalação:** Componentes de hardware e software amplamente disponíveis no mercado nacional, com setup automatizado via Docker Compose e `npm run migrate`.
3. **\[RNF03\] – Desempenho:** Processamento de leituras de sensores e execução das regras de decisão automática em tempo médio `< 5 ms`.
4. **\[RNF04\] – Confiabilidade:** Validação estrita na ingestão (`POST /api/monitoring/readings`) que rejeita com `400 Bad Request` valores fora da faixa física possível (`umidade < 0% ou > 100%`, `temperatura < -20°C ou > 70°C`, `precipitação < 0`), impedindo acionamentos indevidos.
5. **\[RNF05\] – Segurança:** Senhas armazenadas com hash `bcrypt`, autenticação `JWT`, remoção de auto-cadastro público e controle de acesso por perfil (`ADMIN` e `Operador`).
6. **\[RNF06\] – Integridade dos Dados:** Gravação transacional no PostgreSQL com chaves estrangeiras, constraints de validação e preservação integral dos payloads emitidos.
7. **\[RNF07\] – Operação Segura (Fail-Safe):** Bloqueio automático de setores em estado `error` (vazamento) e protocolo de **Parada de Emergência** que fecha imediatamente todas as válvulas e preserva o snapshot para retomada segura.
8. **\[RNF08\] – Usabilidade:** Interface limpa e direta em Flutter, permitindo verificar umidade e acionar/interromper irrigação em até 2 toques.
9. **\[RNF09\] – Responsividade:** Layout adaptativo compatível com smartphones Android, navegadores Web (Chrome) e Desktop sem quebras ou *RenderFlex overflow*.
10. **\[RNF10\] – Escalabilidade:** Cadastro dinâmico de novos setores, dispositivos IoT, agendamentos e operadores diretamente pelo banco de dados sem necessidade de alteração de código.
11. **\[RNF11\] – Manutenibilidade:** Código-fonte modularizado em camadas independentes (`controllers`, `routes`, `migrations`, `screens`, `services`, `models`, `widgets`) e amplamente documentado.
12. **\[RNF12\] – Interoperabilidade:** Comunicação padronizada via JSON/REST entre scripts Python/ESP32, backend Node.js e frontend Flutter.
13. **\[RNF13\] – Persistência:** Armazenamento durável em 15 tabelas PostgreSQL com histórico de leituras, eventos e consumo mensal.
14. **\[RNF14\] – Rastreabilidade:** Auditoria completa em `irrigation_events` registrando data/hora exata, vazão, setor e origem/responsável de cada acionamento.
15. **\[RNF15\] – Alcance de Comunicação:** Arquitetura compatível com nós Wi-Fi e gateways LoRa para cobertura de longas distâncias rurais.
16. **\[RNF16\] – Portabilidade:** Camada de ingestão desacoplada do fabricante do sensor ou microcontrolador por meio de contrato JSON padronizado.
17. **\[RNF17\] – Conformidade Ambiental:** Relatórios estruturados de economia hídrica (`m³`), energética (`kWh`) e financeira (`R$`) exportáveis em PDF, XLSX e CSV para auditorias ambientais e crédito rural.

---

### 2.3 Regras de Negócio (RN001 a RN013)

* **RN001 – Irrigação baseada na umidade do solo:** A irrigação automática é iniciada quando a umidade do solo cai abaixo da `ideal_moisture` (ou `<= min_moisture_trigger`) configurada para o setor.
* **RN002 – Interrupção por umidade adequada:** Quando a umidade do solo atinge o teto adequado (`>= max_moisture_cutoff` e `>= ideal_moisture`), o sistema interrompe a irrigação automática.
* **RN003 – Consideração das condições climáticas:** O motor de decisão analisa temperatura ambiente (`>= 32°C`), umidade do ar e precipitação antes de decidir pelo acionamento.
* **RN004 – Precipitação deve influenciar a irrigação:** Quando há precipitação suficiente (`precipitation >= 10.0 mm`), o acionamento automático é impedido ou suspenso imediatamente.
* **RN005 – Dados inválidos não devem provocar acionamento:** Leituras fora da faixa física possível são rejeitadas com erro `400` antes de qualquer processamento de automação.
* **RN006 – Controle somente por usuário autorizado:** Apenas usuários autenticados acessam o sistema, e somente o perfil `ADMIN` pode cadastrar novos operadores.
* **RN007 – Acionamentos devem ser registrados:** Todo acionamento gera registro na tabela `irrigation_events` com timestamp, setor, vazão e origem.
* **RN008 – Identificar origem do acionamento:** O campo `triggered_by` distingue claramente acionamentos automáticos, manuais e por agendamento.
* **RN009 – Parâmetros podem variar por área:** Cada setor agrícola na tabela `sectors` possui seus próprios parâmetros independentes (`ideal_moisture`, `min_moisture_trigger`, `max_moisture_cutoff`, `crop`).
* **RN010 – Relatórios devem possuir período definido:** Os relatórios consolidam janelas de 1 hora, 10 minutos, 24 horas, comparativo semanal e série histórica mensal (`month_key`).
* **RN011 – Usuário deve acessar apenas recursos autorizados:** Funcionalidades administrativas de gestão de contas na aba Perfil são restritas exclusivamente ao usuário `ADMIN` (`victor@gmail.com`).
* **RN012 – Indicadores ambientais dependem de dados históricos:** Os indicadores de economia e ROI são calculados a partir dos registros reais da tabela `monthly_consumption_history`; quando a telemetria é limpa (`DELETE /api/monitoring/clear`), o sistema sinaliza `hasData: false` até nova coleta.
* **RN013 – Informações para certificação não representam certificação automática:** Os relatórios PDF/XLSX/CSV exportados servem como documentação técnica comprobatória de apoio para auditorias ambientais e solicitações de crédito rural sustentável.

---

## 3. Cronograma do Projeto (Sprints 1, 2 e 3 Concluídas)

* **SPRINT 1 — Descoberta, Requisitos e Projeto da Solução (03/08/2026 a 14/09/2026) — \[CONCLUÍDA\]**
  * Diagnóstico da demanda SAGA (`AGRO TECH GOIÁS`), ERS v1.0, fluxos de RFs, cenários de RNFs, diagramas UML iniciais e protótipo de alta fidelidade.
* **SPRINT 2 — Implementação do Fluxo Principal (21/09/2026 a 26/10/2026) — \[CONCLUÍDA\]**
  * API REST Node.js, banco PostgreSQL inicial com migrations, aplicativo Flutter integrado ponta a ponta, protocolo de Parada de Emergência e suíte inicial de testes.
* **SPRINT 3 — Refinamento, Automação Avançada, BI e Entrega Final (09/11/2026 a 30/11/2026) — \[CONCLUÍDA\]**
  * Snapshots horários de 1h, alertas condicionais, scripts Python de telemetria, janelas de 1h/10min, automação por setor, múltiplos agendamentos, cálculo de ROI mensal em R$, exportação PDF/XLSX/CSV, controle RBAC `ADMIN`/`Operador`, gerenciamento IoT, 78 testes automatizados aprovados e documentação final completa.

---

## 4. Diagramas UML e DER Atualizados e Coerentes com a Solução Implementada

### 4.1 Diagrama de Casos de Uso Atualizado (Sprint 3)

```mermaid
flowchart LR
    subgraph Atores["Atores do Sistema"]
        IOT["Dispositivo IoT / Script Python\n(ESP32 / Sensores)"]
        OP["Operador / Produtor Rural"]
        ADM["Administrador Master\n(victor@gmail.com)"]
    end

    subgraph IrrigaTech["Sistema IrrigaTech (MVP v3.0)"]
        UC01(["UC01: Autenticar no Sistema (Login JWT)"])
        UC02(["UC02: Gerenciar e Cadastrar Operadores (RBAC)"])
        UC03(["UC03: Enviar Telemetria (Solo, Clima, Água, Energia)"])
        UC04(["UC04: Validar Faixa Física (RNF04) e Avaliar Automação"])
        UC05(["UC05: Acionar / Suspender Irrigação Automaticamente (RN01/RN04)"])
        UC06(["UC06: Visualizar Dashboard (Snapshot 1h e Alertas Condicionais)"])
        UC07(["UC07: Controlar Setores, Umidade Ideal e Vazão"])
        UC08(["UC08: Executar Parada de Emergência e Reativar com Snapshot"])
        UC09(["UC09: Gerenciar Múltiplos Agendamentos de Irrigação"])
        UC10(["UC10: Monitorar Médias (1h / 10min) e Histórico Diário"])
        UC11(["UC11: Gerenciar Dispositivos IoT e Falhas (RF14 / RF19)"])
        UC12(["UC12: Consultar Relatórios de ROI (R$), Eventos e Produtividade"])
        UC13(["UC13: Exportar Relatórios em PDF, XLSX e CSV"])
    end

    ADM -->|herda permissões| OP
    ADM --> UC02
    OP --> UC01
    OP --> UC06
    OP --> UC07
    OP --> UC08
    OP --> UC09
    OP --> UC10
    OP --> UC11
    OP --> UC12
    OP --> UC13
    IOT --> UC03
    UC03 -->|include| UC04
    UC04 -->|extend| UC05
```

---

### 4.2 Diagrama de Classes Atualizado (Coerente com Backend Node.js e Frontend Flutter)

```mermaid
classDiagram
    class User {
        +int id
        +String name
        +String email
        +String passwordHash
        +String role "ADMIN | Operador"
        +login(email, password) TokenJWT
        +registerOperator(name, email, password) User
    }

    class Sector {
        +String id
        +String name
        +String region
        +String crop
        +String status "irrigating | idle | error"
        +bool isEnabled
        +double idealMoisture
        +double minMoistureTrigger
        +double maxMoistureCutoff
        +double flowRate
        +double energyConsumption
        +double moisture
        +double temperature
        +String alertMessage
        +String activationReason
        +toggleIrrigation() Sector
        +updateParameters() Sector
        +evaluateAutomation(precipitation) Sector
    }

    class IotDevice {
        +String id
        +String name
        +String deviceType
        +String model
        +String sectorId
        +String status "ONLINE | OFFLINE | FAILURE"
        +DateTime lastCommunication
        +checkCommunicationFailure() bool
    }

    class SensorReading {
        +int id
        +String sectorId
        +double moisture
        +double temperature
        +double airHumidity
        +double precipitation
        +double waterConsumption
        +double energyConsumption
        +double efficiency
        +DateTime recordedAt
        +validatePhysicalBounds() bool
    }

    class IrrigationSchedule {
        +String id
        +String scheduledTime
        +List~String~ sectorIds
        +String sectorsLabel
        +bool isActive
        +toggleSchedule() IrrigationSchedule
    }

    class Alert {
        +String id
        +String sectorId
        +String title
        +String description
        +String severity "critical | warning | info"
        +String metricType
        +bool isResolved
        +evaluateThresholds(sector) Alert
        +resolve() void
    }

    class MonthlyConsumptionReport {
        +String monthKey
        +String monthLabel
        +double waterConsumedM3
        +double energyConsumedKwh
        +double waterTariffBrl
        +double energyTariffBrl
        +calculateMonthlyRoi() Map
        +exportPdf() Buffer
        +exportXlsx() String
        +exportCsv() String
    }

    class ProductivityMetric {
        +int id
        +String plotLabel
        +double currentCycleYield
        +double previousCycleYield
        +String crop
        +int year
    }

    User "1" --> "0..*" Sector : "monitora e controla"
    Sector "1" --> "0..*" IotDevice : "possui instalados"
    Sector "1" --> "0..*" SensorReading : "recebe telemetria"
    Sector "1" --> "0..*" Alert : "dispara por limiar"
    Sector "1..*" <-- "0..*" IrrigationSchedule : "agendado por"
    Sector "1" --> "0..*" ProductivityMetric : "avalia colheita"
    SensorReading "0..*" --> "1" MonthlyConsumptionReport : "consolida economia e ROI"
```

---

### 4.3 Diagramas de Sequência Atualizados (Coerentes com a Implementação)

#### 4.3.1 Diagrama de Sequência — Ingestão de Telemetria IoT, Validação Física (RNF04) e Acionamento/Suspensão Automática (RF05, RF06, RF07, RN04)
```mermaid
sequenceDiagram
    actor IoT as Sensor ESP32 / Script Python
    participant API as monitoringController.js
    participant SecCtrl as sectorController.js
    participant AlertCtrl as alertController.js
    participant DB as PostgreSQL (15 Tabelas)

    IoT->>API: POST /api/monitoring/readings {sectorId, moisture, temp, airHumidity, precipitation, water, energy}
    API->>API: Validar faixa física (0<=moisture<=100, -20<=temp<=70, precip>=0) [RNF04/RN05]
    alt Leitura Inválida / Fora da Faixa
        API-->>IoT: 400 Bad Request ("Leitura inconsistente rejeitada")
    else Leitura Válida
        API->>DB: INSERT INTO sensor_readings (...)
        API->>DB: UPDATE sectors SET moisture, temperature, flow_rate, energy_consumption
        API->>SecCtrl: evaluateSectorAutomationDb(sector, precipitation)
        alt Precipitação >= 10.0 mm (RN04)
            SecCtrl->>DB: UPDATE sectors SET status='idle', flow_rate=0, activation_reason='Suspenso por chuva'
        else Umidade < Umidade Ideal e Setor Ativo (RN01)
            SecCtrl->>DB: UPDATE sectors SET status='irrigating', flow_rate=45.0
            SecCtrl->>DB: INSERT INTO irrigation_events (sector_id, start_time, triggered_by)
        else Umidade >= Max Cutoff (RN02)
            SecCtrl->>DB: UPDATE sectors SET status='idle', flow_rate=0
        end
        API->>AlertCtrl: evaluateSectorThresholds(sector)
        alt Água >= 80 ou Energia >= 100 ou Temp >= 35
            AlertCtrl->>DB: UPSERT INTO alerts (is_resolved = FALSE)
        else Valores Normais
            AlertCtrl->>DB: UPDATE alerts SET is_resolved = TRUE
        end
        API-->>IoT: 201 Created {reading, triggeredAlert}
    end
```

#### 4.3.2 Diagrama de Sequência — Autenticação JWT e Cadastro de Operadores pelo ADMIN (RF13, RF20, RNF05)
```mermaid
sequenceDiagram
    actor User as Usuário (ADMIN / Operador)
    participant App as Flutter (LoginScreen / ProfileScreen)
    participant Auth as authController.js
    participant DB as PostgreSQL (users)

    User->>App: Informa email e senha e clica em "Entrar"
    App->>Auth: POST /api/auth/login {email, password}
    Auth->>DB: SELECT * FROM users WHERE LOWER(email) = LOWER($1)
    Auth->>Auth: bcrypt.compare(password, user.password_hash)
    alt Credenciais Inválidas
        Auth-->>App: 401 Unauthorized {"error": "E-mail ou senha incorretos."}
    else Credenciais Válidas
        Auth->>Auth: resolveRoleByEmail() -> 'ADMIN' (victor@gmail.com) ou 'Operador'
        Auth->>Auth: jwt.sign({sub, email, role})
        Auth-->>App: 200 OK {token, user}
        App->>App: Redireciona para MainNavigationScreen
    end

    opt Usuário logado é ADMIN (victor@gmail.com) na aba Perfil
        User->>App: Preenche Novo Operador (nome, email, senha)
        App->>Auth: POST /api/auth/register {name, email, password}
        Auth->>Auth: bcrypt.hash(password, 10)
        Auth->>DB: INSERT INTO users (name, email, password_hash, role='Operador')
        Auth-->>App: 201 Created {user}
    end
```

#### 4.3.3 Diagrama de Sequência — Exportação de Relatórios em PDF Vetorial, XLSX e CSV (RF16, RF17, RF23, RF24)
```mermaid
sequenceDiagram
    actor Produtor as Produtor / Gestor
    participant UI as Flutter (ReportsScreen)
    participant RepCtrl as reportController.js
    participant DB as PostgreSQL

    Produtor->>UI: Acessa aba Relatórios
    UI->>RepCtrl: GET /api/reports/overview
    RepCtrl->>DB: SELECT * FROM monthly_consumption_history ORDER BY month_key ASC
    RepCtrl->>DB: SELECT * FROM irrigation_events & productivity_metrics
    RepCtrl->>RepCtrl: calculateMonthlyMetrics() (Água R$ 3,85/m³, Energia R$ 0,78/kWh -> ROI R$)
    RepCtrl-->>UI: 200 OK {summary, monthlySavingsChart, activationEvents, productivity}

    alt Download Gráfico de Economia em PDF
        Produtor->>UI: Clica em "Baixar Gráfico em PDF"
        UI->>RepCtrl: GET /api/reports/export-pdf/monthly-savings
        RepCtrl->>RepCtrl: generateMonthlySavingsPdfBuffer() (%PDF-1.4 vetorial)
        RepCtrl-->>UI: 200 OK (application/pdf)
    else Download Planilha XLSX ou CSV
        Produtor->>UI: Seleciona formato XLSX ou CSV em um relatório
        UI->>RepCtrl: GET /api/reports/export/:id?format=xlsx|csv
        RepCtrl->>DB: Consulta registros reais (sensor_readings / irrigation_events / monthly_consumption_history)
        RepCtrl-->>UI: 200 OK (Arquivo .xlsx ou .csv)
    end
```

---

### 4.4 Diagrama de Entidade-Relacionamento (DER Final — 15 Tabelas PostgreSQL)

O banco de dados final implementado em `backend/database/schema.sql` contempla as **15 tabelas** abaixo:

1. `users` (`id` PK, `name`, `email` UK, `password_hash`, `role` CHECK `ADMIN`/`Operador`, `created_at`)
2. `automation_settings` (`id` PK, `is_system_active`, `operation_mode`, `min_moisture_trigger`, `max_moisture_cutoff`, `next_irrigation_time`, `next_irrigation_sectors`, `daily_progress_pct`, `updated_at`)
3. `sectors` (`id` PK, `name`, `region`, `crop`, `status`, `is_enabled`, `ideal_moisture`, `min_moisture_trigger`, `max_moisture_cutoff`, `flow_rate`, `energy_consumption`, `moisture`, `temperature`, `water_alert_threshold`, `energy_alert_threshold`, `temperature_alert_threshold`, `alert_message`, `last_activated_at`, `activation_reason`, `created_at`, `updated_at`)
4. `iot_devices` (`id` PK, `name`, `device_type`, `model`, `sector_id` FK -> `sectors.id`, `status`, `last_communication`, `created_at`)
5. `sensor_readings` (`id` PK, `sector_id` FK -> `sectors.id`, `moisture`, `temperature`, `air_humidity`, `precipitation`, `water_consumption`, `energy_consumption`, `efficiency`, `recorded_at`)
6. `alerts` (`id` PK, `sector_id` FK -> `sectors.id`, `title`, `description`, `severity`, `metric_type`, `water_value`, `energy_value`, `temperature_value`, `is_resolved`, `created_at`)
7. `dashboard_hourly_snapshots` (`id` PK, `avg_water_consumption`, `avg_energy_consumption`, `avg_temperature`, `avg_moisture`, `avg_efficiency`, `water_trend`, `energy_trend`, `efficiency_trend`, `samples_count`, `window_start`, `window_end`, `calculated_at`, `next_update_at`)
8. `sector_monitoring_snapshots` (`sector_id` PK/FK -> `sectors.id`, `avg_moisture_1h`, `avg_energy_1h`, `hourly_samples_count`, `hourly_calculated_at`, `hourly_next_update_at`, `avg_temperature_10m`, `avg_precipitation_10m`, `ten_min_samples_count`, `ten_min_calculated_at`, `ten_min_next_update_at`)
9. `irrigation_schedules` (`id` PK, `scheduled_time`, `sector_ids`, `sectors_label`, `is_active`, `created_at`, `updated_at`)
10. `monthly_consumption_history` (`id` PK, `month_key` UK, `month_label`, `water_consumed_m3`, `energy_consumed_kwh`, `water_tariff_brl`, `energy_tariff_brl`, `updated_at`)
11. `irrigation_events` (`id` PK, `sector_id` FK -> `sectors.id`, `start_time`, `end_time`, `duration_minutes`, `water_volume_m3`, `triggered_by`)
12. `productivity_metrics` (`id` PK, `plot_label`, `current_cycle_yield`, `previous_cycle_yield`, `crop`, `year`)
13. `weekly_consumption` (`id` PK, `sector_name`, `previous_week_m3`, `current_week_m3`, `variation_pct`, `is_decrease`)
14. `system_metadata` (`id` PK, `summary_description`, `expected_benefits`, `detailed_description`, `status_card_description`, `updated_at`)
15. `system_features` (`id` PK, `module`, `title`, `description`, `is_active`, `updated_at`)

---
*IrrigaTech — Especificação de Requisitos de Software (ERS Versão 3.0 Final — Sprint 3).*
