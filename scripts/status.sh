#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Integration Lab - status.sh
# ------------------------------------------------------------
# Muestra el estado de todos los stacks del laboratorio:
# - MySQL + Adminer
# - WSO2 API Manager
# - n8n
# - Prism mock server
# ============================================================

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

MYSQL_DIR="$ROOT_DIR/infra/mysql"
WSO2_DIR="$ROOT_DIR/infra/wso2-apim"
N8N_DIR="$ROOT_DIR/infra/n8n"
MOCK_DIR="$ROOT_DIR/infra/mock-server"

echo "== STACK MYSQL + ADMINER =="
cd "$MYSQL_DIR"
docker compose --env-file .env ps

echo ""
echo "== STACK WSO2 APIM =="
cd "$WSO2_DIR"
docker compose --env-file .env ps

if [[ -d "$N8N_DIR" ]]; then
  echo ""
  echo "== STACK N8N =="
  cd "$N8N_DIR"
  docker compose --env-file .env ps
fi

if [[ -d "$MOCK_DIR" ]]; then
  echo ""
  echo "== STACK PRISM MOCK SERVER =="
  cd "$MOCK_DIR"
  docker compose --env-file .env ps
fi