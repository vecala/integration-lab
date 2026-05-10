#!/bin/bash
set -e
NETWORK_NAME="${SHARED_DOCKER_NETWORK:-integration-lab-net}"
if docker network inspect "$NETWORK_NAME" >/dev/null 2>&1; then
  echo "La red $NETWORK_NAME ya existe"
else
  docker network create "$NETWORK_NAME"
  echo "Red creada: $NETWORK_NAME"
fi