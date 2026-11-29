# IrrigaTech — Apresentação Oficial para a Mostra de Projetos (Sprint 3 Final)

Roteiro Executivo, Estrutura de Slides (Deck da Mostra), Demonstração ao Vivo do MVP e Argumentação Técnica de Negócio.

---

## 1. Identificação do Projeto

* **Produto:** IrrigaTech — Sistema Inteligente de Monitoramento e Automação de Irrigação Agrícola
* **Demanda SAGA SENAI:** Sistema Inteligente para o Agronegócio (ID `11889` — **AGRO TECH GOIÁS / GO**)
* **Instituição:** Faculdade de Tecnologia SENAI Félix Guisard (Taubaté/SP) — ADS 2º Semestre / 2026
* **Orientadores:** Prof.º Wesley Fioreze e Prof.º Marcello Benevides
* **Equipe:**
  1. Enrico Augusto Pereira Naba
  2. João Gustavo Mota Ramos
  3. João Pedro da Cunha Machado
  4. Rodrigo Santos Graça
  5. Victor Luiz Koba Batista
  6. Vitório Fraga Motta

---

## 2. Estrutura Completa de Slides (12 Slides para a Mostra)

### Slide 01 — Capa & Proposta de Valor
* **Título:** IrrigaTech: Automação Hídrica, Telemetria IoT e Inteligência Sustentável para o Agronegócio.
* **Subtítulo:** Transformando o manejo manual da irrigação em decisões automatizadas baseadas em dados em tempo real.
* **Selo:** Demanda Real SAGA SENAI — AGRO TECH GOIÁS.

---

### Slide 02 — O Problema Industrial (Dores do Agronegócio)
* **Cenário Atual:** Propriedades rurais dependem de manejo manual e empírico da irrigação.
* **Consequências Diretas:**
  1. **Desperdício Hídrico:** Irrigação excessiva ou em momentos de chuva/solo já saturado.
  2. **Alto Custo de Energia Elétrica:** Bombeamento desnecessário em horários críticos.
  3. **Perda de Produtividade:** Estresse hídrico por atraso no acionamento manual.
  4. **Barreira de Custo:** Soluções automatizadas disponíveis no mercado são majoritariamente importadas e de alto custo de aquisição.
  5. **Falta de Rastreabilidade ESG:** Ausência de relatórios auditáveis para obtenção de certificações ambientais e Crédito Rural Verde.

---

### Slide 03 — A Solução IrrigaTech
* **Como Funciona o Ciclo em Malha Fechada:**
  1. **Coleta em Campo (IoT):** Sensores captam umidade do solo, temperatura ambiente, umidade do ar, precipitação, vazão hídrica e energia.
  2. **Validação e Processamento (Back-End):** A API filtra ruídos/leituras inválidas (`RNF04`) e compara com a umidade ideal de cada setor/cultura (`RN01`, `RN09`).
  3. **Automação Inteligente:** Aciona válvulas automaticamente quando a umidade cai abaixo do ideal (`RF06`), interrompe ao atingir o corte ou sob chuva suficiente (`RF07`, `RN04`) e bloqueia setores com vazamento (`RNF07`).
  4. **Controle Remoto & BI Financeiro (App Flutter):** O produtor monitora tudo pelo celular/web, comanda setores à distância e exporta relatórios de ROI em **PDF, XLSX e CSV**.

---

### Slide 04 — Arquitetura Técnica Integrada (4 Camadas)
```mermaid
flowchart LR
    subgraph Campo["1. Camada IoT & Telemetria"]
        S1["Sensores Solo & Clima (ESP32)"]
        PY["Simulador Contínuo (Python)"]
    end
    subgraph Backend["2. Back-End Node.js / Express"]
        API["API REST (28 Endpoints)"]
        AUT["Motor de Automação & Fail-Safe"]
        RBAC["Auth JWT & RBAC (ADMIN / Operador)"]
    end
    subgraph Banco["3. Persistência Relacional"]
        PG[("PostgreSQL 14+\n15 Tabelas | 8 Migrations")]
        MEM["Fallback In-Memory\n(Zero Downtime)"]
    end
    subgraph App["4. Front-End Multiplataforma"]
        FL["App Flutter (Web / Android / Desktop)"]
        EXP["Exportador PDF / XLSX / CSV"]
    end

    S1 --> API
    PY --> API
    API --> AUT
    API --> RBAC
    AUT --> PG
    AUT -.-> MEM
    FL <--> API
    FL --> EXP
```

