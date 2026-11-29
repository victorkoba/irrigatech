# IrrigaTech — Manual de Instalação, Implantação e Execução (Sprint 3 Final)

Este manual detalha todos os procedimentos necessários para instalar, configurar, implantar, testar e operar o ecossistema completo do **IrrigaTech** (Banco de Dados PostgreSQL, API Backend Node.js, Simulador de Telemetria IoT em Python e Aplicativo Multiplataforma Flutter).

---

## 1. Visão Geral da Arquitetura de Implantação

O sistema **IrrigaTech** é composto por **4 módulos integrados**:
1. **Camada de Persistência Relacional:** Banco de dados **PostgreSQL 14+** na porta `5432`, provisionado com 15 tabelas e 8 migrations automáticas (`001` a `008`).
2. **Camada de Serviços e Automação (Back-End):** API RESTful em **Node.js / Express** na porta `3000`, equipada com arquitetura de dupla resiliência (*PostgreSQL + Fallback In-Memory*).
3. **Camada de Telemetria e Simulação IoT:** Scripts em **Python 3** (`scripts/populate_telemetry.py` e `scripts/clear_telemetry.py`) que simulam nós sensores ESP32 enviando leituras contínuas em tempo real para a API.
4. **Camada de Aplicação Cliente (Front-End):** Aplicativo responsivo em **Flutter 3.13+** compatível com **Google Chrome (Web)**, **Android (APK / Emulador)** e **Windows Desktop**.

---

## 2. Pré-Requisitos de Ambiente

| Ferramenta / Software | Versão Mínima Recomendada | Finalidade |
| :--- | :---: | :--- |
| **Node.js & npm** | `v18.0.0+` | Execução da API REST e do runner nativo de testes (`node:test`) |
| **Flutter SDK & Dart** | `v3.13.3+` | Compilação e execução do aplicativo mobile/web e suíte `flutter test` |
| **PostgreSQL** ou **Docker Desktop** | `v14+` | Banco de dados relacional (opcional graças ao modo *In-Memory Fallback*) |
| **Python** | `v3.8+` | Execução dos scripts de simulação de sensores IoT em tempo real |
| **DBeaver / pgAdmin 4** | Qualquer versão recente | Inspeção visual das 15 tabelas relacionais (opcional) |
| **Git** | `v2.30+` | Controle de versão e clonagem do repositório |

---

## 3. Passo a Passo de Instalação e Configuração

### Passo 1 — Clonar o Repositório
```bash
git clone https://github.com/victorkoba/irrigatech.git
cd irrigatech
```

### Passo 2 — Inicializar o Banco de Dados PostgreSQL

Você pode utilizar **Docker Compose** (recomendado, sobe o banco em 1 comando) ou uma instância local do PostgreSQL / DBeaver:

#### Opção A: Via Docker Compose
```bash
cd backend
docker compose up -d
```
*O container `irrigatech_postgres` será iniciado na porta `5432` com usuário `postgres`, senha `postgrespassword` e banco `irrigatech`.*

#### Opção B: Via PostgreSQL Local / DBeaver
1. Abra o **DBeaver** e conecte-se ao seu servidor PostgreSQL (`localhost:5432`).
2. Crie o banco de dados `irrigatech` (caso não exista).
3. Abra e execute o script completo `backend/database/schema.sql` (`Alt + X`), ou deixe que o próprio backend execute as 8 migrations automaticamente no próximo passo.

---

### Passo 3 — Configurar e Iniciar o Back-End (Node.js)

No diretório `backend`:
```bash
cd backend

# 1. Instalar dependências
npm install

# 2. (Opcional) Executar migrations manualmente
npm run migrate

# 3. Iniciar o servidor da API REST na porta 3000
npm start
# Ou em modo de desenvolvimento com auto-reload:
npm run dev
```

* **Verificação de Saúde (Health Check):** Acesse `http://localhost:3000/api/health` no navegador. O retorno deverá indicar `"status": "online"`.

> **Nota sobre Dupla Resiliência:** Caso o PostgreSQL não esteja ativo na máquina, o backend exibirá um aviso no console e chaveará automaticamente para o modo de memória seguro (*In-Memory Fallback*), permitindo utilizar e testar 100% do aplicativo sem interrupção.

