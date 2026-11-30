# IrrigaTech — Relatório Oficial de Testes, Evidências e Matriz de Rastreabilidade Final (Sprint 3)

Este documento consolida as evidências reais de execução dos **78 testes automatizados** (backend Node.js/Express + PostgreSQL e frontend Flutter) e o relatório completo de verificação exigido na **Rubrica de Avaliação da Sprint 3**:
1. **Sumário Geral das Suítes Automatizadas (78 Testes — 100% de Sucesso)**;
2. **Evidências da Bateria de Testes do Backend (Node.js / Express + PostgreSQL — 49 Testes em 9 Suítes)**;
3. **Evidências da Bateria de Testes do Frontend (Flutter — 29 Testes)**;
4. **Testes de Validação: Dados Válidos, Inválidos e Limites (*Boundary Value Analysis*)**;
5. **Testes de Usabilidade, Acessibilidade e Responsividade**;
6. **Verificação dos Requisitos Não Funcionais (`RNF01` a `RNF17`)**;
7. **Matriz de Rastreabilidade Final: Problema Industrial × Requisito × Implementação × Teste**.

---

## 1. Sumário Geral dos Testes

| Categoria | Suíte / Arquivo | Quantidade | Aprovados | Falhas | Status |
| :--- | :--- | :---: | :---: | :---: | :---: |
| **Backend API REST + PostgreSQL + IoT** | `backend/test/api.test.js` | 49 | 49 | 0 | **[Aprovado]** |
| **Frontend - Validações e Modelos** | `test/unit_models_test.dart` | 6 | 6 | 0 | **[Aprovado]** |
| **Frontend - Serviços e Automação** | `test/unit_services_test.dart` | 19 | 19 | 0 | **[Aprovado]** |
| **Frontend - Telas e Autenticação RBAC** | `test/widget_auth_test.dart` | 2 | 2 | 0 | **[Aprovado]** |
| **Frontend - Navegação e Responsividade** | `test/widget_test.dart` | 2 | 2 | 0 | **[Aprovado]** |
| **TOTAL CONSOLIDADO (SPRINT 3)** | **Todas as suítes** | **78** | **78** | **0** | **100% SUCESSO** |

---

## 2. Evidências da Bateria de Testes do Backend (Node.js / Express + PostgreSQL)

Capturas reais da execução dos **49 testes de integração** via terminal conectado ao PostgreSQL executando o comando:
```bash
npm test
```

### Evidência 1: Inicialização, Conexão PostgreSQL, Health Check, Autenticação RBAC e Dashboard
*(Suítes 1, 2 e 3: Health Check, Validações de Cadastro/Login, Separação `ADMIN` vs `Operador`, KPIs Horários da Dashboard e Disparo/Normalização de Alertas Críticos)*

![Evidência dos Testes Backend - Parte 1](docs/evidencias/evidencia_testes_backend_1.jpg)

### Evidência 2: Gestão de Setores Agrícolas, Automação, Parada de Emergência e Snapshot
*(Suítes 4 e 5: Listagem e Chaveamento de Válvulas, Bloqueio de Setor em Falha, Calibração de Vazão, Cadastro/Edição/Exclusão de Setor, Parada Total de Emergência com Snapshot e Restauração Fiel)*

![Evidência dos Testes Backend - Parte 2](docs/evidencias/evidencia_testes_backend_2.jpg)

### Evidência 3: Múltiplos Agendamentos, Telemetria IoT, Filtro Físico (RNF04), Chuva (RN04) e Dispositivos IoT (RF14/RF19)
*(Suítes 5 e 6: CRUD de Agendamentos, Histórico 24h, Médias de 1h e 10min, Limpeza/Seed pelo Script Python, Rejeição de Leituras Inválidas com `400 Bad Request`, Suspensão por Chuva e Gestão de Sensores IoT)*

![Evidência dos Testes Backend - Parte 3](docs/evidencias/evidencia_testes_backend_3.jpg)