---

### Slide 05 — Módulo 1: Dashboard Executivo & Snapshots de 1 Hora
* **Status Geral em Tempo Real:** Indica se o sistema está `ATIVO` ou `SUSPENSO` e exibe o próximo agendamento ativo.
* **Cards Consolidados de 1 em 1 Hora:** Calcula a média horária das leituras de Consumo de Água (`m³/h`), Energia (`kWh`), Temperatura (`°C`) e Eficiência (`%`), mantendo o snapshot estático por 59 minutos no banco (`dashboard_hourly_snapshots`).
* **Alertas Condicionais Inteligentes:** O mural de alertas só é exibido quando algum setor ultrapassa limites críticos reais (`Água >= 80 m³/h`, `Energia >= 100 kWh` ou `Temperatura >= 35°C`) e normaliza automaticamente.

---

### Slide 06 — Módulo 2: Controle de Setores, Automação e Fail-Safe
* **Parametrização Individual por Setor (`RN09`):** Cada setor possui sua própria Umidade Ideal, Gatilho Mínimo, Teto de Corte e chave Liga/Desliga.
* **Acionamento Automático Imediato:** Se a umidade atual estiver abaixo da ideal (ex.: `45% < 60%`), o sistema ativa a válvula automaticamente e registra o motivo no banco.
* **Bloqueio de Segurança (`RNF07`):** Setores com falha/vazamento (ex.: `Setor C`) são bloqueados contra acionamento acidental.
* **Parada de Emergência com Snapshot:** O botão **Desligar Tudo** corta imediatamente todas as válvulas salvando o estado ativo; ao clicar em **Reativar Sistema**, os setores que estavam operando são restaurados com suas vazões originais.
* **Múltiplos Agendamentos:** CRUD completo de horários programados para todos os setores ou talhões específicos.

---

### Slide 07 — Módulo 3: Monitoramento IoT & Janelas Temporais
* **Janelas de Agregação Distintas no Banco (`sector_monitoring_snapshots`):**
  * **Umidade do Solo & Consumo de Energia:** Média consolidada de **1 em 1 hora**.
  * **Temperatura & Precipitação:** Média de alta frequência de **10 em 10 minutos**.
* **Gráfico Horário em Colunas + Histórico Completo do Dia:** Visualização rápida das últimas horas e modal detalhado com todas as leituras recebidas no dia e exportação CSV.
* **Gerenciamento de Dispositivos IoT (`RF14` e `RF19`):** Monitoramento de nós sensores/atuadores ESP32 e detecção de falhas de comunicação.

---

### Slide 08 — Módulo 4: Relatórios Financeiros (ROI em R$), ESG e Exportação
* **Histórico Mensal Real no Banco (`monthly_consumption_history`):** Série de `Abr/26` a `Out/26` aplicando tarifas agrícolas reais (`Água: R$ 3,85/m³` | `Energia: R$ 0,78/kWh`).
* **Resultados Obtidos no Ciclo Recente (`Out/26` vs `Set/26`):**
  * **Economia de Água:** `300 m³ poupados` (`-21,1%` -> **R$ 1.155,00** economizados).
  * **Economia de Energia:** `245 kWh poupados` (`-19,8%` -> **R$ 191,10** economizados).
  * **ROI / Economia Total no Mês:** **R$ 1.346,10 / mês** por conjunto monitorado.
* **Exportação Multi-Formato (`RF23`):**
  * **PDF Vetorial:** Gráfico de barras de economia mensal em R$ + tabela analítica.
  * **XLSX (Excel) e CSV:** Planilhas de Consumo de Água, Eficiência Energética e Log Auditável de Eventos.

---

