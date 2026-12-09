
# Sicherheitskonzept - AlpineService Portal

Yasar Ege Ceri
Modul 169 - Web und Sicherheit

## 1. Ziel

Bei unserem Projekt ist nur der Web-Container über einen
Host-Port erreichbar. Dafür verwenden wir NGINX als Reverse
Proxy. Die API und die DB sind nur intern erreichbar.
Die Container sollen möglichst wenig Rechte haben.

## 2. Risiken und Massnahmen

| Risiko | Massnahme | Wo umgesetzt | Nachweis/Test |
|---|---|---|---|
| Unsichere Images | Wir verwenden Hersteller-Images mit festen Tags und prüfen sie mit Trivy. | Dockerfiles | Trivy, Image-Digest |
| Root im Container | Web verwendet UID 101, API 10001 und DB 70. | Dockerfiles, compose.yaml | T14 |
| Zu viele Rechte | Wir verwenden cap_drop ALL und no-new-privileges. | compose.yaml | docker inspect |
| Dateien im Container verändern | Web und API sind schreibgeschützt. Für temporäre Dateien gibt es tmpfs unter /tmp. | compose.yaml | Schreibtest |
| Offene Ports | Nur Web ist über 127.0.0.1:8080 erreichbar. | compose.yaml | T15 |
| Zugriff auf die DB | Die DB liegt im backend-Netz und hat keinen Host-Port. | compose.yaml | T16 |
| Passwörter im Git | Wir verwenden Docker Secrets und ignorieren secrets/ in Git. | compose.yaml, .gitignore | T21, T22, T23 |
| Tickets ohne Token erstellen | Für POST braucht man einen gültigen Bearer-Token. | API | HTTP 401 |
| SQL-Injection | Die API verwendet beim Erstellen von Tickets parametrisierte SQL-Abfragen. | api/app.py | Codeprüfung |
| XSS / Clickjacking | Ich verwende textContent und Security-Header. | index.html, nginx.conf | Browser, curl -I |
| Zu hoher Ressourcenverbrauch | Wir begrenzen CPU, RAM und Prozesse. NGINX erlaubt maximal 16 KB pro Anfragekörper. | compose.yaml, nginx.conf | docker inspect |

## 3. Docker-Images

Für Web verwende ich dieses Basisimage:

ghcr.io/nginx/nginx-unprivileged:1.30.4-alpine

Das Basisimage der API ist python:3.13-slim.
Der separate Digest des Python-Basisimages ist lokal nicht verfuegbar.
NGINX läuft ohne Root-Rechte. Mit der .dockerignore
schliesse ich unnötige Dateien vom Build aus.

### Image-Digests

| Image | Digest |
|---|---|
| NGINX Basisimage (05.12.) | sha256:adf5042a17f4ecdd200c595fa9ffd1be37efb18f89a830bd1a00e4ab4d59d42c |
| PostgreSQL | sha256:f9cf3e1f0066f0eb0c48707d864f0ac5941e9ff454a072077d97a4d278d07d73 |
| Web-Image (09.12.) | sha256:8518f59ab9fd780a4fc00d239c6ffe790bf2da0fdf12f5b5209ae1fce55d169c |
| API-Image (09.12.) | sha256:f9ebe7dab5c998c255a48a7a5f3a4e59e46554db6bb32d732a6e98d35dc39303 |

Ich habe die Digests mit docker image inspect ausgelesen.
Die Ausgaben stehen in evidence/sicherheit_ege.txt.
Web und API wurden am 09.12. nochmals neu gebaut.

## 4. Sicherheitstests

Die ersten Tests habe ich am 05.12. und 06.12.2026 gemacht.
Am 09.12.2026 habe ich die Tests mit dem ganzen Stack
auf meiner Ubuntu-VM durchgeführt.

