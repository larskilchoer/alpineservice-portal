# Testkonzept AlpineService Portal

In diesem Testkonzept wird jede Anforderung aus dem Auftrag mit einem Test überprüft. Jeder Test kann wiederholt werden. Bei jedem Test steht zuerst, was herauskommen soll (Soll). Nach dem Test tragen wir ein, was effektiv herausgekommen ist (Ist). Die Ausgaben der Tests werden im Ordner `evidence` gespeichert.

Die Tests werden auf einer Ubuntu-24.04-VM in VMware Workstation durchgeführt. Auf der VM laufen Docker 29.1.3 und Docker Compose 2.40.3. Für die Tests im Browser verwenden wir Firefox in der VM.

Getesteter Stand: Git-Commit (folgt), Datum (folgt)

Für die Tests mit POST braucht es den API-Token. Der Token wird vor den Tests so in eine Variable geladen:

```bash
TOKEN=$(cat secrets/api_token.txt)
```

| Nr | Testart | Befehl / Aktion | Soll | Ist | OK | Nachweis |
|---|---|---|---|---|---|---|
| T01 | Syntax | `docker compose config -q` | keine Ausgabe, Exit-Code 0 | | | evidence/compose-config_lars.txt |
| T02 | Build | `docker compose build` | beide Images werden ohne Fehler gebaut | | | |
| T03 | Start | `docker compose up -d --wait` | alle 3 Services sind healthy | | | |
| T04 | Funktion | Firefox `http://127.0.0.1:8080` | Seite mit der Ticketliste erscheint | | | |
| T05 | Integration | `curl -i http://127.0.0.1:8080/api/health` | 200, `{"status":"ok","db":"ok"}` | | | |
| T06 | Integration | `curl -i http://127.0.0.1:8080/api/tickets` | 200, JSON-Liste mit den Testdaten | | | |
| T07 | API / Auth | POST `/api/tickets` ohne Token | 401 | | | |
| T08 | API / Auth | POST `/api/tickets` mit `Authorization: Bearer $TOKEN` | 201, neues Ticket | | | |
| T09 | API / Fehler | POST mit Token, aber ohne `titel` | 400 | | | |
| T10 | API / Fehler | `curl -i http://127.0.0.1:8080/api/gibtsnicht` | 404 | | | |
| T11 | API / Fehler | `docker compose stop db`, danach `/api/tickets` aufrufen | 503 | | | |
| T12 | Persistenz | Ticket anlegen, `docker compose down`, danach `up -d --wait` | das Ticket ist noch vorhanden | | | |
| T13 | Backup/Restore | Backup erstellen, in die neue DB `alpineservice_restore` zurückspielen, Anzahl Tickets vergleichen | in beiden DBs gleich viele Tickets | | | |
| T14 | Sicherheit | `docker compose exec web id -u` / `api` / `db` | 101 / 10001 / 70 (nie 0) | | | |
| T15 | Sicherheit | `docker compose ps` | nur web hat `127.0.0.1:8080->8080` | | | |
| T16 | Sicherheit / Netz | `docker compose exec web nslookup db` | schlägt fehl, da web nicht im Netz backend ist | | | |
| T17 | Monitoring | `docker stats --no-stream` | die Limits 64 MiB / 128 MiB / 512 MiB sind sichtbar | | | |
| T18 | Re-Deploy | `down -v`, Images löschen, `pull`, `up -d --no-build --wait`, danach T03 bis T06 | alles läuft wieder | | | evidence/redeploy_lars.txt |
| T19 | Neuer Host | auf einer anderen VM `git clone` und dem README folgen | läuft ohne fremde Hilfe | | | evidence/redeploy-neuer-host_loran.txt |
| T20 | Statische Prüfung | `docker build --check ./api` und `docker build --check ./web` | keine Warnungen | | | |
| T21 | Sicherheit / Secrets | `docker compose exec api test -s /run/secrets/api_token && echo OK` | OK | | | |
| T22 | Sicherheit / Secrets | `docker compose exec web test -s /run/secrets/api_token` | schlägt fehl, da web keinen Zugriff auf den Token hat | | | |
| T23 | Sicherheit / Git | `git ls-files \| grep '^secrets/'` | keine Ausgabe, die Secrets sind nicht im Repo | | | |

Die weiteren Testfälle von Loran (API), Gian (Persistenz) und Ege (Sicherheit) werden noch ergänzt.
