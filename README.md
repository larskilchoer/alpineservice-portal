# AlpineService Portal

Dieses Projekt ist unsere LB3 im Modul 169 (Services mit Containern bereitstellen).

Das AlpineService Portal ist eine kleine Serviceplattform für ein KMU, welche lokal mit Containern betrieben wird. Die Mitarbeitenden sehen darin ihre Service-Tickets, zum Beispiel "Drucker defekt", und können auch neue Tickets erfassen. Die Lösung besteht aus einem Webserver mit Reverse Proxy, einer API und einer Datenbank. Alle drei Services werden mit Docker Compose bereitgestellt.

---

## 1. Architektur

![Logisches Netzwerkschema](docs/netzwerkschema-logisch.png)
![Physisches Netzwerkschema](docs/netzwerkschema-physisch.png)

| Service | Image | Port im Container | Host-Port | Netze | Volume / Mounts | Läuft als |
|---|---|---|---|---|---|---|
| web | `localhost:5000/alpineservice-web:1.0.0` (Basis `ghcr.io/nginx/nginx-unprivileged`) | 8080 | `127.0.0.1:8080` | frontend | tmpfs auf `/tmp` | uid 101 |
| api | `localhost:5000/alpineservice-api:1.0.0` (Basis `python:3.13-slim`) | 8000 | - | frontend, backend | tmpfs auf `/tmp`, Secrets `db_password` und `api_token` | uid 10001 |
| db | `postgres:17-alpine` (mit Digest, siehe Abschnitt 5) | 5432 | - | backend (internal) | `db-data` auf `/var/lib/postgresql/data`, `./db/init.sql` (nur lesen), Secret `db_password` | postgres (uid 70) |

Der Browser öffnet die Seite über http://127.0.0.1:8080. Der Webserver (web) leitet alle Anfragen unter `/api/` an die API weiter, welche auf Port 8000 läuft. Die API holt die Daten aus der Datenbank (db) auf Port 5432.

Nur der Webserver veröffentlicht einen Port am Host. Dieser Port ist nur auf 127.0.0.1 offen und deshalb nur in der VM erreichbar. Das Netz backend ist ein internes Netz. Der Webserver kann die Datenbank darum nicht erreichen, und die Datenbank hat auch keinen Zugang zum Internet. Die Services finden sich gegenseitig über ihren Namen (web, api, db), da Docker einen eigenen DNS mitbringt.

Die Reihenfolge beim Start wird über Healthchecks gesteuert. Zuerst muss die Datenbank healthy sein, danach die API. Erst dann startet der Webserver.

Die IP-Adressen der VM und der Container stehen in der [Adressierungstabelle](docs/adressierungstabelle.md).

### API-Schnittstelle

Die API verbindet die Webseite mit der Datenbank. Sie verarbeitet die Anfragen und gibt die Ergebnisse im JSON-Format zurück. Nur für das Erstellen eines Tickets braucht es den API-Token.

| Methode | Pfad | Beschreibung | Token |
|---|---|---|---|
| GET | `/api/health` | Prüft, ob die API läuft und die Datenbank erreichbar ist. | nein |
| GET | `/api/tickets` | Gibt alle gespeicherten Tickets zurück. | nein |
| POST | `/api/tickets` | Erstellt ein neues Ticket. | ja |

Bei einem Fehler gibt die API einen dieser Codes zurück:

| Code | Bedeutung |
|---|---|
| 400 | Die Anfrage ist ungültig, zum Beispiel fehlt der Titel. |
| 401 | Der API-Token fehlt oder ist falsch. |
| 404 | Den Pfad gibt es nicht. |
| 503 | Die Datenbank ist nicht erreichbar. |

Der API-Token wird im Header `Authorization` mitgeschickt. Mit diesen Befehlen kann man die API testen:

```bash
# Datenbankverbindung prüfen
curl -i http://127.0.0.1:8080/api/health

# Neues Ticket erstellen
TOKEN=$(cat secrets/api_token.txt)
curl -i -X POST http://127.0.0.1:8080/api/tickets \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"titel":"Drucker defekt","beschreibung":"Büro 2"}'
```

Das Erstellungsdatum eines Tickets gibt die API im ISO-Format zurück.

---

## 2. Voraussetzungen

Für den Betrieb braucht es eine Ubuntu-VM. Wir empfehlen 2 vCPU, 4 GB RAM und 25 GB Speicher. Auf der VM müssen Docker Engine mit dem Compose-Plugin (Version 2) und dem Buildx-Plugin, Git, curl und openssl installiert sein. Auf Ubuntu installiert man die Docker-Pakete mit `sudo apt install docker.io docker-compose-v2 docker-buildx`. Der Benutzer muss ausserdem in der Gruppe docker sein. Falls er das noch nicht ist, kann man ihn mit `sudo usermod -aG docker $USER` hinzufügen. Danach muss man sich einmal ab- und wieder anmelden.

Wir haben das Projekt mit diesen Versionen getestet:

