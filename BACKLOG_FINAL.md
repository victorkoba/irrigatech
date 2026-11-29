# IrrigaTech — Backlog Final do Produto (Concluídos, Retirados/Adaptados e Futuros)

Este documento apresenta o **Backlog Final do Produto IrrigaTech** ao término da **Sprint 3**, consolidando todos os itens implementados e validados ao longo das Sprints 1, 2 e 3, os itens que sofreram adaptação/retirada de escopo com suas justificativas técnicas e o roadmap de evoluções futuras pós-MVP.

---

## 1. Resumo Quantitativo do Backlog

| Categoria do Backlog | Quantidade de Itens | Percentual de Atendimento do MVP |
| :--- | :---: | :---: |
| **Requisitos Funcionais Concluídos (RF01 a RF24)** | 24 / 24 | **100%** |
| **Requisitos Não Funcionais Atendidos (RNF01 a RNF17)** | 17 / 17 | **100%** |
| **Regras de Negócio Implementadas (RN01 a RN13)** | 13 / 13 | **100%** |
| **Histórias Técnicas e Melhorias de Engenharia (Sprints 1–3)** | 12 / 12 | **100%** |
| **Itens Adaptados / Retirados do Escopo do MVP** | 4 | Documentados na Seção 3 |
| **Itens de Backlog Futuro (Evolução Pós-MVP)** | 8 | Documentados na Seção 4 |

---

## 2. Itens Concluídos (Sprints 1, 2 e 3)

### 2.1. Sprint 1 — Descoberta, Engenharia de Requisitos e Prototipação
| ID | Item do Backlog | Prioridade | Sprint | Status |
| :---: | :--- | :---: | :---: | :---: |
| **B-01** | Levantamento e validação da demanda ativa na plataforma SAGA SENAI (`AGRO TECH GOIÁS` — ID `11889`). | Alta | Sprint 1 | **Concluído** |
| **B-02** | Elaboração da Especificação de Requisitos de Software (ERS v1.0/v2.0) com 24 RFs, 17 RNFs e 13 RNs. | Alta | Sprint 1 | **Concluído** |
| **B-03** | Especificação textual detalhada de fluxos principais, subfluxos, alternativas e exceções dos RFs e cenários de verificação dos RNFs. | Alta | Sprint 1 | **Concluído** |
| **B-04** | Modelagem UML (Casos de Uso, Classes, 6 Diagramas de Sequência, 2 Diagramas de Atividade) e DER conceitual. | Alta | Sprint 1 | **Concluído** |
| **B-05** | Prototipação de alta fidelidade das interfaces principais (Dashboard, Monitoramento, Controle e Relatórios). | Alta | Sprint 1 | **Concluído** |

### 2.2. Sprint 2 — Implementação do Fluxo Principal, Banco de Dados e Testes Iniciais
| ID | Item do Backlog | Prioridade | Sprint | Status |
| :---: | :--- | :---: | :---: | :---: |
| **B-06** | Autenticação de usuários com hash `bcrypt`, emissão de token `JWT` e validação de formulários (`RF13`, `RNF05`). | Alta | Sprint 2 | **Concluído** |
| **B-07** | Arquitetura Back-End Node.js/Express com dupla resiliência (*PostgreSQL + Fallback In-Memory*) e sistema de Migrations (`001` e `002`). | Alta | Sprint 2 | **Concluído** |
| **B-08** | Controle remoto de setores agrícolas (`toggle`, calibração de vazão `flow-rate`, bloqueio de setor em falha `error`) (`RF08`, `RF10`, `RNF07`). | Alta | Sprint 2 | **Concluído** |
| **B-09** | Protocolo de Parada de Emergência (*Safety Stop*) com snapshot dos setores ativos e restauração fiel ao reativar o sistema (`RNF07`). | Alta | Sprint 2 | **Concluído** |
| **B-10** | Aplicativo Flutter integrado via `ApiService` e `Provider` com navegação completa em 5 abas e responsividade sem *overflow* (`RNF08`, `RNF09`). | Alta | Sprint 2 | **Concluído** |
| **B-11** | Criação da bateria inicial de 49 testes automatizados (`node:test` e `flutter test`) e documentação da API. | Alta | Sprint 2 | **Concluído** |

### 2.3. Sprint 3 — Refinamento Agronômico, Automação Avançada, BI Financeiro e Entrega Final
| ID | Item do Backlog | Prioridade | Sprint | Status |
| :---: | :--- | :---: | :---: | :---: |
| **B-12** | Organização da Dashboard com metadados do banco, snapshot horário de 1 em 1 hora (estático por 59 min) e alertas condicionais exclusivos para alto consumo de água, energia ou temperatura (`Migration 003`, `RF09`, `RF10`). | Alta | Sprint 3 | **Concluído** |
| **B-13** | Scripts Python de telemetria IoT (`populate_telemetry.py` e `clear_telemetry.py`), janelas de agregação de 1h (umidade/energia) e 10min (temperatura/precipitação) e modal de histórico completo do dia (`Migration 004`, `RF01`–`RF05`, `RF18`). | Alta | Sprint 3 | **Concluído** |
| **B-14** | Automação individual por setor (umidade ideal, gatilho, corte, chave Liga/Desliga, exclusão com confirmação) e CRUD completo de múltiplos agendamentos (`Migration 005`, `RF06`, `RF07`, `RF15`, `RN01`, `RN02`, `RN09`). | Alta | Sprint 3 | **Concluído** |
| **B-15** | Módulo de Relatórios com histórico mensal no banco (`monthly_consumption_history`), cálculo real de economia hídrica/energética e ROI em R$, exportação de gráfico vetorial em **PDF** e planilhas em **XLSX** e **CSV** (`Migration 006`, `RF16`, `RF17`, `RF23`, `RF24`, `RNF17`). | Alta | Sprint 3 | **Concluído** |
| **B-16** | Separação estrita de níveis de acesso no banco (`ADMIN` Master único `victor@gmail.com` e `Operador`), remoção do auto-cadastro público no login e gestão de operadores na aba Perfil pelo `ADMIN` (`Migration 007`, `RF20`, `RN06`, `RN11`). | Alta | Sprint 3 | **Concluído** |
| **B-17** | Validação física de leituras inconsistentes (`RNF04`, `RN05`), suspensão automática de irrigação sob precipitação suficiente (`RN04`, `RF04`), leitura de umidade do ar (`RF03`), gerenciamento de dispositivos IoT e falhas (`RF14`, `RF19`) e registro de produtividade (`RF21`, `RF22`) (`Migration 008`). | Alta | Sprint 3 | **Concluído** |
| **B-18** | Expansão da suíte automatizada para **78 testes com 100% de aprovação** (49 Backend + 29 Frontend) e atualização completa do ERS v3.0, diagramas e entregáveis finais. | Alta | Sprint 3 | **Concluído** |

