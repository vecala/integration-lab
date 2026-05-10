#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Integration Lab - down-all.sh
# ------------------------------------------------------------
# Para todo el laboratorio en orden inverso al arranque:
# 1) Prism mock server
# 2) n8n
# 3) WSO2 API Manager
# 4) MySQL + Adminer
# ============================================================

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

MYSQL_DIR="$ROOT_DIR/infra/mysql"
WSO2_DIR="$ROOT_DIR/infra/wso2-apim"
N8N_DIR="$ROOT_DIR/infra/n8n"
MOCK_DIR="$ROOT_DIR/infra/mock-server"

if [[ -d "$MOCK_DIR" ]]; then
  echo "==> [1/4] Parando Prism mock server..."
  cd "$MOCK_DIR"
  docker compose --env-file .env down || true
else
  echo "==> [1/4] Stack mock-server no encontrado. Se omite."
fi

if [[ -d "$N8N_DIR" ]]; then
  echo "==> [2/4] Parando n8n..."
  cd "$N8N_DIR"
  docker compose --env-file .env down || true
else
  echo "==> [2/4] Stack n8n no encontrado. Se omite."
fi

echo "==> [3/4] Parando WSO2 API Manager..."
cd "$WSO2_DIR"
docker compose --env-file .env down

echo "==> [4/4] Parando MySQL + Adminer..."
cd "$MYSQL_DIR"
docker compose --env-file .env down

echo "Entorno parado correctamente."