### Slide 09 — Módulo 5: Segurança e Controle de Acesso (RBAC)
* **Autenticação Criptográfica:** Senhas protegidas com `bcrypt` e sessões via token `JWT`.
* **Separação Estrita de Perfis no Banco (`Migration 007`):**
  * **ADMIN Master Único (`victor@gmail.com`):** Acesso administrativo completo e formulário exclusivo na aba **Perfil** para cadastrar e listar novos operadores.
  * **Operador (`operador@irrigatech.com`):** Acesso operacional às abas de campo sem permissão de criar contas administrativas.
  * **Segurança de Acesso:** Auto-cadastro público removido da tela de login para impedir acesso externo não autorizado.

---

### Slide 10 — Qualidade de Software: 78 Testes Automatizados (100% Aprovação)
* **Backend Node.js (`49 testes` em `9 suítes` via `node:test`):**
  * Valida todas as 28 rotas, códigos HTTP (`200`, `201`, `400`, `401`, `404`, `409`), rejeição de leituras inválidas (`RNF04`), suspensão por chuva (`RN04`), snapshot de emergência e exportação PDF/XLSX/CSV.
* **Frontend Flutter (`29 testes` em `4 suítes` via `flutter test`):**
  * Valida modelos, regras reativas do `IrrigationService`, telas de autenticação e navegação sem *overflow*.
* **Arquitetura Dual-Mode + Auto-Migrations:** 8 migrations versionadas aplicadas automaticamente no PostgreSQL + fallback em memória com zero downtime.

---

### Slide 11 — Viabilidade Econômica e Comparativo com Importados (`RNF01`)
* **Investimento Estimado da Solução Completa (Hardware + Software):** R$ 60.500,00 (desenvolvimento completo) / Kit por propriedade com custo nacional competitivo.
* **Custo de Instalação por Propriedade:** R$ 1.200,00 + assinatura SaaS mensal acessível.
* **Payback Rápido:** A economia combinada de água (~21%), energia (~20%) e aumento de produtividade (+12% a +15% em sacas/ha) amortiza o investimento do produtor em poucos ciclos de safra e viabiliza documentação para **Crédito Rural Verde**.

---

### Slide 12 — Conclusão e Próximos Passos (Evolução Pós-MVP)
* **Entregas 100% Concluídas:** MVP funcional, 15 tabelas PostgreSQL, 28 endpoints REST, 78 testes aprovados e documentação completa de engenharia.
* **Roadmap Futuro:**
  1. Implantação de malha física ESP32 com rádio **LoRaWAN (915 MHz)** e broker **MQTT**.
  2. Integração preditiva com API meteorológica (**INMET / OpenWeather**).
  3. Arquitetura Multi-Fazenda (*Multi-Tenant*) com mapas georreferenciados e notificações Push.

---

## 3. Roteiro de Demonstração ao Vivo na Mostra (5 Minutos)

1. **Minuto 1 — Login & Segurança RBAC:** Entrar com o usuário `ADMIN` (`victor@gmail.com` / `123456`), mostrar na aba **Perfil** a listagem de usuários do banco e o cadastro exclusivo de novos operadores.
2. **Minuto 2 — Dashboard & Telemetria Python:** Mostrar na **Dashboard** o status `SISTEMA ATIVO`, os cards de média horária de 1h e rodar o script `python scripts/populate_telemetry.py --once` para demonstrar a integração em tempo real.
3. **Minuto 3 — Controle, Automação por Setor & Parada de Emergência:** Na aba **Controle**, editar um setor colocando a umidade ideal acima da atual para ver a irrigação ligar automaticamente; em seguida, clicar em **Desligar Tudo (Parada de Emergência)** e depois em **Reativar Sistema**, mostrando a restauração inteligente dos setores.
4. **Minuto 4 — Monitoramento Horário:** Na aba **Monitoramento**, alternar entre setores, exibir as médias de 1h (umidade/energia) e 10min (temperatura/chuva) e abrir o modal **Ver Todo o Histórico do Dia**.
5. **Minuto 5 — Relatórios Financeiros & Download PDF/XLSX:** Na aba **Relatórios**, mostrar o ROI mensal em R$, clicar em **Baixar Gráfico em PDF** e exportar uma planilha em **XLSX (Excel)** ou **CSV**.

---
*IrrigaTech — Roteiro Oficial de Apresentação para a Mostra de Projetos (Sprint 3).*
