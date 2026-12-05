# Testkonzept – AlpineService Portal

Ziel: Jede Anforderung aus dem Auftrag ist mit einem wiederholbaren Test belegt.
Vor jedem Test steht das erwartete Ergebnis (Soll). Ausgaben liegen in `evidence/`.

Testumgebung: Ubuntu 24.04 VM (VMware), Docker 29.1.3, Compose 2.40.3, Firefox in der VM.
Getesteter Stand: Git-Commit *(folgt)*, Datum *(folgt)*.

Vorbereitung für API-Tests:

```bash
TOKEN=$(cat secrets/api_token.txt)
```

| Nr | Testart | Befehl / Aktion | Soll | Ist | OK | Nachweis |
|---|---|---|---|---|---|---|
| T01 | Syntax | `docker compose config -q` | keine Ausgabe, Exit-Code 0 | | | evidence/compose-config_lars.txt |
| T02 | Build | `docker compose build` | beide Images gebaut, keine Fehler | | | |
| T03 | Start | `docker compose up -d --wait` | alle 3 Services `healthy` | | | |
| T04 | Funktion | Firefox `http://127.0.0.1:8080` | Seite mit Ticketliste | | | |
| T05 | Integration | `curl -i http://127.0.0.1:8080/api/health` | 200, `{"status":"ok","db":"ok"}` | | | |
| T06 | Integration | `curl -i http://127.0.0.1:8080/api/tickets` | 200, JSON-Liste mit Testdaten | | | |
| T07 | API / Auth | POST `/api/tickets` ohne Token | 401 | | | |
| T08 | API / Auth | POST `/api/tickets` mit `Authorization: Bearer $TOKEN` | 201, neues Ticket | | | |
| T09 | API / Fehler | POST mit Token ohne `titel` | 400 | | | |
| T10 | API / Fehler | `curl -i http://127.0.0.1:8080/api/gibtsnicht` | 404 | | | |
| T11 | API / Fehler | `docker compose stop db`, dann `/api/tickets` | 503 | | | |
| T12 | Persistenz | Ticket anlegen, `docker compose down`, `up -d --wait` | Ticket noch vorhanden | | | |
| T13 | Backup/Restore | Backup, Ticket löschen, Restore | Ticket wieder vorhanden | | | |
| T14 | Sicherheit | `docker compose exec web id -u` / `api` / `db` | 101 / 10001 / 70 (nie 0) | | | |
| T15 | Sicherheit | `docker compose ps` | nur web hat `127.0.0.1:8080->8080` | | | |
| T16 | Sicherheit | `docker compose exec web wget -qO- http://db:5432` | schlägt fehl (db nicht erreichbar) | | | |
| T17 | Monitoring | `docker stats --no-stream` | Limits 64 MiB / 128 MiB / 512 MiB sichtbar | | | |
| T18 | Re-Deploy | `down -v`, Images löschen, `pull`, `up -d --no-build --wait`, T03–T06 | alles wieder grün | | | evidence/redeploy_lars.txt |
| T19 | Neuer Host | andere VM: `git clone` + README befolgen | läuft ohne Hilfe | | | evidence/redeploy-neuer-host_loran.txt |

Weitere Testfälle von Loran (API), Gian (Persistenz) und Ege (Sicherheit) werden ergänzt.
