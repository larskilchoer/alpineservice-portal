# Testkonzept AlpineService Portal

In diesem Testkonzept wird jede Anforderung aus dem Auftrag mit einem Test überprüft. Jeder Test kann wiederholt werden. Bei jedem Test steht zuerst, was herauskommen soll (Soll). Nach dem Test tragen wir ein, was effektiv herausgekommen ist (Ist). Die Ausgaben der Tests werden im Ordner `evidence` gespeichert.

Die Tests werden auf einer Ubuntu-24.04-VM in VMware Workstation durchgeführt. Auf der VM laufen Docker 29.1.3, Docker Compose 2.40.3 und Docker Buildx 0.30.1. Für die Tests im Browser verwenden wir Firefox in der VM.

Getestet haben wir den Stand mit dem Git-Commit 13a3fb9 vom 12.12.2026. Die meisten Tests prüft das Skript `scripts/testlauf.sh` automatisch. Den Browser (T04), den Re-Deploy (T18) und den neuen Host (T19) prüfen wir von Hand.

Für die Tests mit POST braucht es den API-Token. Der Token wird vor den Tests so in eine Variable geladen:

```bash
TOKEN=$(cat secrets/api_token.txt)
```

| Nr | Testart | Befehl / Aktion | Soll | Ist | OK | Nachweis |
|---|---|---|---|---|---|---|
| T01 | Syntax | `docker compose config -q` | keine Ausgabe, Exit-Code 0 | keine Ausgabe, Exit-Code 0 | ja | evidence/testlauf_2026-12-12_2044.txt |
| T02 | Build | `docker compose build` | beide Images werden ohne Fehler gebaut | beide Images gebaut, Exit-Code 0 | ja | evidence/testlauf_2026-12-12_2044.txt |
| T03 | Start | `docker compose up -d --wait` | alle 3 Services sind healthy | alle 3 Services healthy, Exit-Code 0 | ja | evidence/testlauf_2026-12-12_2044.txt |
| T04 | Funktion | Firefox `http://127.0.0.1:8080` | Seite mit der Ticketliste erscheint | Seite mit 3 Tickets erscheint, Systemstatus "System OK" | ja | evidence/browser_t04_lars_2026-12-12_2049.png |
| T05 | Integration | `curl -i http://127.0.0.1:8080/api/health` | 200, `{"status":"ok","db":"ok"}` | 200, `{"status": "ok", "db": "ok"}` | ja | evidence/testlauf_2026-12-12_2044.txt |
| T06 | Integration | `curl -i http://127.0.0.1:8080/api/tickets` | 200, JSON-Liste mit den Testdaten | 200, JSON-Liste mit den Tickets | ja | evidence/testlauf_2026-12-12_2044.txt |
| T07 | API / Auth | POST `/api/tickets` ohne Token | 401 | 401 | ja | evidence/testlauf_2026-12-12_2044.txt |
| T08 | API / Auth | POST `/api/tickets` mit `Authorization: Bearer $TOKEN` | 201, neues Ticket | 201 | ja | evidence/testlauf_2026-12-12_2044.txt |
| T09 | API / Fehler | POST mit Token, aber ohne `titel` | 400 | 400 | ja | evidence/testlauf_2026-12-12_2044.txt |
| T10 | API / Fehler | `curl -i http://127.0.0.1:8080/api/gibtsnicht` | 404 | 404 | ja | evidence/testlauf_2026-12-12_2044.txt |
| T11 | API / Fehler | `docker compose stop db`, danach `/api/tickets` aufrufen | 503 | 503 | ja | evidence/testlauf_2026-12-12_2044.txt |
| T12 | Persistenz | Ticket anlegen, `docker compose down`, danach `up -d --wait` | das Ticket ist noch vorhanden | das neue Ticket aus T08 ist noch vorhanden | ja | evidence/testlauf_2026-12-12_2044.txt |
| T13 | Backup/Restore | Backup erstellen, in die neue DB `alpineservice_restore` zurückspielen, Anzahl Tickets vergleichen | in beiden DBs gleich viele Tickets | 5 Tickets im Original und 5 in `alpineservice_restore` | ja | evidence/testlauf_2026-12-12_2044.txt |
| T14 | Sicherheit | `docker compose exec web id -u` / `api` / `db` | 101 / 10001 / 70 (nie 0) | 101 / 10001 / 70 | ja | evidence/testlauf_2026-12-12_2044.txt |
| T15 | Sicherheit | `docker compose ps` | nur web hat `127.0.0.1:8080->8080` | web hat `127.0.0.1:8080`, api und db haben keinen Port | ja | evidence/testlauf_2026-12-12_2044.txt |
| T16 | Sicherheit / Netz | `docker compose exec web nslookup db` | schlägt fehl, da web nicht im Netz backend ist | schlägt fehl, Exit-Code 1 | ja | evidence/testlauf_2026-12-12_2044.txt |
| T17 | Monitoring | `docker stats --no-stream` | die Limits 64 MiB / 128 MiB / 512 MiB sind sichtbar | 64 MiB / 128 MiB / 512 MiB | ja | evidence/testlauf_2026-12-12_2044.txt |
| T18 | Re-Deploy | `down -v`, alle Images löschen, `pull`, `up -d --no-build --wait`, danach T03 bis T06 | alles läuft wieder | die laufenden Container haben die Digests aus dem README, alle 3 Services healthy, nur web hat einen Port, Health 200 mit `db` ok, 3 Tickets, Startseite 200 | ja | evidence/redeploy_lars_2026-12-12_2046.txt |
| T19 | Neuer Host | auf einer anderen VM `git clone` und dem README folgen | läuft ohne fremde Hilfe | Loran hat auf seiner VM `vmUbuntu01` den Stand 689c071 neu geklont und nach dem README installiert, alle 3 Services healthy, postgres mit dem Digest aus dem README, nur web hat einen Port, Health 200 mit `db` ok, 3 Tickets | ja | evidence/redeploy-neuer-host_loran_main.txt |
| T20 | Statische Prüfung | `docker build --check ./api` und `docker build --check ./web` | keine Warnungen | keine Warnungen, Exit-Code 0 | ja | evidence/testlauf_2026-12-12_2044.txt |
| T21 | Sicherheit / Secrets | `docker compose exec api test -s /run/secrets/api_token && echo OK` | OK | OK, Exit-Code 0 | ja | evidence/testlauf_2026-12-12_2044.txt |
| T22 | Sicherheit / Secrets | `docker compose exec web test -s /run/secrets/api_token` | schlägt fehl, da web keinen Zugriff auf den Token hat | schlägt fehl, Exit-Code 1 | ja | evidence/testlauf_2026-12-12_2044.txt |
| T23 | Sicherheit / Git | `git ls-files \| grep '^secrets/'` | keine Ausgabe, die Secrets sind nicht im Repo | keine Ausgabe | ja | evidence/testlauf_2026-12-12_2044.txt |

