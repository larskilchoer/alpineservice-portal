#!/bin/bash

# AlpineService Portal - Monitoring
# Modul 169 - LB03
# Autor: Nar Ahmad Rahimi

cd "$(dirname "$0")/.." || exit 1

echo "=== AlpineService Portal - Monitoring ==="
date

echo
echo "=== Containerstatus ==="
docker compose ps -a

echo
echo "=== Ressourcennutzung ==="
docker compose stats --no-stream

echo
echo "=== Letzte Logmeldungen ==="
docker compose logs --tail=20

echo
echo "=== API-Healthcheck ==="

if curl -fsS --max-time 5 http://127.0.0.1:8080/api/health; then
    echo
    echo "API erreichbar"
else
    echo
    echo "FEHLER: API nicht erreichbar"
    exit 1
fi

echo "=== Monitoring abgeschlossen ==="
