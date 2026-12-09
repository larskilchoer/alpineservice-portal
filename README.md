# AlpineService Portal

Dieses Projekt ist unsere LB3 im Modul 169 (Services mit Containern bereitstellen).

Das AlpineService Portal ist eine kleine Serviceplattform für ein KMU, welche lokal mit Containern betrieben wird. Die Mitarbeitenden sehen darin ihre Service-Tickets, zum Beispiel "Drucker defekt", und können auch neue Tickets erfassen. Die Lösung besteht aus einem Webserver mit Reverse Proxy, einer API und einer Datenbank. Alle drei Services werden mit Docker Compose bereitgestellt.

Hinweis: Das README ist noch nicht fertig. Die Abschnitte mit (folgt) werden von den zuständigen Personen ergänzt.

---

## 1. Architektur

![Logisches Netzwerkschema](docs/netzwerkschema-logisch.png)
![Physisches Netzwerkschema](docs/netzwerkschema-physisch.png)

| Service | Image | Port im Container | Host-Port | Netze | Volume / Mounts | Läuft als |
|---|---|---|---|---|---|---|
| web | `localhost:5000/alpineservice-web:1.0.0` (Basis `ghcr.io/nginx/nginx-unprivileged`) | 8080 | `127.0.0.1:8080` | frontend | - | uid 101 |
| api | `localhost:5000/alpineservice-api:1.0.0` (Basis `python:3.13-slim`) | 8000 | - | frontend, backend | - | uid 10001 |
| db | `postgres:17-alpine` | 5432 | - | backend (internal) | `db-data` auf `/var/lib/postgresql/data`, `./db/init.sql` (nur lesen) | postgres (uid 70) |

Der Browser öffnet die Seite über http://127.0.0.1:8080. Der Webserver (web) leitet alle Anfragen unter `/api/` an die API weiter, welche auf Port 8000 läuft. Die API holt die Daten aus der Datenbank (db) auf Port 5432.

Nur der Webserver veröffentlicht einen Port am Host. Dieser Port ist nur auf 127.0.0.1 offen und deshalb nur in der VM erreichbar. Das Netz backend ist ein internes Netz. Der Webserver kann die Datenbank darum nicht erreichen, und die Datenbank hat auch keinen Zugang zum Internet. Die Services finden sich gegenseitig über ihren Namen (web, api, db), da Docker einen eigenen DNS mitbringt.

Die Reihenfolge beim Start wird über Healthchecks gesteuert. Zuerst muss die Datenbank healthy sein, danach die API. Erst dann startet der Webserver.

### API-Schnittstelle

Die API verbindet die Webseite mit der Datenbank. Sie verarbeitet Anfragen und liefert die Ergebnisse im JSON-Format zurück.

**Endpunkte:**
| Methode | Pfad | Beschreibung |
|---|---|---|
| GET | `/api/health` | Prüft, ob die Datenbank erreichbar ist. |
| GET | `/api/tickets` | Gibt alle gespeicherten Tickets zurück. |
| POST | `/api/tickets` | Erstellt ein neues Ticket. Benötigt einen gültigen API-Token. |

**Fehlercodes:**

- `400`: Ungültige Anfrage oder fehlender Titel.
- `401`: API-Token fehlt oder ist ungültig.
- `404`: Der angefragte Pfad wurde nicht gefunden.
- `503`: Die Datenbank ist nicht erreichbar.

**Beispiele:**


Datenbankverbindung prüfen:

```bash
curl -i http://127.0.0.1:8080/api/health
```

Neues Ticket erstellen:

```bash
TOKEN=$(cat secrets/api_token.txt)

curl -i -X POST http://127.0.0.1:8080/api/tickets \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"titel":"Drucker defekt","beschreibung":"Büro 2"}'
```

Der API-Token wird im Authorization-Header übertragen. Das Erstellungsdatum eines Tickets wird im ISO-Format zurückgegeben.

---

## 2. Voraussetzungen

Für den Betrieb braucht es eine Ubuntu-VM. Wir empfehlen 2 vCPU, 4 GB RAM und 25 GB Speicher. Auf der VM müssen Docker Engine mit dem Compose-Plugin (Version 2) und dem Buildx-Plugin, Git, curl und openssl installiert sein. Auf Ubuntu installiert man die Docker-Pakete mit `sudo apt install docker.io docker-compose-v2 docker-buildx`. Der Benutzer muss ausserdem in der Gruppe docker sein. Falls er das noch nicht ist, kann man ihn mit `sudo usermod -aG docker $USER` hinzufügen. Danach muss man sich einmal ab- und wieder anmelden.

Wir haben das Projekt mit diesen Versionen getestet:

| Komponente | Version |
|---|---|
| Betriebssystem | Ubuntu 24.04 LTS (VM `ubuntu-m169`, VMware Workstation) |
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
| Starten | `docker compose up -d --wait` | Alle Services werden gestartet. Der Befehl wartet, bis alle healthy sind. |
| Stoppen | `docker compose stop` | Die Container werden gestoppt, bleiben aber bestehen. |
| Neustart | `docker compose restart api` | Ein einzelner Service wird neu gestartet. |
| Update | `docker compose up -d --build --wait` | Geänderte Images werden neu gebaut und die betroffenen Container ersetzt. |
| Abbauen | `docker compose down` | Container und Netze werden entfernt. Die Daten bleiben im Volume erhalten. |
| Alles löschen | `docker compose down -v` | Das Volume wird auch gelöscht und die Daten sind weg. Deshalb vorher immer ein Backup machen. |

Weitere Informationen zum Starten, Stoppen und Überprüfen der Anwendung: [Betrieb und Monitoring](docs/betrieb-monitoring.md).

---

## 5. Registry und Versionen

Die fertigen Images speichern wir in einer lokalen Registry, welche auf Port 5000 läuft. Auch die Registry ist nur über 127.0.0.1 erreichbar. Die Images liegen im Volume `registry-data`. So bleiben sie erhalten, auch wenn der Registry-Container gelöscht und neu erstellt wird. Den Test dazu findet man in evidence/registry_lars.txt. Mit der Registry kann der Stack später wieder gestartet werden, ohne dass die Images neu gebaut werden müssen. Jede Version bekommt einen festen Tag, und der Digest wird in der Tabelle unten notiert.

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

---

## 6. Tests

Alle Tests sind im [Testkonzept](docs/testkonzept.md) beschrieben. Dort steht bei jedem Test, was herauskommen soll und was effektiv herausgekommen ist. Die Nachweise liegen im Ordner `evidence`.

---

## 7. Backup und Restore
Für die Datensicherung haben wir `pg_dump` verwendet. Damit speichern wir die Datenbank `alpineservice` als SQL-Datei im Ordner `backup`. Falls wir die Daten später wieder brauchen, können wir sie mit `psql` wiederherstellen.

Damit wir sicher sind, dass alles funktioniert, haben wir die Wiederherstellung zuerst mit einer separaten Datenbank namens `alpineservice_restore` getestet. Anschliessend haben wir mit einem Befehl überprüft, wie viele Tickets in der Datenbank vorhanden sind.

Die genaue Anleitung und unsere Testergebnisse sind in `docs/backup-restore.md` und `evidence/backup-restore_gian.txt` zu finden.

---

## 8. Sicherheit

Unsere Container laufen ohne Root-Rechte und nur Web ist lokal über Port 8080 erreichbar.
Die API und die Datenbank sind durch getrennte Netzwerke geschützt.
Die Zugangsdaten werden als Docker Secrets gespeichert und nicht in Git hochgeladen.
Mit `docker compose exec web id -u` kann man prüfen, ob Web ohne Root-Rechte läuft.
Weitere Massnahmen und Testergebnisse stehen im [Sicherheitskonzept](docs/sicherheitskonzept.md).



---

## 9. Monitoring und Ressourcen

Für alle drei Services sind Healthchecks sowie CPU-, RAM- und PID-Limits in der compose.yaml definiert.
Mit `docker compose ps` überprüfen wir den Status der Container.
Mit `docker stats --no-stream` kontrollieren wir die Ressourcennutzung und die Speicherlimits.
Das Skript `./scripts/monitor.sh` zeigt den Containerstatus, die Ressourcennutzung, die letzten Logs und den API-Healthcheck an.
Weitere Informationen: [Betrieb und Monitoring](docs/betrieb-monitoring.md).

---

## 10. Troubleshooting

Bei einer Störung überprüfen wir zuerst den Containerstatus und danach die Logs.

| Problem | Mögliche Ursache | Lösung |
|---|---|---|
| API meldet HTTP 503 | Datenbank nicht erreichbar | `docker compose logs db` prüfen und die Datenbank starten. |
| Container ist unhealthy | Healthcheck schlägt fehl | Logs und Healthcheck prüfen, Ursache beheben. |
| Webseite nicht erreichbar | Web-Service gestoppt | `docker compose ps -a` prüfen und `docker compose start web` ausführen. |
| Port 8080 bereits belegt | Ein anderer Dienst verwendet den Port | Mit `ss -tuln` die Portbelegung prüfen und den Konflikt beheben. |

Nach der Fehlerbehebung prüfen wir die Funktion erneut mit `docker compose ps` und `curl -i http://127.0.0.1:8080/api/health`.

Weitere Informationen: [Störungsprotokoll](docs/stoerungsprotokoll.md).

---

## 11. Team

| Person | Rolle |
|---|---|
| Lars | Projektleitung, Git, compose.yaml, Registry und Re-Deploy, README, Testkonzept |
| Loran | API-Service, API-Tests |
| Gian | Datenbank, Persistenz, Backup und Restore |
| Ege | Webserver und Reverse Proxy, Sicherheitskonzept, Sicherheitstests |
| Rahimi | Netzwerkschema, Monitoring, Ressourcen, Betrieb, Troubleshooting |
| Yemmi | Präsentation, Arbeitsjournal |
| Rodney | Präsentation, Demo-Ablauf, Fachfragen |

Das Arbeitsjournal ist in [docs/arbeitsjournal.md](docs/arbeitsjournal.md).