## Gefundene Fehler und Massnahmen

Beim ersten Testlauf am 08.12.2026 gab es 3 FEHLER (evidence/testlauf_2026-12-08_1918.txt). Nach der ersten Korrektur gab es beim zweiten Testlauf noch 1 FEHLER (evidence/testlauf_2026-12-08_1935.txt). Nach der Korrektur von Loran gab es beim dritten Testlauf am 09.12.2026 keinen FEHLER mehr, alle 28 Prüfungen waren OK (evidence/testlauf_2026-12-09_1023.txt). Am 12.12.2026 haben wir alle Tests mit dem Stand fb5823c wiederholt, und alle 28 Prüfungen waren OK (evidence/testlauf_2026-12-12_1958.txt). Danach haben wir zwei Punkte aus der Tabelle unten behoben (Commit 13a3fb9). Im letzten Testlauf mit diesem Stand waren wieder alle 28 Prüfungen OK (evidence/testlauf_2026-12-12_2044.txt). Den Browser und den Re-Deploy haben wir danach nochmals von Hand geprüft. Den neuen Host hat Loran am 13.12.2026 mit dem Stand 689c071 geprüft. Dieser Stand hat den gleichen Code wie 13a3fb9 und enthält zusätzlich nur Doku und Nachweise. Die früheren Nachweise bleiben im Ordner evidence, zum Beispiel der erste Re-Deploy vom 09.12.2026 (evidence/redeploy_lars.txt).

| Datum | Test | Fehler | Massnahme | Status |
|---|---|---|---|---|
| 08.12.2026 | T20 | `docker build --check` brach ab, da auf der VM das Buildx-Plugin fehlte. Ohne Buildx kennt `docker build` die Option `--check` nicht. | Das Paket `docker-buildx` wurde installiert und im README unter Voraussetzungen ergänzt (Commit 3e752e5). | behoben |
| 08.12.2026 | T05 | `/api/health` gibt nur `{"status": "ok"}` zurück, das Feld `db` fehlt. Die Webseite zeigt deshalb "Störung" an. | Loran hat `api/app.py` angepasst, damit die Antwort dem API-Vertrag entspricht (Commit d2a022b, PR #5). Der Retest am 09.12.2026 war OK. | behoben |
| 12.12.2026 | T18 | Der Tag `postgres:17-alpine` zeigt auf Docker Hub inzwischen auf einen anderen Digest als im README. Ein neuer Pull hätte deshalb ein anderes Image geholt. | Beim zweiten Re-Deploy haben wir nur die Images von web und api gelöscht (evidence/redeploy_lars_2026-12-12_2005.txt). Danach haben wir postgres in der `compose.yaml` mit dem Digest festgelegt (Commit 13a3fb9). Beim dritten Re-Deploy haben wir alle drei Images gelöscht, und postgres kam über den Digest wieder mit dem Image aus dem README. | behoben |
| 12.12.2026 | T06, T12, T13 | Das Testskript hat bei T06 nur den Status geprüft und bei T12 immer den gleichen Titel verwendet. Bei T13 hätten zwei leere Ergebnisse als gleich gegolten, und auch bei einem FEHLER endete das Skript mit dem Exit-Code 0. | Das Skript prüft jetzt bei T06 auch den Inhalt, verwendet bei T08 und T12 einen eindeutigen Titel, zählt leere Ergebnisse bei T13 als Fehler und endet bei einem FEHLER mit dem Exit-Code 1 (Commit 13a3fb9). | behoben |
| 12.12.2026 | T19 | Beim ersten Versuch liefen auf der VM noch Container von früher, es war also keine saubere Neuinstallation (evidence/redeploy-neuer-host_loran.txt). Beim zweiten Versuch waren die Container neu, aber Loran hat den älteren Stand a59b803 ohne den Digest von postgres verwendet (evidence/redeploy-neuer-host_loran_neu.txt). | Loran hat T19 mit einem neuen Clone von main und einem eigenen Projektnamen wiederholt. Die Datenbank startete dabei mit einem neuen, leeren Volume. | behoben |