### Evidência 4: Relatórios de ROI, Exportação PDF/XLSX/CSV, Produtividade, Erros 404, Alertas e Resultado Final
*(Suítes 7, 8 e 9: Resumo Mensal do Banco, Download de PDF Vetorial, CSV e XLSX, Registro de Produtividade por Talhão, Rotas 404, CRUD de Alertas no PostgreSQL e Sumário Final: `tests 49 | suites 9 | pass 49 | fail 0`)*

![Evidência dos Testes Backend - Parte 4](docs/evidencias/evidencia_testes_backend_4.jpg)

---

## 3. Evidências da Bateria de Testes do Frontend (Flutter)

Captura real da execução dos **29 testes automatizados** (unitários, regras de negócio, modelos e widgets responsivos) via terminal executando o comando:
```bash
flutter test
```

### Evidência 5: Execução das 29 Verificações do Flutter (Modelos, Validações, Serviços, Telas e Navegação)
*(Resultado final no terminal: `00:38 +29: All tests passed!`)*

![Evidência dos Testes Frontend - Flutter](docs/evidencias/evidencia_testes_frontend.png)

---

## 4. Testes de Validação: Dados Válidos, Inválidos e Limites (Boundary Values)

Abaixo estão os casos de teste de validação de entradas, limites físicos e tratamento padronizado de exceções executados automaticamente pela suíte:

| Caso de Validação | Entrada de Teste (Válida / Inválida / Limite) | Resultado Esperado | Retorno Obtido | Status |
| :--- | :--- | :--- | :--- | :---: |
| **V-01: Umidade do Solo dentro do limite físico** | `moisture: 47.5` (Faixa válida: `0.0 a 100.0%`) | Aceitar leitura e persistir em `sensor_readings` | `201 Created` | **[Aprovado]** |
| **V-02: Umidade do Solo acima do limite máximo** | `moisture: 145.0` (Inválido: `> 100.0%`) | Rejeitar payload sem acionar irrigação (`RNF04`/`RN05`) | `400 Bad Request` (`Leitura inconsistente rejeitada`) | **[Aprovado]** |
| **V-03: Temperatura Ambiente acima do limite físico** | `temperature: 95.0` (Inválido: fora de `-20°C a 70°C`) | Rejeitar payload com mensagem padronizada | `400 Bad Request` (`Leitura inconsistente rejeitada`) | **[Aprovado]** |
| **V-04: Precipitação negativa (abaixo do limite zero)** | `precipitation: -5.0` (Inválido: `< 0.0 mm`) | Rejeitar payload com erro de validação | `400 Bad Request` (`Leitura inconsistente rejeitada`) | **[Aprovado]** |
| **V-05: Limite de Chuva para Suspensão Automática (`RN04`)** | `precipitation: 18.5` (Limite: `>= 10.0 mm` com umidade baixa `32%`) | Suspender automaticamente a irrigação ativa do setor | `201 Created` (`sector.status = 'idle'`) | **[Aprovado]** |
| **V-06: Limite de Umidade Ideal para Ativação (`RN01`)** | `moisture: 48.0%` e edição de `idealMoisture: 65.0%` (`48% < 65%`) | Acionar irrigação automaticamente e gravar evento | `200 OK` (`status = 'irrigating'`, `flowRate = 45.0`) | **[Aprovado]** |
| **V-07: Limite Crítico de Água, Energia e Temp. (Alerta)** | `water: 95.0` (`>=80`), `energy: 130.0` (`>=100`), `temp: 39.5` (`>=35`) | Disparar `alert_threshold_setor_a` na Dashboard | `201 Created` (`triggeredAlert != null`) | **[Aprovado]** |
| **V-08: Normalização de Limite Crítico** | `water: 45.0` (`<80`), `energy: 42.0` (`<100`), `temp: 28.0` (`<35`) | Resolver alerta automaticamente e limpar Dashboard | `200 OK` (`stillActive == undefined`) | **[Aprovado]** |
| **V-09: Bloqueio de Setor em Estado de Falha (`RNF07`)** | `POST /api/sectors/setor_c/toggle` (`setor_c` com `status = 'error'`) | Impedir abertura da válvula de setor com vazamento | `400 Bad Request` (`Setor em erro`) | **[Aprovado]** |
| **V-10: Cadastro de Usuário com Campos Vazios** | `name: ""`, `email: ""`, `password: ""` | Rejeitar cadastro com mensagem clara | `400 Bad Request` (`Preencha nome, e-mail e senha.`) | **[Aprovado]** |
| **V-11: Cadastro de Usuário com E-mail Malformado** | `email: "email-invalido"` (Validação Regex) | Rejeitar formato inválido no cliente e na API | `400 Bad Request` (`E-mail inválido.`) | **[Aprovado]** |
| **V-12: Cadastro de Usuário com Senha Abaixo do Limite** | `password: "123"` (Limite mínimo: `6 caracteres`) | Rejeitar senha curta no cliente e na API | `400 Bad Request` (`pelo menos 6 caracteres`) | **[Aprovado]** |
| **V-13: Cadastro com E-mail Duplicado** | E-mail já existente na tabela `users` | Bloquear duplicidade de conta | `409 Conflict` (`Este e-mail já está cadastrado.`) | **[Aprovado]** |
| **V-14: Login com Credenciais Inválidas** | Senha incorreta ou usuário inexistente | Negar acesso sem expor dados internos | `401 Unauthorized` (`E-mail ou senha incorretos.`) | **[Aprovado]** |
| **V-15: Modo de Operação Inválido** | `PUT /api/irrigation/mode` com `mode: "InvalidoModo"` | Permitir apenas `"Automático"` ou `"Manual"` | `400 Bad Request` | **[Aprovado]** |
| **V-16: Produtividade com Valor Negativo ou Sem Talhão** | `plotLabel: ""`, `currentCycleYield: -10` | Rejeitar produtividade `<= 0` ou sem identificação | `400 Bad Request` | **[Aprovado]** |