| Komponente | Version |
|---|---|
| Betriebssystem | Ubuntu 24.04 LTS (VM `ubuntu-m169` in VMware Workstation, 4 vCPU und 8 GB RAM) |
| Docker Engine | 29.1.3 |
| Docker Compose | 2.40.3 |
| Docker Buildx | 0.30.1 |
| Git | 2.43.0 |

---

## 3. Installation auf einem neuen Host

Die folgenden Befehle werden im Terminal der VM ausgeführt. Die Secrets werden bei jeder Installation neu erzeugt und nie ins Git hochgeladen.

```bash
# 1. Repository holen
git clone https://github.com/larskilchoer/alpineservice-portal.git
cd alpineservice-portal

# 2. Secrets erzeugen
mkdir -p secrets
openssl rand -hex 24 | tr -d '\n' > secrets/db_password.txt
openssl rand -hex 24 | tr -d '\n' > secrets/api_token.txt
chmod 700 secrets
chmod 644 secrets/*.txt

# 3. Konfiguration prüfen (keine Ausgabe heisst alles in Ordnung)
docker compose config -q

# 4a. Starten aus dem Quellcode
docker compose up -d --build --wait

# 4b. Oder starten mit den Images aus der Registry (siehe Abschnitt 5)
# docker compose pull && docker compose up -d --no-build --wait

# 5. Kontrolle
docker compose ps
curl -i http://127.0.0.1:8080/api/health
```

Danach kann man die Seite im Browser der VM unter http://127.0.0.1:8080 öffnen.

---

## 4. Betrieb

| Aktion | Befehl | Was passiert |
|---|---|---|
| Konfiguration prüfen | `docker compose config -q` | Die `compose.yaml` wird geprüft. Keine Ausgabe heisst alles in Ordnung. |
| Starten | `docker compose up -d --wait` | Alle Services werden gestartet. Der Befehl wartet, bis alle healthy sind. |
| Stoppen | `docker compose stop` | Die Container werden gestoppt, bleiben aber bestehen. |
| Wieder starten | `docker compose start` | Die gestoppten Container werden wieder gestartet. |
| Neustart | `docker compose restart api` | Ein einzelner Service wird neu gestartet. |
| Update | `docker compose up -d --build --wait` | Geänderte Images werden neu gebaut und die betroffenen Container ersetzt. |
| Abbauen | `docker compose down` | Container und Netze werden entfernt. Die Daten bleiben im Volume erhalten. |
| Alles löschen | `docker compose down -v` | Das Volume wird auch gelöscht und die Daten sind weg. Deshalb vorher immer ein Backup machen. |

---

## 5. Registry und Versionen

Die fertigen Images speichern wir in einer lokalen Registry, welche auf Port 5000 läuft. Auch die Registry ist nur über 127.0.0.1 erreichbar. Die Images liegen im Volume `registry-data`. So bleiben sie erhalten, auch wenn der Registry-Container gelöscht und neu erstellt wird. Den Test dazu findet man in `evidence/registry_lars.txt`. Mit der Registry kann der Stack später wieder gestartet werden, ohne dass die Images neu gebaut werden müssen. Jede Version bekommt einen festen Tag, und der Digest wird in der Tabelle unten notiert.

```bash
# Registry einmalig starten
docker run -d --name registry --restart unless-stopped -p 127.0.0.1:5000:5000 -v registry-data:/var/lib/registry registry:2.8.3

# Images bauen und in die Registry hochladen
docker compose build
docker compose push
```

| Image | Tag | Plattform | Digest | Git-Commit |
|---|---|---|---|---|
| alpineservice-web | 1.0.0 | linux/amd64 | `sha256:09b34ccfe56e031160603d70496775aee46520fc3222df96f9955a073ddebb24` | 7c7ab9a |
| alpineservice-api | 1.0.0 | linux/amd64 | `sha256:4de54b33e777a9c82b8cfb58aa36906e72c8cc722e4316aa20d5ad29a84e22d1` | 7c7ab9a |
| postgres | 17-alpine | linux/amd64 | `sha256:cc4e2396139bef278ab10859a6c70354cdf388d845381a01ca0aadce12f104c0` | - |
| ghcr.io/nginx/nginx-unprivileged | 1.30.4-alpine | linux/amd64 | `sha256:adf5042a17f4ecdd200c595fa9ffd1be37efb18f89a830bd1a00e4ab4d59d42c` | - |
| python | 3.13-slim | linux/amd64 | `sha256:168d3a5d10f2152f8e8d77b6843ac82c22a846cfefeef7afdf9aa630404e82a7` | - |
| registry | 2.8.3 | linux/amd64 | `sha256:a3d8aaa63ed8681a604f1dea0aa03f100d5895b6a58ace528858a7b332415373` | - |

Diese Digests gelten für die Abgabe. Ein Image, welches man selbst neu baut, bekommt einen anderen Digest. Das Image postgres ist in der `compose.yaml` mit dem Tag und dem Digest aus der Tabelle angegeben. Der Tag `17-alpine` zeigte am 12.12.2026 auf Docker Hub bereits auf einen anderen Digest. Mit dem Digest bekommt man trotzdem bei jeder Installation genau das Image aus der Tabelle.

---

## 6. Tests

