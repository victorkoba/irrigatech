#!/usr/bin/env python3
"""
Script de População de Telemetria — IrrigaTech
----------------------------------------------
Gera leituras de sensores de 10 em 10 segundos para todos os setores ativos
cadastrados no banco de dados PostgreSQL via API do Backend (http://localhost:3000).

Funcionalidades atendidas:
1. Popula o histórico inicial do dia (de 1 em 1 hora) e o comparativo semanal
   assim que o script é iniciado.
2. A cada 10 segundos, busca a lista atualizada de setores do Controle
   (garantindo que setores adicionados ou excluídos sejam refletidos automaticamente)
   e grava novas leituras de:
   - Umidade do Solo (%) -> usada na média de 1 em 1 hora e no gráfico de colunas
   - Temperatura (°C) -> usada na média de 10 em 10 minutos
   - Precipitação (mm) -> usada na média de 10 em 10 minutos
   - Consumo de Energia (kWh) -> usada na média de 1 em 1 hora
   - Consumo de Água (L) e Eficiência (%) -> atualizam o Comparativo Semanal e Dashboard
3. Ocasionalmente simula picos de Água, Energia ou Temperatura para demonstrar
   os alertas condicionais na Dashboard.

Como executar:
    python scripts/populate_telemetry.py           # Loop contínuo (10s em 10s, alternando estados e alertas)
    python scripts/populate_telemetry.py --once    # Executa 1 rodada rápida e encerra
    python scripts/populate_telemetry.py --critico # Dispara IMEDIATAMENTE um alerta crítico na Dashboard e ativa irrigação por umidade baixa
    python scripts/populate_telemetry.py --normal  # Normaliza IMEDIATAMENTE todos os setores (remove alertas críticos da Dashboard)
"""

import json
import random
import sys
import time
import urllib.error
import urllib.request
from datetime import datetime

API_BASE_URL = "http://localhost:3000/api"
INTERVAL_SECONDS = 10


def api_request(method: str, path: str, payload: dict | None = None) -> dict | list | None:
    url = f"{API_BASE_URL}{path}"
    data = None
    headers = {"Content-Type": "application/json"}
    if payload is not None:
        data = json.dumps(payload).encode("utf-8")

    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=10) as response:
            raw = response.read().decode("utf-8")
            return json.loads(raw) if raw else None
    except urllib.error.HTTPError as e:
        err_body = e.read().decode("utf-8", errors="ignore")
        print(f"[ERRO HTTP {e.code}] {method} {url}: {err_body}")
        return None
    except urllib.error.URLError as e:
        print(f"[ERRO DE CONEXÃO] Não foi possível conectar em {url}: {e.reason}")
        print("Certifique-se de que o backend Node.js está rodando (cd backend && npm run dev).")
        return None


def seed_initial_history():
    print("=" * 65)
    print("🌱 [IrrigaTech] Inicializando histórico de telemetria no banco...")
    res = api_request("POST", "/monitoring/seed-history", {})
    if res and res.get("success"):
        print(f"✅ {res.get('message')}")
    else:
        print("⚠️ Não foi possível inicializar o histórico inicial. Verifique o backend.")
    print("=" * 65)