---

## 5. Testes de Usabilidade, Acessibilidade e Responsividade

| Aspecto Avaliado | Verificação Executada | Evidência no Código e nos Testes | Status |
| :--- | :--- | :--- | :---: |
| **Responsividade Multi-Resolução (`RNF09`)** | Renderização sem estouro horizontal/vertical (*RenderFlex overflow*) em viewports compactos (smartphones) e largos (Web Chrome / Desktop), utilizando `Expanded`, `Flexible`, `Wrap` e `SingleChildScrollView`. | `test/widget_auth_test.dart`, `test/widget_test.dart` e `irrigation_control_screen.dart` | **[Aprovado]** |
| **Prevenção de Erros Operacionais (`RNF08`)** | Modal de confirmação obrigatória antes de excluir qualquer setor (`Confirmar Exclusão de Setor`) ou encerrar sessão (`Sair da conta?`), evitando cliques acidentais em campo. | `_openDeleteSectorConfirmDialog` (`irrigation_control_screen.dart`) e `_confirmLogout` (`profile_screen.dart`) | **[Aprovado]** |
| **Feedback Visual Padronizado e Acessível** | Uso combinado de **cores semânticas + ícones + rótulos textuais** (ex.: Verde + ícone check + `"SISTEMA ATIVO"` vs. Vermelho + ícone pausa + `"SISTEMA SUSPENSO"`), garantindo leitura clara inclusive para usuários com daltonismo, além de `SnackBars` e `Tooltips` em todos os botões de ação. | `dashboard_screen.dart`, `monitoring_screen.dart`, `reports_screen.dart` | **[Aprovado]** |
| **Consistência de Navegação e Sincronização** | Barra de navegação inferior (`BottomNavBar`) com 5 abas consistentes, redirecionamento direto dos alertas (`"Verificar"` -> Monitoramento; `"Agendar no Controle"` -> Controle) e atualização automática a cada 5 segundos. | `lib/app.dart`, `lib/services/irrigation_service.dart` | **[Aprovado]** |

---

## 6. Verificação dos Cenários dos Requisitos Não Funcionais (RNF01 a RNF17)

