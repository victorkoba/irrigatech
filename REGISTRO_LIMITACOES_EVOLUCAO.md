# IrrigaTech — Registro das Limitações do MVP e Propostas de Evolução (Sprint 3 Final)

Este documento consolida de forma transparente as **limitações técnicas e operacionais** presentes na versão atual do MVP (**IrrigaTech v3.0**) e estabelece as **propostas estruturadas de evolução** para a transição do protótipo funcional para um produto comercial em escala industrial no agronegócio.

---

## 1. Registro das Limitações Atuais do MVP

Embora o MVP atenda a **100% dos 24 Requisitos Funcionais, 17 Requisitos Não Funcionais e 13 Regras de Negócio** especificados para o projeto integrador, existem limitações naturais de escopo e infraestrutura inerentes ao ambiente acadêmico e de validação:

### 1.1. Simulação de Hardware IoT via Software (Scripts Python)
* **Limitação Atual:** As leituras de umidade do solo, temperatura, umidade do ar, precipitação, vazão hídrica e consumo de energia elétrica são atualmente geradas e enviadas à API REST por meio de scripts em Python (`scripts/populate_telemetry.py`) ou requisições HTTP diretas, em vez de sensores capacitivos e válvulas solenoides físicas instaladas em uma lavoura real.
* **Impacto:** Não contempla ruídos elétricos reais de conversores analógico-digitais (ADC), calibração física em diferentes texturas de solo (argiloso vs. arenoso) nem perda de pacotes por sombreamento de relevo em rádio LoRa.

### 1.2. Protocolo de Comunicação Baseado em HTTP REST (Polling)
* **Limitação Atual:** A comunicação entre os nós de telemetria, o backend Node.js e o aplicativo Flutter utiliza requisições HTTP REST síncronas.
* **Impacto:** Para dezenas de setores o desempenho é excelente (`< 5 ms`), porém em cenários de larga escala com milhares de sensores transmitindo a cada segundo ou para envio instantâneo de comandos do servidor para o microcontrolador em redes móveis instáveis (2G/3G rural), o protocolo HTTP possui maior sobrecarga de cabeçalho que protocolos orientados a eventos como **MQTT** ou **WebSockets**.

### 1.3. Modelo de Propriedade Única e Único Administrador Master
* **Limitação Atual:** O banco de dados atual modela os setores agrícolas (`sectors`) dentro de uma única propriedade rural, com uma regra de negócio que restringe o perfil `ADMIN` a um único usuário master (`victor@gmail.com`) e classifica os demais como `Operador`.
* **Impacto:** Grupos corporativos do agronegócio (como clientes da *AGRO TECH GOIÁS* que possuem várias fazendas em municípios distintos) necessitariam de isolamento multi-propriedade (*Multi-Tenancy*) e múltiplos administradores regionais.

### 1.4. Agendamento Horário Baseado em Estado Persistido sem Worker Cron Embarcado
* **Limitação Atual:** Os múltiplos agendamentos de irrigação (`irrigation_schedules`) são persistidos, validados e sincronizados com o painel de próxima irrigação no PostgreSQL, mas o disparo físico no minuto exato depende de um processo agendador externo (*cron job* ou loop do firmware/script) consultando o endpoint de agendamento.
* **Impacto:** Se não houver um worker contínuo rodando em segundo plano no servidor no horário programado, o agendamento permanece apenas sinalizado na interface.

### 1.5. Ausência de Previsão Meteorológica Externa Preditiva
* **Limitação Atual:** A Regra de Negócio `RN04` suspende ou impede a irrigação automática quando o sensor pluviométrico detecta precipitação suficiente (`>= 10 mm`). Entretanto, o sistema reage à chuva *no momento em que ela ocorre*, não consultando APIs meteorológicas externas para saber se choverá nas próximas 2 horas.
* **Impacto:** Uma irrigação automática pode ser iniciada 30 minutos antes de uma chuva forte prevista pela meteorologia, reduzindo o potencial máximo de economia hídrica.

---

## 2. Propostas de Evolução Técnica e Funcional (Roadmap Pós-MVP)

Para superar as limitações acima e preparar o **IrrigaTech** para implantação comercial em campo, propõem-se as seguintes evoluções:

### 2.1. Camada Física Embarcada (ESP32 + LoRaWAN + Broker MQTT)
* **Proposta:** Implementar o firmware embarcado em C++/Arduino para o microcontrolador **ESP32**, integrando sensores capacitivos anticorrosivos de umidade de solo, sensor climático **DHT22**, pluviômetro de báscula, sensor de vazão **YF-S201** e módulo relé optoacoplado para válvulas solenoides 24V.
* **Arquitetura:** Os nós de campo transmitirão via **LoRa (915 MHz)** até um Gateway central na sede da fazenda, que publicará os dados em um broker **MQTT (Eclipse Mosquitto)** conectado ao backend Node.js.

### 2.2. Comunicação em Tempo Real via WebSockets / Server-Sent Events (SSE)
* **Proposta:** Adicionar suporte a **Socket.IO / WebSockets** no backend Node.js e no aplicativo Flutter.
* **Benefício:** Eliminação de recarregamentos manuais; qualquer alerta crítico de vazamento ou mudança de status de válvula será empurrado (*push*) em menos de 100ms para a tela de todos os operadores conectados.

### 2.3. Integração Preditiva com APIs Climáticas (OpenWeather / INMET)
* **Proposta:** Integrar um serviço no backend que consulte a previsão de probabilidade e volume de chuva para as coordenadas GPS da fazenda antes de acionar qualquer ciclo automático ou agendado.
* **Benefício:** Caso a previsão indique `> 70%` de chance de chuva significativa nas próximas 3 horas, o sistema posterga preventivamente o ciclo de irrigação, maximizando a economia de água e energia elétrica.

### 2.4. Arquitetura Multi-Propriedade (Multi-Tenant) e RBAC Granular por Fazenda
* **Proposta:** Expandir a modelagem relacional com a entidade `properties` (Fazendas/Propriedades) e uma tabela associativa `user_property_permissions`, permitindo que um mesmo grupo empresarial gerencie diversas fazendas e atribua permissões de `ADMIN`, `Engenheiro Agrônomo`, `Operador de Campo` e `Auditor Ambiental` por unidade.

### 2.5. Worker de Agendamento Autônomo (`node-cron`) e Notificações Push Mobile
* **Proposta:** Incorporar um worker interno com `node-cron` no servidor Node.js para disparar automaticamente os ciclos cadastrados em `irrigation_schedules` no minuto exato e integrar o **Firebase Cloud Messaging (FCM)** ao app Flutter para envio de notificações push ao celular do produtor mesmo com o aplicativo fechado.

### 2.6. Inteligência Artificial para Cálculo de Evapotranspiração (Penman-Monteith)
* **Proposta:** Evoluir o motor de regras para um modelo agronômico baseado na equação de Penman-Monteith e coeficientes de cultura ($K_c$) por fase fenológica (germinação, floração, enchimento de grãos de Soja, Milho, Café e Algodão), recomendando automaticamente a umidade ideal e a lâmina d'água ótima para cada talhão.

---

## 3. Matriz Síntese: Limitação vs. Proposta de Evolução

| Nº | Limitação Identificada no MVP | Proposta de Evolução | Complexidade | Impacto no Negócio |
| :-: | :--- | :--- | :---: | :---: |
| **01** | Telemetria simulada via script Python | Firmware ESP32 + Sensores físicos + Gateway LoRa/MQTT | Média | **Muito Alto** |
| **02** | Comunicação REST sob demanda | WebSockets bidirecionais + Broker MQTT | Baixa | **Alto** |
| **03** | Escopo de propriedade única e 1 ADMIN | Multi-Tenancy por Fazenda + Perfis Granulares | Média | **Alto** |
| **04** | Reação à chuva apenas por leitura atual | Integração preditiva com API INMET / OpenWeather | Baixa | **Muito Alto** |
| **05** | Agendamento passivo no banco | Worker `node-cron` ativo + Push Notifications (FCM) | Baixa | **Alto** |
| **06** | Limiares fixos configurados pelo usuário | Recomendação automática por cultura ($K_c$) e IA | Alta | **Médio** |

---
*IrrigaTech — Registro Oficial de Limitações e Propostas de Evolução (Sprint 3).*
