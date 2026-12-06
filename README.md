# AlpineService Portal

Modul 169 – Services mit Containern bereitstellen, LB3 Gruppenprojekt.

Lokal betriebene, containerisierte Serviceplattform für ein KMU: Mitarbeitende sehen
Service-Tickets (z. B. "Drucker defekt") und erfassen neue. Die Lösung besteht aus
Reverse Proxy mit Webseite, API und Datenbank und wird vollständig mit Docker Compose
bereitgestellt.

> Status: Grundgerüst. Abschnitte mit *(folgt)* werden von den zuständigen Personen ergänzt.

---

## 1. Architektur

![Logisches Netzwerkschema](docs/netzwerkschema-logisch.png)
![Physisches Netzwerkschema](docs/netzwerkschema-physisch.png)

| Service | Image | Port im Container | Host-Port | Netze | Volume / Mounts | Läuft als |
|---|---|---|---|---|---|---|
| web | `localhost:5000/alpineservice-web:1.0.0` (Basis `nginxinc/nginx-unprivileged`) | 8080 | `127.0.0.1:8080` | frontend | – | uid 101 |
| api | `localhost:5000/alpineservice-api:1.0.0` (Basis `python:3.13-slim`) | 8000 | – | frontend, backend | – | uid 10001 |
| db | `postgres:17-alpine` | 5432 | – | backend (internal) | `db-data` → `/var/lib/postgresql/data`, `./db/init.sql` (ro) | postgres (uid 70) |

**Datenfluss:** Browser → `http://127.0.0.1:8080` → **web** → `http://api:8000/api/...` → **api** → `db:5432` (SQL) → **db**

- Nur `web` veröffentlicht einen Port am Host, und nur auf `127.0.0.1`.
- `backend` ist ein internes Netz: `web` kann die Datenbank nicht erreichen, `db` hat kein Internet.
- Interne Namensauflösung über Docker-DNS (Servicenamen `web`, `api`, `db`).
- Startreihenfolge über Healthchecks: `db` healthy → `api` healthy → `web`.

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

- Ubuntu-VM (VMware Workstation), empfohlen 2 vCPU, 4 GB RAM, 25 GB Disk
- Docker Engine mit Compose-Plugin v2
- Git, curl, openssl

Getestet auf:

| Komponente | Version |
|---|---|
| Betriebssystem | Ubuntu 24.04 LTS (VM `ubuntu-m169`, VMware Workstation) |
| Docker Engine | 29.1.3 |
| Docker Compose | 2.40.3 |
| Git | 2.43.0 |
- Benutzer ist in der Gruppe `docker` (`sudo usermod -aG docker $USER`, danach neu anmelden)

---

## 3. Installation (neuer Host)

```bash
# 1. Repository holen
git clone https://github.com/larskilchoer/alpineservice-portal.git
cd alpineservice-portal

# 2. Secrets erzeugen (werden nie committet)
mkdir -p secrets
openssl rand -hex 24 | tr -d '\n' > secrets/db_password.txt
openssl rand -hex 24 | tr -d '\n' > secrets/api_token.txt
chmod 700 secrets
chmod 644 secrets/*.txt

# 3. Konfiguration prüfen (keine Ausgabe = ok)
docker compose config -q

# 4a. Starten aus Quellcode
docker compose up -d --build --wait

# 4b. ODER Starten aus der Registry (siehe Abschnitt 5)
# docker compose pull && docker compose up -d --no-build --wait

# 5. Abnahmetest
docker compose ps
curl -i http://127.0.0.1:8080/api/health
```

Danach im Browser der VM: <http://127.0.0.1:8080>

---

## 4. Betrieb

| Aktion | Befehl | Wirkung |
|---|---|---|
| Start | `docker compose up -d --wait` | startet alle Services und wartet auf "healthy" |
| Stop | `docker compose stop` | stoppt, Container bleiben bestehen |
| Neustart | `docker compose restart api` | startet einen Service neu |
| Update | `docker compose up -d --build --wait` | baut geänderte Images und ersetzt betroffene Container |
| Abbau | `docker compose down` | entfernt Container und Netze, **Daten bleiben** im Volume |
| Komplett löschen | `docker compose down -v` | entfernt zusätzlich das Volume, **Daten weg** (nur nach Backup!) |

*(Details folgen – Rahimi)*

---

## 5. Registry und Versionen

```bash
# lokale Registry (einmalig)
docker run -d --name registry --restart unless-stopped -p 127.0.0.1:5000:5000 registry:2

# bauen und veröffentlichen
docker compose build
docker compose push
```

| Image | Tag | Digest | Git-Commit |
|---|---|---|---|
| alpineservice-web | 1.0.0 | *(folgt)* | *(folgt)* |
| alpineservice-api | 1.0.0 | *(folgt)* | *(folgt)* |
| postgres | 17-alpine | *(folgt)* | – |
| nginxinc/nginx-unprivileged | *(Version folgt)* | *(folgt)* | – |
| python | 3.13-slim | *(folgt)* | – |

---

## 6. Tests

Alle Tests mit Soll/Ist: [docs/testkonzept.md](docs/testkonzept.md). Nachweise im Ordner `evidence/`.

---

## 7. Backup und Restore

*(folgt – Gian, Details in docs/backup-restore.md)*

---

## 8. Sicherheit

*(folgt – Ege, Details in docs/sicherheitskonzept.md)*

---

## 9. Monitoring und Ressourcen

*(folgt – Rahimi, Details in docs/betrieb-monitoring.md)*

---

## 10. Troubleshooting

*(folgt – Rahimi; Störungsfall in docs/stoerungsprotokoll.md)*

---

## 11. Team

| Person | Rolle |
|---|---|
| Lars | Projektleitung, Git, compose.yaml, Registry/Re-Deploy, README, Testkonzept |
| Loran | API-Service, API-Tests |
| Gian | Datenbank, Persistenz, Backup/Restore |
| Ege | Web/Reverse Proxy, Sicherheitskonzept, Sicherheitstests |
| Rahimi | Netzwerkschema, Monitoring, Ressourcen, Betrieb, Troubleshooting |
| Yemmi | Präsentation, Arbeitsjournal |
| Rodney | Präsentation, Demo-Ablauf, Fachfragen |

Arbeitsjournal: [docs/arbeitsjournal.md](docs/arbeitsjournal.md)
