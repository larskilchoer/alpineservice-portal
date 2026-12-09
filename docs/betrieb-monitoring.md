# Betrieb und Monitoring

**Projekt:** AlpineService Portal
**Modul:** 169 – LB03
**Verantwortlich:** Nar Ahmad Rahimi
**Status:** Entwurf – praktische Tests folgen

## 1. Betrieb der Anwendung

Die Anwendung besteht aus drei Services: web, api und db.
Alle Services werden mit Docker Compose verwaltet.

| Befehl | Funktion |
|---|---|
| `docker compose config -q` | Prüft die Compose-Konfiguration. |
| `docker compose up -d --build --wait` | Baut und startet die Services. |
| `docker compose ps` | Zeigt den Status der Services. |
| `docker compose stop` | Stoppt die Services. |
| `docker compose start` | Startet bestehende Container. |
| `docker compose restart api` | Startet den API-Service neu. |
| `docker compose down` | Entfernt Container und Netzwerke. |

Das Datenbank-Volume bleibt bei `docker compose down`
bestehen. Mit `docker compose down -v` wird auch das
Volume gelöscht. Dieser Befehl darf nur nach einem
Backup verwendet werden.

## 2. Ressourcenlimits

Die Ressourcenlimits sind in der compose.yaml definiert.

| Service | CPU | RAM | PID-Limit |
|---|---|---|---|
| web | 0.25 | 64 MiB | 100 |
| api | 0.5 | 128 MiB | 100 |
| db | 1.0 | 512 MiB | 200 |

Die Limits verhindern, dass einzelne Container
zu viele Ressourcen des Hosts beanspruchen.

Die aktuelle Ressourcennutzung wird mit folgendem
Befehl überprüft:

```bash
docker stats --no-stream
```

## 3. Healthchecks

Healthchecks prüfen regelmässig, ob ein Service
funktionsfähig ist.

| Service | Prüfung | Intervall | Timeout | Retries | Startperiode |
|---|---|---|---|---|---|
| web | HTTP mit wget | 15s | 3s | 3 | 10s |
| api | HTTP /api/health | 15s | 5s | 3 | 10s |
| db | pg_isready | 10s | 3s | 5 | 20s |

Die Startreihenfolge wird durch depends_on gesteuert:

db healthy → api healthy → web startet

Alle drei Services verwenden die Restart-Policy
unless-stopped. Ein abgestürzter Container kann
dadurch automatisch neu gestartet werden.

Ein fehlgeschlagener Healthcheck allein führt
jedoch nicht automatisch zu einem Neustart.

## 4. Monitoring-Befehle

| Befehl | Funktion |
|---|---|
| `docker compose ps -a` | Zeigt alle Projekt-Container. |
| `docker stats --no-stream` | Zeigt CPU- und RAM-Nutzung. |
| `docker compose logs --tail=50` | Zeigt die letzten Logmeldungen. |
| `docker compose logs api` | Zeigt die Logs der API. |
| `docker compose logs db` | Zeigt die Logs der Datenbank. |
| `curl -i http://127.0.0.1:8080/api/health` | Prüft die API über den Reverse Proxy. |

## 5. Monitoring-Skript

Das Skript scripts/monitor.sh dient zur schnellen
Überprüfung der Anwendung.

Es zeigt den Containerstatus, die Ressourcennutzung,
die letzten Logmeldungen und den API-Healthcheck an.

## 6. Praktische Nachweise

Die praktischen Tests werden nach der Integration
aller Services durchgeführt.

Die Ergebnisse werden im Ordner evidence gespeichert.

| Test | Erwartetes Ergebnis | Ist | Status |
|---|---|---|---|
| T03 | Alle Services healthy | web, api und db sind healthy | OK |
| T05 | HTTP 200, API und DB OK | HTTP 200, status: ok, db: ok | OK |
| T17 | Ressourcenlimits sichtbar | web: 64 MiB, api: 128 MiB, db: 512 MiB | OK |

Die Tests wurden am 09.12.2026 auf meiner Ubuntu-VM
(m169-ubuntu-docker) durchgeführt.

Getesteter Git-Commit: `6b45712`.

Das Monitoring-Skript wurde erfolgreich ausgeführt.
Der Exit-Code ist 0.

Nachweis: [monitoring_rahimi.txt](../evidence/monitoring_rahimi.txt)

## 7. Troubleshooting

Bei einer Störung wird zuerst der Containerstatus
überprüft. Danach werden die Logs, die Netzwerke
und die Ressourcennutzung kontrolliert.

| Problem | Prüfung | Mögliche Lösung |
|---|---|---|
| Container läuft nicht | `docker compose ps -a` | Service starten |
| Container ist unhealthy | `docker compose logs --tail=50` | Ursache prüfen und beheben |
| Webseite nicht erreichbar | `docker compose logs web` | Web-Service und Port-Mapping prüfen |
| API nicht erreichbar | `docker compose logs api` | API und Netzwerk prüfen |
| Datenbank nicht erreichbar | `docker compose logs db` | Datenbankstatus prüfen |
| Port bereits belegt | `ss -tuln` | Portbelegung prüfen |
| Hoher Ressourcenverbrauch | `docker stats --no-stream` | Ressourcenverbrauch analysieren |
| Netzwerkproblem | `docker network ls` | Netzwerkzuordnung prüfen |
| DNS-Problem | `docker network inspect alpineservice_frontend` | Netzmitgliedschaft und DNS prüfen |
| Fehler in Compose | `docker compose config -q` | YAML-Konfiguration korrigieren |

Nach jeder Fehlerbehebung wird die Funktion erneut geprüft.

```bash
docker compose ps
curl -i http://127.0.0.1:8080/api/health
./scripts/monitor.sh
```

Die Ergebnisse werden dokumentiert und die Nachweise
im Ordner evidence abgelegt.