---

### Passo 4 — Executar os Scripts Python de Telemetria IoT (Opcional / Recomendado)

Para alimentar o sistema com leituras contínuas de sensores IoT (umidade do solo, temperatura, umidade do ar, precipitação, consumo de água e energia elétrica):

Abra um novo terminal na raiz do projeto (`irrigatech`):
```bash
# Popular histórico inicial de 24h e iniciar envio contínuo a cada 5 segundos
python scripts/populate_telemetry.py

# Para enviar apenas 1 rodada de leituras e encerrar:
python scripts/populate_telemetry.py --once

# Para limpar todos os dados de telemetria do banco:
python scripts/clear_telemetry.py
```

---

### Passo 5 — Executar o Aplicativo Front-End (Flutter)

Abra um terminal na raiz do projeto (`irrigatech`):
```bash
# 1. Baixar pacotes do Flutter
flutter pub get

# 2. Executar no Google Chrome (Web)
flutter run -d chrome

# Ou executar no Windows Desktop:
flutter run -d windows

# Ou executar em Emulador / Dispositivo Android:
flutter run -d android
```

---

## 4. Credenciais de Acesso ao Sistema (RBAC)

O sistema possui separação estrita de permissões entre **ADMIN (Master)** e **Operador**:

| Perfil de Acesso | E-mail | Senha | Permissões no Sistema |
| :--- | :--- | :---: | :--- |
| **ADMIN (Master Único)** | `victor@gmail.com` | `123456` | Acesso total a todas as abas + **Gerenciamento e Cadastro de Novos Operadores** na aba Perfil |
| **Operador de Campo** | `operador@irrigatech.com` | `123456` | Monitoramento em tempo real, controle de setores, agendamentos, parada de emergência e exportação de relatórios |

---

## 5. Execução da Suíte de Testes Automatizados (78 Testes)

### 5.1. Testes de Integração da API e Banco de Dados (49 Testes)
```bash
cd backend
npm test
```

### 5.2. Testes Unitários, Serviços e Widgets do Flutter (29 Testes)
```bash
flutter test
```

---

## 6. Guia Rápido de Operação por Módulo

1. **Dashboard:** Visualize o status geral do sistema (`ATIVO` / `SUSPENSO`), a próxima irrigação agendada, os cards de média consolidada de 1 em 1 hora (mantidos estáticos por 59 minutos) e os alertas críticos gerados quando algum setor ultrapassa os limites de água (`>= 80 m³/h`), energia (`>= 100 kWh`) ou temperatura (`>= 35°C`).
2. **Controle:** Cadastre novos setores agrícolas, edite a umidade ideal e limites de gatilho/corte de cada setor (acionando automaticamente a irrigação quando `umidade atual < umidade ideal`), ative/desative setores na chave Liga/Desliga, gerencie múltiplos agendamentos programados e utilize o botão **Desligar Tudo (Parada de Emergência)** com restauração inteligente de estado ao clicar em **Reativar Sistema**.
3. **Monitoramento:** Acompanhe por setor as médias de 1 hora (Umidade do Solo e Consumo de Energia) e de 10 minutos (Temperatura e Precipitação), o gráfico horário de colunas, o modal **Ver Todo o Histórico do Dia** e a tabela de Comparativo Semanal de Consumo.
4. **Relatórios:** Analise a economia mensal de água (`m³`), energia (`kWh`) e **ROI Financeiro Estimado em R$** frente ao mês anterior, o gráfico comparativo mês a mês (`Abr/26` a `Out/26`), o log de eventos de acionamento e exporte relatórios reais do banco em **PDF**, **XLSX (Excel)** e **CSV**.
5. **Perfil:** Consulte seus dados de sessão e nível de acesso. Caso esteja autenticado como `ADMIN` (`victor@gmail.com`), cadastre novos operadores diretamente pelo formulário integrado ao banco de dados.

---
*IrrigaTech — Manual Oficial de Instalação, Implantação e Execução (Sprint 3).*
