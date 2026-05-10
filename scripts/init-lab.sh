#!/usr/bin/env bash
#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Integration Lab - init-lab.sh
# ------------------------------------------------------------
# Inicializa el laboratorio completo:
# 1) Crea la red Docker compartida si no existe
# 2) Valida y levanta MySQL + Adminer
# 3) Espera a que MySQL esté healthy
# 4) Importa esquemas WSO2 si aún no existen
# 5) Valida y levanta WSO2 API Manager
# 6) Valida y levanta n8n
# 7) Valida y levanta Prism mock server
# ============================================================

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

MYSQL_DIR="$ROOT_DIR/infra/mysql"
WSO2_DIR="$ROOT_DIR/infra/wso2-apim"
N8N_DIR="$ROOT_DIR/infra/n8n"
MOCK_DIR="$ROOT_DIR/infra/mock-server"

NETWORK_NAME="integration-lab-net"
MYSQL_CONTAINER="ilab-mysql"

MYSQL_ENV_FILE="$MYSQL_DIR/.env"
MYSQL_ROOT_PASSWORD="$(grep '^MYSQL_ROOT_PASSWORD=' "$MYSQL_ENV_FILE" | cut -d'=' -f2- || true)"

if [[ -z "${MYSQL_ROOT_PASSWORD:-}" ]]; then
  echo "ERROR: no se ha encontrado MYSQL_ROOT_PASSWORD en $MYSQL_ENV_FILE"
  exit 1
fi

echo "==> [1/10] Creando red compartida si no existe..."
docker network inspect "$NETWORK_NAME" >/dev/null 2>&1 || docker network create "$NETWORK_NAME"

echo "==> [2/10] Validando stack MySQL + Adminer..."
cd "$MYSQL_DIR"
docker compose --env-file .env config >/dev/null

echo "==> [3/10] Levantando MySQL + Adminer..."
docker compose --env-file .env up -d

echo "==> [4/10] Esperando a que MySQL esté healthy..."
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

echo "==> [5/10] Comprobando si los esquemas WSO2 ya existen..."
APIM_TABLE_EXISTS="$(docker exec "$MYSQL_CONTAINER" mysql -uroot -p"$MYSQL_ROOT_PASSWORD" -Nse "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='apim_db';" || echo "0")"

if [[ "${APIM_TABLE_EXISTS:-0}" == "0" ]]; then
  echo "No hay tablas en apim_db. Intentando importar scripts SQL de WSO2..."

  if [[ -f "$WSO2_DIR/dbscripts/apim_db.sql" ]]; then
    docker exec -i "$MYSQL_CONTAINER" mysql -uroot -p"$MYSQL_ROOT_PASSWORD" apim_db < "$WSO2_DIR/dbscripts/apim_db.sql"
    echo "Importado: apim_db.sql"
  else
    echo "WARN: falta $WSO2_DIR/dbscripts/apim_db.sql"
  fi

  if [[ -f "$WSO2_DIR/dbscripts/apim_shared_db.sql" ]]; then
    docker exec -i "$MYSQL_CONTAINER" mysql -uroot -p"$MYSQL_ROOT_PASSWORD" apim_shared_db < "$WSO2_DIR/dbscripts/apim_shared_db.sql"
    echo "Importado: apim_shared_db.sql"
  elif [[ -f "$WSO2_DIR/dbscripts/mysql.sql" ]]; then
    docker exec -i "$MYSQL_CONTAINER" mysql -uroot -p"$MYSQL_ROOT_PASSWORD" apim_shared_db < "$WSO2_DIR/dbscripts/mysql.sql"
    echo "Importado: mysql.sql sobre apim_shared_db"
  else
    echo "WARN: falta $WSO2_DIR/dbscripts/apim_shared_db.sql y también $WSO2_DIR/dbscripts/mysql.sql"
  fi
else
  echo "Los esquemas de WSO2 ya parecen cargados. No se reimportan."
fi

echo "==> [6/10] Validando stack WSO2 API Manager..."
cd "$WSO2_DIR"
docker compose --env-file .env config >/dev/null

echo "==> [7/10] Levantando WSO2 API Manager..."
docker compose --env-file .env up -d

if [[ -d "$N8N_DIR" ]]; then
  echo "==> [8/10] Validando stack n8n..."
  cd "$N8N_DIR"
  docker compose --env-file .env config >/dev/null

  echo "==> [9/10] Levantando n8n..."
  docker compose --env-file .env up -d
else
  echo "==> [8/10] Stack n8n no encontrado. Se omite."
fi

if [[ -d "$MOCK_DIR" ]]; then
  echo "==> [10/10] Validando y levantando Prism mock server..."
  cd "$MOCK_DIR"
  docker compose --env-file .env config >/dev/null
  docker compose --env-file .env up -d
else
  echo "==> [10/10] Stack mock-server no encontrado. Se omite."
fi

echo ""
echo "Entorno inicializado correctamente."
echo "- MySQL: localhost:3306"
echo "- Adminer: http://localhost:8080"
echo "- WSO2 Publisher/DevPortal: https://localhost:9443"
echo "- Gateway: https://localhost:8243"
echo "- n8n: http://localhost:5678"
echo "- Prism mock server: http://localhost:4010"