| ID | Requisito Não Funcional | Cenário de Verificação e Evidência Obtida | Status |
| :---: | :--- | :--- | :---: |
| **RNF01** | **Custo** | Planilha de viabilidade (ERS Seção 1.2.4) comprova custo de hardware ESP32 + SaaS nacional inferior às soluções importadas. | **[Aprovado]** |
| **RNF02** | **Disponibilidade para Instalação** | Componentes comerciais nacionais e provisionamento automatizado via `docker compose up -d` e `npm run migrate`. | **[Aprovado]** |
| **RNF03** | **Desempenho** | Processamento de leitura IoT e acionamento automático de regra executados em `< 35 ms` com PostgreSQL ativo nos logs do `npm test`. | **[Aprovado]** |
| **RNF04** | **Confiabilidade** | Rejeição automática (`400 Bad Request`) de leituras fora da faixa física possível em `POST /api/monitoring/readings`. | **[Aprovado]** |
| **RNF05** | **Segurança** | Hash `bcrypt`, token `JWT`, bloqueio `401` e constraint no PostgreSQL garantindo único `ADMIN` (`victor@gmail.com`). | **[Aprovado]** |
| **RNF06** | **Integridade dos Dados** | Persistência transacional fiel ao payload emitido nas 15 tabelas do PostgreSQL. | **[Aprovado]** |
| **RNF07** | **Operação Segura (Fail-Safe)** | Parada de Emergência (`POST /api/irrigation/emergency-stop`) com corte imediato e bloqueio de setor em falha (`Setor C`). | **[Aprovado]** |
| **RNF08** | **Usabilidade** | Tarefas críticas (ver umidade, ligar/desligar setor, parar emergência, baixar PDF/XLSX) executadas em até 2 toques. | **[Aprovado]** |
| **RNF09** | **Responsividade** | Interface adaptativa testada em Web Chrome e Mobile sem *overflows* de layout. | **[Aprovado]** |
| **RNF10** | **Escalabilidade** | Inclusão dinâmica de novos setores, sensores IoT, agendamentos e operadores sem alteração de código. | **[Aprovado]** |
| **RNF11** | **Manutenibilidade** | Arquitetura modularizada (`controllers`, `routes`, `migrations`, `screens`, `services`, `models`, `widgets`). | **[Aprovado]** |
| **RNF12** | **Interoperabilidade** | Integração padronizada via JSON/REST entre scripts Python, API Node.js e aplicativo Flutter. | **[Aprovado]** |
| **RNF13** | **Persistência** | Histórico durável em 15 tabelas PostgreSQL com 8 migrations versionadas (`001` a `008`). | **[Aprovado]** |
| **RNF14** | **Rastreabilidade** | Log auditável em `irrigation_events` com timestamp exato, vazão, setor e origem/responsável. | **[Aprovado]** |
| **RNF15** | **Alcance de Comunicação** | Arquitetura compatível com nós ESP32 Wi-Fi/LoRa e monitoramento de `last_communication` em `iot_devices`. | **[Aprovado]** |
| **RNF16** | **Portabilidade** | Contrato REST JSON desacoplado do fabricante físico do microcontrolador ou sensor. | **[Aprovado]** |
| **RNF17** | **Conformidade Ambiental** | Relatórios de economia de água (`m³`), energia (`kWh`) e ROI (`R$`) exportáveis em PDF, XLSX e CSV. | **[Aprovado]** |

---

## 7. Matriz de Rastreabilidade Final: Problema × Requisito × Implementação × Teste

