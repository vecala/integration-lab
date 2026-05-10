#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Integration Lab - up-all.sh
# ------------------------------------------------------------
# Arranca todo el laboratorio ya inicializado:
# 1) Verifica la red compartida
# 2) Levanta MySQL + Adminer
# 3) Espera a que MySQL esté healthy
# 4) Levanta WSO2 API Manager
# 5) Levanta n8n
# 6) Levanta Prism mock server
# ============================================================

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

MYSQL_DIR="$ROOT_DIR/infra/mysql"
WSO2_DIR="$ROOT_DIR/infra/wso2-apim"
N8N_DIR="$ROOT_DIR/infra/n8n"
MOCK_DIR="$ROOT_DIR/infra/mock-server"

NETWORK_NAME="integration-lab-net"
MYSQL_CONTAINER="ilab-mysql"

echo "==> [1/6] Verificando red compartida..."
docker network inspect "$NETWORK_NAME" >/dev/null 2>&1 || docker network create "$NETWORK_NAME"

echo "==> [2/6] Levantando MySQL + Adminer..."
cd "$MYSQL_DIR"
docker compose --env-file .env up -d

echo "==> [3/6] Esperando a que MySQL esté healthy..."
for i in {1..60}; do
  HEALTH="$(docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{else}}starting{{end}}' "$MYSQL_CONTAINER" 2>/dev/null || true)"
  if [[ "$HEALTH" == "healthy" ]]; then
    echo "MySQL listo."
    break
  fi
  echo "Esperando MySQL... intento $i/60"
  sleep 5
done

FINAL_HEALTH="$(docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{else}}starting{{end}}' "$MYSQL_CONTAINER" 2>/dev/null || true)"
if [[ "$FINAL_HEALTH" != "healthy" ]]; then
  echo "ERROR: MySQL no ha llegado a estado healthy."
  exit 1
fi

echo "==> [4/6] Levantando WSO2 API Manager..."
cd "$WSO2_DIR"
docker compose --env-file .env up -d

if [[ -d "$N8N_DIR" ]]; then
  echo "==> [5/6] Levantando n8n..."
  cd "$N8N_DIR"
  docker compose --env-file .env up -d
else
  echo "==> [5/6] Stack n8n no encontrado. Se omite."
fi

if [[ -d "$MOCK_DIR" ]]; then
  echo "==> [6/6] Levantando Prism mock server..."
  cd "$MOCK_DIR"
  docker compose --env-file .env up -d
else
  echo "==> [6/6] Stack mock-server no encontrado. Se omite."
fi

echo "Entorno arrancado."