#!/bin/bash
# Testlauf AlpineService Portal
# Das Skript führt die automatischen Tests aus dem Testkonzept (docs/testkonzept.md)
# nacheinander aus und speichert das Ergebnis im Ordner evidence.
# Die Tests T04 (Browser), T18 (Re-Deploy) und T19 (neuer Host) werden von Hand gemacht.
# Aufruf im Projektordner: bash scripts/testlauf.sh

cd "$(dirname "$0")/.." || exit 1

URL="http://127.0.0.1:8080"
TOKEN=$(cat secrets/api_token.txt)
LOG="evidence/testlauf_$(date +%F_%H%M).txt"
TITEL="Testlauf $(date +%H%M%S)" # eindeutiger Titel für T08 und T12
OK=0
FEHLER=0

# Vergleicht Soll und Ist und zählt das Ergebnis
pruefe() {
  if [ "$2" = "$3" ]; then
    echo "OK      $1 (Soll: ${2:-leer}, Ist: ${3:-leer})"
    OK=$((OK + 1))
  else
    echo "FEHLER  $1 (Soll: ${2:-leer}, Ist: ${3:-leer})"
    FEHLER=$((FEHLER + 1))
  fi
}

# Gibt nur den HTTP-Statuscode einer Anfrage zurück
status() {
  curl -s -o /dev/null -w "%{http_code}" "$@"
}

# Zeigt die Ports, welche ein Container am Host veröffentlicht
hostport() {
  docker inspect --format '{{range $p, $c := .NetworkSettings.Ports}}{{range $c}}{{.HostIp}}:{{.HostPort}} {{end}}{{end}}' "alpineservice-$1-1" | xargs
}

# Zeigt das Speicherlimit eines Containers
limit() {
  docker stats --no-stream --format '{{.MemUsage}}' "alpineservice-$1-1" | awk -F' / ' '{print $2}'
}

{
echo "Testlauf AlpineService Portal"
echo "Datum: $(date '+%d.%m.%Y %H:%M')"
echo "Git-Commit: $(git rev-parse --short HEAD)"
echo

docker compose config -q
pruefe "T01 compose config" 0 $?
docker compose build -q > /dev/null 2>&1
pruefe "T02 Build" 0 $?
docker compose up -d --wait > /dev/null 2>&1
pruefe "T03 Start, alle healthy" 0 $?

pruefe "T05 GET /api/health" 200 "$(status $URL/api/health)"
curl -s $URL/api/health | grep -q '"db": *"ok"'
pruefe "T05 health meldet db ok" 0 $?
pruefe "T06 GET /api/tickets" "200 mit Tickets" "$(status $URL/api/tickets) $(curl -s $URL/api/tickets | grep -q '"titel"' && echo mit Tickets || echo ohne Tickets)"
pruefe "T07 POST ohne Token" 401 "$(status -X POST $URL/api/tickets -H 'Content-Type: application/json' -d '{"titel":"T07"}')"
pruefe "T08 POST mit Token" 201 "$(status -X POST $URL/api/tickets -H 'Content-Type: application/json' -H "Authorization: Bearer $TOKEN" -d "{\"titel\":\"$TITEL\"}")"
pruefe "T09 POST ohne Titel" 400 "$(status -X POST $URL/api/tickets -H 'Content-Type: application/json' -H "Authorization: Bearer $TOKEN" -d '{"beschreibung":"ohne Titel"}')"
pruefe "T10 unbekannter Pfad" 404 "$(status $URL/api/gibtsnicht)"

docker compose stop db > /dev/null 2>&1
pruefe "T11 DB gestoppt" 503 "$(status $URL/api/tickets)"
docker compose start db > /dev/null 2>&1

docker compose down > /dev/null 2>&1
docker compose up -d --wait > /dev/null 2>&1
curl -s $URL/api/tickets | grep -q "\"$TITEL\""
pruefe "T12 neues Ticket nach down und up noch da" 0 $?

BACKUP="backup/backup_$(date +%F_%H%M%S).sql"
docker compose exec -T db pg_dump -U alpine -d alpineservice --clean --if-exists > "$BACKUP"
docker compose exec -T db dropdb -U alpine --if-exists alpineservice_restore > /dev/null 2>&1
docker compose exec -T db createdb -U alpine alpineservice_restore
docker compose exec -T db psql -U alpine -d alpineservice_restore -v ON_ERROR_STOP=1 -q < "$BACKUP" > /dev/null
ORIGINAL=$(docker compose exec -T db psql -U alpine -d alpineservice -t -A -c "SELECT count(*) FROM tickets;")
RESTORE=$(docker compose exec -T db psql -U alpine -d alpineservice_restore -t -A -c "SELECT count(*) FROM tickets;")
docker compose exec -T db dropdb -U alpine alpineservice_restore
pruefe "T13 Restore, gleich viele Tickets" "${ORIGINAL:-Original fehlt}" "${RESTORE:-Restore fehlt}"

pruefe "T14 User web" 101 "$(docker compose exec -T web id -u)"
pruefe "T14 User api" 10001 "$(docker compose exec -T api id -u)"
pruefe "T14 User db" 70 "$(docker compose exec -T db id -u)"
pruefe "T15 Port web" "127.0.0.1:8080" "$(hostport web)"
pruefe "T15 Port api" "" "$(hostport api)"
pruefe "T15 Port db" "" "$(hostport db)"
docker compose exec -T web nslookup db > /dev/null 2>&1
pruefe "T16 web findet db nicht" 1 $?
pruefe "T17 Limit web" 64MiB "$(limit web)"
pruefe "T17 Limit api" 128MiB "$(limit api)"
pruefe "T17 Limit db" 512MiB "$(limit db)"
docker build --check ./api > /dev/null 2>&1
pruefe "T20 Prüfung Dockerfile api" 0 $?
docker build --check ./web > /dev/null 2>&1
pruefe "T20 Prüfung Dockerfile web" 0 $?
docker compose exec -T api test -s /run/secrets/api_token
pruefe "T21 api hat den Token" 0 $?
docker compose exec -T web test -s /run/secrets/api_token
pruefe "T22 web hat keinen Token" 1 $?
pruefe "T23 keine Secrets im Git" "" "$(git ls-files secrets/)"

echo
echo "Ergebnis: $OK OK, $FEHLER FEHLER"
} 2>&1 | tee "$LOG"

echo "Gespeichert in $LOG"

# Exit-Code 1, wenn eine Prüfung fehlgeschlagen ist
grep -q ", 0 FEHLER$" "$LOG"