Alle Tests sind im [Testkonzept](docs/testkonzept.md) beschrieben. Dort steht bei jedem Test, was herauskommen soll und was effektiv herausgekommen ist. Die Nachweise liegen im Ordner `evidence`.

---

## 7. Backup und Restore

Für die Datensicherung verwenden wir `pg_dump`. Damit speichern wir die Datenbank `alpineservice` als SQL-Datei im Ordner `backup`. Mit `psql` kann man die Daten wiederherstellen. Die Backups enthalten echte Daten und werden deshalb nicht ins Git hochgeladen.

Den Restore haben wir in einer separaten Datenbank `alpineservice_restore` getestet, damit die richtige Datenbank nicht überschrieben wird. Danach haben wir die Tickets in beiden Datenbanken gezählt (T13). Die Befehle und die Ergebnisse stehen in [Backup und Restore](docs/backup-restore.md).

---

## 8. Sicherheit

Alle Container laufen ohne root (web uid 101, api uid 10001, db uid 70). Sie haben keine zusätzlichen Rechte, und web und api sind schreibgeschützt. Nur der Webserver ist über 127.0.0.1:8080 erreichbar. Die Datenbank liegt im internen Netz backend und ist vom Webserver aus nicht erreichbar. Das Passwort der Datenbank und der API-Token sind Docker Secrets und werden nicht ins Git hochgeladen.

Die Risiken, die Massnahmen, die Sicherheitstests und die Ergebnisse von Trivy stehen im [Sicherheitskonzept](docs/sicherheitskonzept.md).

---

## 9. Monitoring und Ressourcen

Alle drei Services haben einen Healthcheck und Limits für CPU, RAM und Prozesse. Diese sind in der `compose.yaml` festgelegt. Den Status prüfen wir mit `docker compose ps` und die Auslastung mit `docker stats --no-stream`. Das Skript `scripts/monitor.sh` zeigt den Status, die Auslastung, die letzten Logs und den Healthcheck der API auf einmal an.

Die Werte und die Begründung der Limits sowie die Healthchecks stehen in [Betrieb und Monitoring](docs/betrieb-monitoring.md).

---

## 10. Troubleshooting

Bei einer Störung prüfen wir zuerst den Status der Container und danach die Logs.

| Problem | Prüfung | Mögliche Ursache | Lösung |
|---|---|---|---|
| Webseite nicht erreichbar | `docker compose ps -a` | Der Service web ist gestoppt. | `docker compose start web` ausführen. |
| API meldet HTTP 503 | `docker compose logs db` | Die Datenbank ist nicht erreichbar. | Die Datenbank mit `docker compose start db` starten. |
| API nicht erreichbar | `docker compose logs api` | Der Service api ist gestoppt oder nicht im Netz. | Den Service api und die Netze prüfen. |
| Container ist unhealthy | `docker compose logs --tail=50` | Der Healthcheck schlägt fehl. | Die Ursache in den Logs suchen und beheben. |
| Port 8080 ist belegt | `ss -tuln` | Ein anderer Dienst verwendet den Port. | Den Konflikt beheben. |
| Hohe Auslastung | `docker stats --no-stream` | Ein Container braucht zu viel CPU oder RAM. | Die Auslastung analysieren. |
| Netzwerk oder DNS | `docker network inspect alpineservice_frontend` | Ein Container ist nicht im richtigen Netz. | Die Netze in der `compose.yaml` prüfen. |
| Fehler in Compose | `docker compose config -q` | Die `compose.yaml` enthält einen Fehler. | Den Fehler korrigieren. |

Nach der Behebung prüfen wir die Funktion nochmals mit `docker compose ps`, `curl -i http://127.0.0.1:8080/api/health` und `./scripts/monitor.sh`. Wie wir eine Störung dokumentieren, steht im [Störungsprotokoll](docs/stoerungsprotokoll.md).

---

## 11. Team

| Person | Rolle | Dateien |
|---|---|---|
| Lars | Projektleitung, Git, compose.yaml, Registry und Re-Deploy, README, Testkonzept, Demo-Video | `compose.yaml`, `README.md`, `docs/testkonzept.md`, `scripts/testlauf.sh` |
| Loran | API-Service, API-Tests | `api/` |
| Gian | Datenbank, Persistenz, Backup und Restore | `db/init.sql`, `docs/backup-restore.md` |
| Ege | Webserver und Reverse Proxy, Sicherheitskonzept, Sicherheitstests | `web/`, `docs/sicherheitskonzept.md` |
| Rahimi | Netzwerkschema, Monitoring, Ressourcen, Betrieb, Troubleshooting | `docs/netzwerkschema-logisch.png`, `docs/netzwerkschema-physisch.png`, `docs/adressierungstabelle.md`, `docs/betrieb-monitoring.md`, `docs/stoerungsprotokoll.md`, `scripts/monitor.sh` |
| Yemmi | Präsentation, Arbeitsjournal | `docs/arbeitsjournal.md` |
| Rodney | Präsentation, Vortrag Tests und Fazit | `praesentation/` |

Das Arbeitsjournal mit den Zeiten und Commits pro Person ist in [docs/arbeitsjournal.md](docs/arbeitsjournal.md).
