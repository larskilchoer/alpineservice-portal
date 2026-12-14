# Störungsprotokoll

Dieses Protokoll hat Rahimi vorbereitet. Es zeigt, wie wir bei einer Störung vorgehen. Die allgemeinen Schritte für das Troubleshooting stehen im README in Abschnitt 10.

Laut der Rückmeldung der Lehrperson vom 14.12.2026 ist keine eigene Störung nötig. Die geplante Probestörung vom 13.12.2026 fand nicht statt. Dieses Protokoll ist eine Vorlage, welche wir bei einer Störung im Betrieb ausfüllen. Bis dahin bleiben die Felder mit (folgt) leer.

## 1. Fehlerbild

Was sieht man, und seit wann? (folgt)

## 2. Vermutungen und Prüfung

Zuerst prüfen wir den Status, die Logs, die Auslastung, die Konfiguration und die Netze:

```bash
docker compose ps -a
docker compose logs --tail=50 web api db
docker stats --no-stream
docker compose config -q
docker network inspect alpineservice_frontend alpineservice_backend --format '{{.Name}}: {{range .Containers}}{{.Name}} {{end}}'
curl -i http://127.0.0.1:8080/api/health
```

| Nr | Vermutung | Prüfung (Befehl) | Ergebnis | Bestätigt |
|---|---|---|---|---|
| 1 | (folgt) | (folgt) | (folgt) | (folgt) |
| 2 | (folgt) | (folgt) | (folgt) | (folgt) |
| 3 | (folgt) | (folgt) | (folgt) | (folgt) |

Die wichtigsten Ausgaben speichern wir im Ordner `evidence`.

## 3. Ursache

(folgt)

## 4. Behebung

Was wir geändert haben und mit welchem Befehl: (folgt)

## 5. Retest

```bash
docker compose up -d --wait
docker compose ps
curl -i http://127.0.0.1:8080/api/health
./scripts/monitor.sh
bash scripts/testlauf.sh
```

| Prüfung | Soll | Ist |
|---|---|---|
| Alle Services | healthy | (folgt) |
| API Health | HTTP 200, db ok | (folgt) |
| Tickets noch vorhanden | ja | (folgt) |
| Testlauf | 28 OK, 0 FEHLER | (folgt) |

## 6. Angaben

| Angabe | Wert |
|---|---|
| Datum und Uhrzeit | (folgt) |
| Fehler eingebaut von | (folgt) |
| Fehler gesucht von | (folgt) |
| Dauer bis zur Behebung | (folgt) |
| Git-Commit | (folgt) |
| Nachweis | (folgt) |
