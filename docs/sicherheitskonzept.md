# Sicherheitskonzept AlpineService Portal

Dieses Konzept hat Ege (Yasar Ege Ceri) erstellt. Er war im Projekt für den Webserver und die Sicherheit verantwortlich.

## 1. Ziel

Nur der Webserver ist über einen Port am Host erreichbar. Er läuft mit nginx und leitet die Anfragen als Reverse Proxy an die API weiter. Die API und die Datenbank sind nur intern erreichbar. Alle Container sollen möglichst wenig Rechte haben.

## 2. Risiken und Massnahmen

| Risiko | Massnahme | Wo umgesetzt | Nachweis |
|---|---|---|---|
| Unsichere Images | Wir verwenden offizielle Images mit festen Versionen. postgres ist zusätzlich mit dem Digest festgelegt. Alle Images prüfen wir mit Trivy. | Dockerfiles, compose.yaml | Trivy, Digests im README |
| Root im Container | web läuft mit uid 101, api mit uid 10001 und db mit uid 70. | Dockerfiles, compose.yaml | T14 |
| Zu viele Rechte | Alle Container haben `cap_drop: [ALL]` und `no-new-privileges`. | compose.yaml | docker inspect |
| Dateien im Container verändern | web und api sind schreibgeschützt. Für temporäre Dateien gibt es ein tmpfs unter /tmp. | compose.yaml | Schreibtest |
| Offene Ports | Nur web ist über 127.0.0.1:8080 erreichbar. | compose.yaml | T15 |
| Zugriff auf die Datenbank | Die Datenbank liegt im internen Netz backend und hat keinen Port am Host. | compose.yaml | T16 |
| Passwörter im Git | Das Passwort und der Token sind Docker Secrets. Der Ordner secrets/ steht in der .gitignore. | compose.yaml, .gitignore | T21, T22, T23 |
| Tickets ohne Berechtigung erstellen | Für POST braucht es einen gültigen Bearer-Token. | api/app.py | T07, T08 |
| SQL-Injection | Die API verwendet beim Erstellen von Tickets parametrisierte SQL-Abfragen. | api/app.py | Codeprüfung |
| XSS und Clickjacking | Die Webseite fügt Texte mit textContent ein, und nginx sendet Security-Header. | web/html/index.html, web/nginx.conf | Browser, curl -I |
| Zu hoher Ressourcenverbrauch | Wir begrenzen CPU, RAM und Prozesse. nginx nimmt pro Anfrage höchstens 16 KB an. | compose.yaml, web/nginx.conf | T17, docker inspect |

## 3. Images

Für web verwenden wir das Basisimage `ghcr.io/nginx/nginx-unprivileged:1.30.4-alpine`. Damit läuft nginx ohne root. Das Basisimage der API ist `python:3.13-slim`. Die Dateien `.dockerignore` schliessen unnötige Dateien vom Build aus. Die Datenbank verwendet das offizielle Image `postgres:17-alpine`. In der `compose.yaml` ist es zusätzlich mit dem Digest festgelegt, da der Tag `17-alpine` auf Docker Hub später auf ein neueres Image zeigen kann.

Die Digests, welche für die Abgabe gelten, stehen im README in Abschnitt 5. Ege hat die Images für seine Tests am 09.12.2026 auf seiner eigenen VM gebaut und geholt. Die Digests auf seiner VM stehen in `evidence/sicherheit_ege.txt`. Sie sind nicht die gleichen wie im README, da Ege die Images selbst gebaut und zu einem anderen Zeitpunkt geholt hat.

## 4. Sicherheitstests

Die ersten Tests hat Ege am 05.12. und 06.12.2026 gemacht. Am 09.12.2026 hat er die Tests mit dem ganzen Stack auf seiner VM wiederholt. Die Tests T14 bis T16 und T20 bis T23 stehen im Testkonzept. Ege hat sie auch auf seiner VM durchgeführt (T20 nur für web), und alle waren OK. Zusätzlich hat er diese Tests gemacht:

| Test | Befehl | Soll | Ist | OK |
|---|---|---|---|---|
| Security-Header | `curl -I http://127.0.0.1:8080/` | alle 4 Header vorhanden | alle vorhanden | ja |
| nginx-Version versteckt | `curl -I http://127.0.0.1:8080/` | keine Versionsnummer | `Server: nginx` | ja |
| Schreibschutz web | `docker compose exec web touch /etc/test` | Read-only file system | Read-only file system | ja |
| Rechte web | `docker inspect alpineservice-web-1` | ALL, no-new-privileges | ALL, true | ja |
| Rechte api | `docker inspect alpineservice-api-1` | ALL, no-new-privileges | ALL, true | ja |
| Datenbank von web aus | `docker compose exec web wget -qO- http://db:5432` | schlägt fehl | bad address | ja |
| Rechte der Secrets | `ls -ld secrets; ls -l secrets` | Ordner 700, Dateien 644 | Ordner 700, Dateien 644 | ja |

Am 09.12.2026 waren alle drei Container healthy, und `/api/health` gab den Status 200 zurück. Auf der Webseite stand "System OK". Ege hat im Firefox das Ticket "Web-Test Ege" erstellt, welches mit der ID 4 in der Liste erschien. Ohne gültigen Token konnte er kein Ticket erstellen. Der Screenshot liegt in `evidence/web_ege.png` und die Ausgaben in `evidence/sicherheit_ege.txt`.

## 5. Trivy

Ege hat alle drei Images mit Trivy 0.69.3 geprüft. Dazu hat er die Images zuerst als TAR-Dateien gespeichert. Den Docker-Socket hat er nicht verwendet, da Trivy sonst zu viele Rechte auf dem Host hätte.

| Image | Datum | HIGH | CRITICAL | Total |
|---|---|---|---|---|
| alpineservice-web:1.0.0 | 09.12.2026 | 35 | 6 | 41 |
| alpineservice-api:1.0.0 | 09.12.2026 | 61 | 0 | 61 |
| postgres:17-alpine | 06.12.2026 | 39 | 1 | 40 |
| Total | | 135 | 7 | 142 |

Bei api und db hat Ege die Teilergebnisse zusammengezählt. Es kann sein, dass dieselbe Lücke in mehreren Images vorkommt. Die Ausgaben stehen in `evidence/trivy-web_ege.txt`, `evidence/trivy-api_ege.txt` und `evidence/trivy-db_ege.txt`.

Bei web und db hat Trivy kritische Lücken gefunden. Diese haben die höchste Priorität. Bei der api gab es keine kritischen Lücken, aber 61 mit der Stufe HIGH. Die Container laufen ohne root und mit möglichst wenig Rechten. Das senkt das Risiko, behebt die Lücken aber nicht. Als nächster Schritt müsste man prüfen, welche Pakete aktualisiert werden können und ob die Lücken unsere Anwendung betreffen. Danach müsste man die Images nochmals scannen.

## 6. Restrisiken

Das Portal hat kein HTTPS, da es nur lokal in der VM läuft. Für neue Tickets gibt es einen gemeinsamen Token und keine Benutzerkonten. Die Lücken aus dem Trivy-Scan sind noch nicht behoben.

Die API verbindet sich mit dem Datenbankbenutzer `alpine`. Diesen Benutzer erstellt das postgres-Image beim ersten Start mit allen Rechten. Besser wäre ein eigener Benutzer für die API, welcher nur Tickets lesen und erstellen darf. Das haben wir aus Zeitgründen nicht mehr umgesetzt.