def generate_reading_for_sector(sector: dict, tick_count: int, mode: str = "auto") -> dict:
    sector_id = sector.get("id", "setor_a")
    is_irrigating = sector.get("status") == "irrigating" or bool(sector.get("isIrrigating", False))
    ideal_moisture = float(sector.get("idealMoisture", 60.0))

    # Modo --normal: força valores normais e umidade adequada para limpar alertas
    if mode == "normal":
        moisture = round(min(90.0, ideal_moisture + 5.0), 1)
        temperature = 26.5
        air_humidity = 65.0
        precipitation = 0.0
        water_consumption = 42.0 if is_irrigating else 0.0
        energy_consumption = 38.0 if is_irrigating else 0.0
        return {
            "sectorId": sector_id,
            "moisture": moisture,
            "temperature": temperature,
            "airHumidity": air_humidity,
            "precipitation": precipitation,
            "waterConsumption": water_consumption,
            "energyConsumption": energy_consumption,
            "efficiency": 95.0,
            "forceSnapshotRefresh": True,
        }

    # Modo --critico (ou a cada 3 ciclos no modo contínuo):
    # - No Setor A: dispara pico crítico de Água (>=80), Energia (>=100) e Temperatura (>=35°C) para gerar Alerta Crítico na Dashboard
    # - No Setor B: reduz umidade abaixo da ideal (ex: 32% < 60%) para acionar a irrigação automática ao vivo!
    is_spike_tick = (mode == "critico") or (tick_count > 0 and tick_count % 3 == 0)

    if is_spike_tick and sector_id == "setor_a":
        return {
            "sectorId": sector_id,
            "moisture": 34.0,
            "temperature": 38.5,
            "airHumidity": 42.0,
            "precipitation": 0.0,
            "waterConsumption": 96.0,
            "energyConsumption": 118.0,
            "efficiency": 89.0,
            "forceSnapshotRefresh": True,
        }

    if is_spike_tick and sector_id == "setor_b":
        return {
            "sectorId": sector_id,
            "moisture": 29.0,
            "temperature": 33.0,
            "airHumidity": 48.0,
            "precipitation": 0.0,
            "waterConsumption": 48.0,
            "energyConsumption": 44.0,
            "efficiency": 93.0,
            "forceSnapshotRefresh": True,
        }

    # Operação normal com variação realista
    base_moisture = 64.0 if is_irrigating else 54.0
    moisture = round(random.uniform(base_moisture - 6.0, base_moisture + 8.0), 1)
    temperature = round(random.uniform(23.0, 30.5), 1)
    air_humidity = round(random.uniform(54.0, 80.0), 1)
    precipitation = round(random.choice([0.0, 0.0, 0.2, 0.5, 1.2, 2.0]), 1)
    water_consumption = round(random.uniform(40.0, 65.0) if is_irrigating else random.uniform(15.0, 35.0), 1)
    energy_consumption = round(random.uniform(35.0, 58.0) if is_irrigating else random.uniform(12.0, 30.0), 2)
    efficiency = round(random.uniform(92.0, 97.5), 1)

    return {
        "sectorId": sector_id,
        "moisture": moisture,
        "temperature": temperature,
        "airHumidity": air_humidity,
        "precipitation": precipitation,
        "waterConsumption": water_consumption,
        "energyConsumption": energy_consumption,
        "efficiency": efficiency,
        "forceSnapshotRefresh": tick_count == 1,
    }


def run_loop(run_once: bool = False, mode: str = "auto"):
    if mode == "auto":
        seed_initial_history()
    tick = 0

    try:
        while True:
            tick += 1
            now_str = datetime.now().strftime("%H:%M:%S")
            sectors = api_request("GET", "/sectors")

            if not sectors or not isinstance(sectors, list):
                print(f"[{now_str}] ⚠️ Nenhum setor encontrado ou backend indisponível.")
            else:
                label_mode = "PICO CRÍTICO / AUTOMAÇÃO" if (mode == "critico" or (mode == "auto" and tick % 3 == 0)) else ("NORMALIZAÇÃO" if mode == "normal" else "TELEMETRIA CONTÍNUA")
                print(f"\n[{now_str}] 🔄 Ciclo #{tick} [{label_mode}] — Enviando leituras para {len(sectors)} setor(es):")
                for sector in sectors:
                    payload = generate_reading_for_sector(sector, tick, mode=mode)
                    res = api_request("POST", "/monitoring/readings", payload)
                    if res is not None:
                        alert_info = " 🚨 [ALERTA CRÍTICO GERADO NA DASHBOARD!]" if res.get("triggeredAlert") else ""
                        print(
                            f"   • {sector.get('name')} ({sector.get('id')}): "
                            f"Umidade={payload['moisture']}% | "
                            f"Temp={payload['temperature']}°C | "
                            f"Precip={payload['precipitation']}mm | "
                            f"Energia={payload['energyConsumption']}kWh | "
                            f"Água={payload['waterConsumption']}m³/h{alert_info}"
                        )

            if run_once or mode in ("critico", "normal"):
                print("\n✅ Execução concluída com sucesso!")
                break

            time.sleep(INTERVAL_SECONDS)
    except KeyboardInterrupt:
        print("\n🛑 Script de população finalizado pelo usuário.")


if __name__ == "__main__":
    is_critico = "--critico" in sys.argv or "--alert" in sys.argv
    is_normal = "--normal" in sys.argv
    once_flag = "--once" in sys.argv or is_critico or is_normal
    selected_mode = "critico" if is_critico else ("normal" if is_normal else "auto")
    run_loop(run_once=once_flag, mode=selected_mode)