| Test | Befehl | Soll | Ist | OK |
|---|---|---|---|---|
| T14 Web | docker compose exec web id -u | 101 | 101 | Ja |
| T14 API | docker compose exec api id -u | 10001 | 10001 | Ja |
| T14 DB | docker compose exec db id -u | 70 | 70 | Ja |
| T15 | docker compose ps | Nur Web mit Host-Port | 127.0.0.1:8080 | Ja |
| T16 | docker compose exec web nslookup db | Schlägt fehl | NXDOMAIN | Ja |
| T20 Web | docker build --check ./web | Keine Warnungen | No warnings found | Ja |
| T21 | docker compose exec api test -s /run/secrets/api_token && echo OK | OK | OK | Ja |
| T22 | docker compose exec web test -s /run/secrets/api_token ; echo $? | 1 | 1 | Ja |
| T23 | git ls-files \| grep '^secrets/' | Keine Ausgabe | Keine Dateien, Exit-Code 1 | Ja |
| HTTP-Header | curl -I http://127.0.0.1:8080/ | Alle 4 Header vorhanden | Alle vorhanden | Ja |
| NGINX-Version | curl -I http://127.0.0.1:8080/ | Keine Versionsnummer | Server: nginx | Ja |
| Schreibschutz Web | docker compose exec web touch /etc/test | Read-only file system | Read-only file system | Ja |
| Container-Rechte Web | docker inspect alpineservice-web-1 | ALL, no-new-privileges | ALL, true | Ja |
| Container-Rechte API | docker inspect alpineservice-api-1 | ALL, no-new-privileges | ALL, true | Ja |
| DB-Zugriff | docker compose exec web wget -qO- http://db:5432 | Schlägt fehl | Bad address | Ja |
| Token | POST ohne Token | HTTP 401 | HTTP 401 | Ja |
| Secret-Rechte | ls -ld secrets; ls -l secrets | Ordner 700, Dateien 644 | Ordner 700, Dateien 644 | Ja |

Die Ausgaben stehen in evidence/sicherheit_ege.txt.

Am 09.12. waren alle drei Container healthy.
Die API gibt bei /api/health den Status 200 zurück.
Auf der Webseite steht System OK.

Ich habe über Firefox das Ticket Web-Test Ege erstellt.
Das Ticket wurde mit der ID 4 in der Liste angezeigt.
Ohne gültigen Token konnte ich kein Ticket erstellen.

Screenshot: evidence/web_ege.png

## 5. Trivy

Ich habe alle drei Images mit Trivy 0.69.3 geprüft.
Dazu habe ich die Images zuerst als TAR-Dateien gespeichert.

Den Docker-Socket verwende ich nicht, weil Trivy sonst
zu viele Rechte auf dem Host hätte.

### Ergebnisse

| Image | Datum | HIGH | CRITICAL | Total |
|---|---|---|---|---|
| alpineservice-web:1.0.0 | 09.12.2026 | 35 | 6 | 41 |
| alpineservice-api:1.0.0 | 09.12.2026 | 61 | 0 | 61 |
| postgres:17-alpine | 06.12.2026 | 39 | 1 | 40 |
| Total | | 135 | 7 | 142 |

Bei API und DB habe ich die Teilergebnisse zusammengezählt.
Es kann sein, dass dieselbe Sicherheitslücke in mehreren
Images vorkommt.

### Bewertung

Bei Web und DB wurden kritische Sicherheitslücken gefunden.
Diese haben für mich die höchste Priorität.
Bei der API wurden keine kritischen, aber 61 HIGH-Funde
gemeldet.

Als Massnahme müssen wir prüfen, welche Pakete aktualisiert
werden können und ob die Sicherheitslücken unsere Anwendung
betreffen. Danach müssen die Images erneut gescannt werden.

Die Container laufen ohne Root-Rechte und mit möglichst
wenig Berechtigungen. Das reduziert das Risiko, behebt
aber nicht die gefundenen Sicherheitslücken.

Die Image-Versionen ändere ich nicht ohne Absprache mit Lars.

Nachweise:
- evidence/trivy-web_ege.txt
- evidence/trivy-api_ege.txt
- evidence/trivy-db_ege.txt

## 6. Restrisiken

Wir haben kein HTTPS, weil unser Portal nur lokal läuft.
Für neue Tickets verwenden wir einen gemeinsamen Token.
Die gefundenen Sicherheitslücken sind noch nicht behoben.
Die Entscheidung über Updates bespreche ich mit Lars.
