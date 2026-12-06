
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
| Unsichere Images | Wir verwenden Hersteller-Images mit festen Tags und prüfen sie mit Trivy. Die Digests werden notiert. | Dockerfiles | Trivy, Image-Digest |
| Root im Container | Web verwendet UID 101, API 10001 und DB 70. | Dockerfiles, compose.yaml | T14 |
| Zu viele Rechte | Wir verwenden cap_drop ALL und no-new-privileges. | compose.yaml | docker inspect |
| Dateien im Container verändern | Web und API sind schreibgeschützt. Für temporäre Dateien gibt es tmpfs unter /tmp. | compose.yaml | Schreibtest |
| Offene Ports | Nur Web ist über 127.0.0.1:8080 erreichbar. | compose.yaml | T15 |
| Zugriff auf die DB | Die DB liegt im internen backend-Netz und hat keinen Host-Port. | compose.yaml | T16 |
| Passwörter im Code oder Git | Wir verwenden Docker Secrets und ignorieren secrets/ in Git. | compose.yaml, .gitignore | T21, T22, T23 |
| Tickets ohne Token erstellen | Für POST braucht man einen gültigen Bearer-Token. | API | HTTP 401 |
| SQL-Injection | Loran soll parametrisierte SQL-Abfragen verwenden. | api/app.py | Codeprüfung |
| XSS / Clickjacking | Ich verwende textContent und Security-Header. | index.html, nginx.conf | Browser, curl -I |
| Zu hoher Ressourcenverbrauch | Wir begrenzen CPU, RAM und Prozesse. NGINX erlaubt maximal 16 KB pro Anfragekörper. | compose.yaml, nginx.conf | docker inspect |

## 3. Docker-Images

Für Web verwende ich dieses Basisimage:

ghcr.io/nginx/nginx-unprivileged:1.30.4-alpine

NGINX läuft damit ohne Root-Rechte.
Die .dockerignore schliesst unnötige Dateien vom Build aus.

### Image-Digests

| Image | Digest |
|---|---|
| NGINX | sha256:adf5042a17f4ecdd200c595fa9ffd1be37efb18f89a830bd1a00e4ab4d59d42c |
| PostgreSQL | sha256:f9cf3e1f0066f0eb0c48707d864f0ac5941e9ff454a072077d97a4d278d07d73 |
| Eigenes Web-Image (lokaler Build) | sha256:cf5519f4f4f0f2ab6f93f719043c4dd8cdfb17adf108db5245204523d8717181 |
| Python / API | Offen |

Ich habe die Digests mit docker image inspect ausgelesen.
Die Ausgabe ist in evidence/sicherheit_ege.txt gespeichert.

## 4. Sicherheitstests

Die Tests habe ich am 05.12. und 06.12.2026 auf meiner
Ubuntu-VM durchgeführt.

Bis jetzt läuft bei mir nur der Web-Container.
Die Tests mit API und DB folgen noch.

| Test | Befehl | Soll | Ist | OK |
|---|---|---|---|---|
| T14 Web | docker compose exec web id -u | 101 | 101 | Ja |
| T14 API | docker compose exec api id -u | 10001 | Offen | - |
| T14 DB | docker compose exec db id -u | 70 | Offen | - |
| T15 | docker compose ps | Nur Web mit Host-Port | 127.0.0.1:8080 | Einzeltest OK |
| T16 | docker compose exec web nslookup db | Schlägt fehl | NXDOMAIN | Vorläufig OK |
| T20 Web | docker build --check ./web | Keine Warnungen | No warnings found | Ja |
| T21 | docker compose exec api test -s /run/secrets/api_token && echo OK | OK | Offen | - |
| T22 | docker compose exec web test -s /run/secrets/api_token ; echo $? | 1 | 1 | Vorläufig OK |
| T23 | git ls-files \| grep '^secrets/' | Keine Ausgabe | Keine Dateien gefunden, Exit-Code 1 | Ja |
| HTTP-Header | curl -I http://127.0.0.1:8080/ | Alle 4 Header vorhanden | Alle vorhanden | Ja |
| NGINX-Version | curl -I http://127.0.0.1:8080/ | Keine Versionsnummer | Server: nginx | Ja |
| Schreibschutz | docker compose exec web touch /etc/test | Read-only file system | Read-only file system | Ja |
| Container-Rechte Web | docker inspect alpineservice-web-1 | ALL, no-new-privileges | ALL, true | Ja |
| Container-Rechte API | docker inspect alpineservice-api-1 | ALL, no-new-privileges | Offen | - |
| DB-Zugriff | docker compose exec web wget -qO- http://db:5432 | Schlägt fehl | Bad address | Vorläufig OK |
| Token | POST ohne Token | HTTP 401 | Offen | - |
| Secret-Rechte | ls -ld secrets; ls -l secrets | Ordner 700, Dateien 644 | Ordner 700, Dateien 644 | Ja |
T23 habe ich nach dem Erstellen der Secrets nochmals geprüft.
Die Secret-Dateien werden nicht von Git erfasst.
Die Ausgaben sind in evidence/sicherheit_ege.txt gespeichert.
T15, T16 und T22 muss ich mit dem ganzen Stack nochmals testen.
Das neu gebaute Web-Image muss vor der Abnahme nochmals
gestartet und getestet werden.

## 5. Trivy

Ich habe das Web-Image und das DB-Image mit Trivy 0.69.3
geprüft. Zuerst habe ich die Images als TAR-Dateien gespeichert.

Den Docker-Socket verwende ich nicht, weil Trivy sonst
zu viele Rechte auf dem Host hätte.

### Ergebnisse vom 06.12.2026

| Image | HIGH | CRITICAL | Total | Entscheidung |
|---|---|---|---|---|
| alpineservice-web:1.0.0 | 35 | 6 | 41 | Mit Lars prüfen |
| postgres:17-alpine | 39 | 1 | 40 | Mit Lars und Gian prüfen |
| alpineservice-api:1.0.0 | Offen | Offen | Offen | Scan folgt |

Bei PostgreSQL habe ich die zwei Teilergebnisse zusammengezählt.

Beim Scan wurden auch kritische Sicherheitslücken gefunden.
Wir müssen prüfen, ob Updates dafür verfügbar sind.
Die Image-Versionen ändere ich nicht ohne Absprache.

Die API konnte ich noch nicht scannen, da die Dateien
von Loran noch nicht vorhanden sind.

Nachweise:
- evidence/trivy-web_ege.txt
- evidence/trivy-db_ege.txt

## 6. Restrisiken

Wir haben kein HTTPS, weil unser Portal nur lokal läuft.
Für neue Tickets verwenden wir einen gemeinsamen Token.
Die gefundenen Sicherheitslücken sind noch offen.