---

## 3. Itens Retirados ou Adaptados do Escopo do MVP

| ID | Item Originalmente Previsto | Decisão tomada (Retirado / Adaptado) | Justificativa Técnica e de Negócio |
| :---: | :--- | :---: | :--- |
| **R-01** | Auto-cadastro público de novos usuários na tela inicial de Login (`RegisterScreen` público). | **Retirado do Login Público / Adaptado para o Perfil ADMIN** | Por segurança operacional (`RNF05` e `RN06`), em uma propriedade agrícola qualquer pessoa externa não pode criar conta e acionar pivôs. O cadastro de operadores passou a ser exclusivo do usuário `ADMIN` (`victor@gmail.com`) dentro da tela de Perfil. |
| **R-02** | Montagem física de malha de hardware LoRaWAN em campo rural real durante o semestre letivo. | **Adaptado para Simulação de Telemetria IoT via Scripts Python + API REST** | Conforme previsto nas restrições iniciais da demanda SAGA, a validação da camada de aplicação e automação foi realizada por meio do simulador de nós sensores (`scripts/populate_telemetry.py`) comunicando-se via JSON/HTTP com o backend e banco PostgreSQL. |
| **R-03** | Alertas fixos/estáticos na tela de Dashboard sem vínculo com limiares reais de telemetria. | **Retirado / Substituído por Motor Condicional de Limiares** | Alertas estáticos poluíam a visão do operador. Na Sprint 3, os alertas da Dashboard foram reescritos para disparar exclusivamente quando um setor monitorado ultrapassa limites críticos reais (`água >= 80 m³/h`, `energia >= 100 kWh` ou `temperatura >= 35°C`) e desaparecer automaticamente quando a leitura normaliza. |
| **R-04** | Homologação direta junto a órgãos governamentais de certificação ambiental e bancos de crédito rural. | **Fora do Escopo do Software (Atendido via Exportação Auditável RN13)** | Conforme a Regra de Negócio `RN13`, o software gera e exporta os relatórios auditáveis (PDF, XLSX e CSV) de economia hídrica e energética para instrução documental, não realizando homologação jurídica direta. |

---

## 4. Backlog Futuro (Propostas para Versões Pós-MVP / v4.0)

| ID | Funcionalidade Futura | Prioridade Futura | Valor Agregado Esperado |
| :---: | :--- | :---: | :--- |
| **F-01** | **Integração com Broker MQTT Nativo (Mosquitto / AWS IoT Core) e Firmware C++ ESP32** | Alta | Permitir comunicação bidirecional de ultra-baixa banda com microcontroladores ESP32 e gateways LoRa físicos em campo. |
| **F-02** | **Integração com APIs Meteorológicas Externas (INMET / OpenWeather)** | Alta | Antecipar a suspensão de irrigação antes mesmo da chuva começar, com base na previsão de precipitação por geolocalização da fazenda. |
| **F-03** | **Gestão Multi-Propriedade (Multi-Tenant) e Mapas Georreferenciados (GIS)** | Média | Permitir que grupos agrícolas corporativos gerenciem múltiplas fazendas e visualizem os pivôs sobre imagens de satélite. |
| **F-04** | **Modelos Preditivos de Machine Learning para Evapotranspiração (ETo)** | Média | Calcular a lâmina d'água ideal combinando estágio fenológico da cultura, radiação solar e retenção histórica do solo. |
| **F-05** | **Notificações Push Nativas (Firebase Cloud Messaging) e Alertas via WhatsApp/Telegram** | Média | Avisar o produtor imediatamente no celular em caso de vazamento na linha mestre ou queda de energia no bombeamento. |
| **F-06** | **Modo Offline-First no Aplicativo Mobile com Sincronização Local (SQLite / Hive)** | Média | Permitir consulta completa de relatórios e enfileiramento de comandos mesmo em zonas rurais sem cobertura 4G/Wi-Fi. |
| **F-07** | **Módulo de Manutenção Preventiva de Bombas e Hidrômetros** | Baixa | Alertar automaticamente a equipe técnica quando um conjunto motobomba atingir o limite de horas de operação para revisão. |
| **F-08** | **Dashboard ESG para Auditoria Externa (Acesso Read-Only para Certificadoras)** | Baixa | Gerar links de auditoria somente-leitura com assinatura digital para instituições financeiras de Crédito Rural Verde. |

---
*IrrigaTech — Backlog Final do Produto (Sprint 3).*