| Problema / Dor da Demanda SAGA (AGRO TECH GOIÁS) | Requisitos Associados (RF / RNF / RN) | Implementação no Código e Banco de Dados | Teste(s) Automatizado(s) de Verificação | Status |
| :--- | :--- | :--- | :--- | :---: |
| **P1. Falta de monitoramento das condições do solo e do clima em tempo real** | `RF01`, `RF02`, `RF03`, `RF04`, `RF09`, `RF18`, `RNF03`, `RNF12` | Tabelas `sensor_readings` e `sector_monitoring_snapshots` (médias 1h e 10min); `monitoringController.js`; `MonitoringScreen` e `populate_telemetry.py`. | `api.test.js` (Suíte 6: ingestão IoT, resumo 1h/10min, histórico 24h e umidade do ar `RF03`) | **[Aprovado]** |
| **P2. Desperdício de água por manejo manual empírico e irrigação durante chuva** | `RF05`, `RF06`, `RF07`, `RF15`, `RN01`, `RN02`, `RN03`, `RN04`, `RN09` | Automação por setor (`evaluateSectorAutomationDb` em `sectorController.js`): liga se `moisture < idealMoisture`, desliga no corte máximo ou suspende sob chuva `>= 10 mm` (`RN04`). | `api.test.js` (Suítes 4 e 6) e `unit_services_test.dart` (ativação automática por umidade ideal e suspensão por chuva) | **[Aprovado]** |
| **P3. Necessidade de deslocamento físico até o campo para ligar/desligar bombas e agendar ciclos** | `RF08`, `RF10`, `RF15`, `RNF08`, `RNF09` | Controle remoto por setor (`toggle`, `enabled`, `flow-rate`) e múltiplos agendamentos com relógio (`irrigation_schedules`, `IrrigationControlScreen`). | `api.test.js` (Suítes 4 e 5) e `unit_services_test.dart` (toggle, vazão e CRUD de múltiplos agendamentos) | **[Aprovado]** |
| **P4. Risco de danos à lavoura e desperdício severo por vazamentos, leituras corrompidas ou panes** | `RF14`, `RF19`, `RNF04`, `RNF07`, `RN05` | Filtro de faixa física `400 Bad Request` (`RNF04`); bloqueio de setor em erro (`Setor C`); Parada de Emergência com snapshot e restauração; alertas condicionais (`alerts`) e `iot_devices`. | `api.test.js` (Suítes 3, 4, 5 e 6) e `unit_services_test.dart` (bloqueio de setor em erro, snapshot de emergência e alertas condicionais) | **[Aprovado]** |
| **P5. Risco de acesso indevido aos controles de irrigação por pessoas não autorizadas** | `RF13`, `RF20`, `RNF05`, `RN06`, `RN11` | Autenticação `bcrypt` + `JWT` (`authController.js`); constraint PostgreSQL separando `ADMIN` único (`victor@gmail.com`) e `Operador`; gestão exclusiva na `ProfileScreen`. | `api.test.js` (Suíte 2: 9 testes de auth e separação `ADMIN`/`Operador`), `unit_models_test.dart` e `widget_auth_test.dart` | **[Aprovado]** |
| **P6. Dificuldade em mensurar economia de água, energia, ROI financeiro e produtividade para certificações ESG e Crédito Rural** | `RF11`, `RF12`, `RF16`, `RF17`, `RF21`, `RF22`, `RF23`, `RF24`, `RNF13`, `RNF14`, `RNF17`, `RN07`, `RN08`, `RN10`, `RN12`, `RN13` | Tabelas `monthly_consumption_history` (tarifas `R$ 3,85/m³` e `R$ 0,78/kWh`), `irrigation_events`, `weekly_consumption` e `productivity_metrics`; exportador nativo **PDF Vetorial**, **XLSX** e **CSV** (`reportController.js`, `ReportsScreen`). | `api.test.js` (Suíte 7: cálculo de ROI mensal, registro de produtividade e download de PDF, XLSX e CSV) | **[Aprovado]** |

---

## 8. Conclusão Técnica

Todas as **78 verificações automatizadas** (`49` testes de integração de API REST + PostgreSQL + IoT e `29` testes de modelos, regras de negócio e widgets no Flutter) foram concluídas com **100% de aprovação e 0 falhas**. A cobertura atesta a estabilidade do fluxo de controle de irrigação, automação por setor, tratamento de falhas e limites físicos, ciclo de vida dos alertas no PostgreSQL e integridade da comunicação entre frontend e backend.
