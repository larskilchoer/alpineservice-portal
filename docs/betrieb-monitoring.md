# Betrieb und Monitoring

Dieses Dokument hat Rahimi (Nar Ahmad Rahimi) erstellt. Die Befehle für den Betrieb und das Troubleshooting stehen im README in den Abschnitten 4 und 10. Hier stehen die Limits, die Healthchecks und das Monitoring.

## 1. Ressourcenlimits

Die Limits sind in der `compose.yaml` festgelegt. Sie verhindern, dass ein einzelner Container zu viele Ressourcen der VM braucht.

Für die Limits gehen wir von einem kleinen KMU mit etwa 10 bis 20 Mitarbeitenden aus. Diese erfassen nur wenige Tickets pro Tag, und es sind selten mehr als fünf Personen gleichzeitig auf dem Portal. Das sind Annahmen, da wir keinen Lasttest gemacht haben. Den Verbrauch im Leerlauf hat Rahimi am 09.12.2026 mit `docker stats` gemessen (`evidence/monitoring_rahimi.txt`).

| Service | CPU | RAM | PID-Limit | RAM gemessen | Begründung |
|---|---|---|---|---|---|
| web | 0.25 | 64 MiB | 100 | 5.2 MiB | nginx liefert nur die Webseite aus und leitet Anfragen an die API weiter. Das braucht wenig RAM und CPU. Mit 64 MiB bleibt genug Reserve für viele gleichzeitige Verbindungen. |
| api | 0.5 | 128 MiB | 100 | 26.3 MiB | Python mit psycopg braucht schon im Leerlauf etwa 26 MiB. Bei mehreren Anfragen gleichzeitig steigt der Verbrauch. Deshalb hat die API ungefähr das Vierfache als Reserve. |
| db | 1.0 | 512 MiB | 200 | 26.3 MiB | PostgreSQL braucht im Leerlauf wenig. Bei Abfragen nutzt PostgreSQL aber einen Cache, welcher standardmässig bis 128 MB gross ist, und zusätzlichen Speicher pro Verbindung. Die Datenbank bekommt deshalb am meisten RAM und CPU. |

Die PID-Limits verhindern, dass ein Container unendlich viele Prozesse startet. Gemessen waren es 5 Prozesse bei web, 1 bei der API und 6 bei der Datenbank. Die Datenbank hat ein höheres Limit, da PostgreSQL für jede Verbindung einen eigenen Prozess startet.

Zusammen brauchen die Services höchstens 1.75 CPU und 704 MiB RAM. Das passt in die empfohlene VM mit 2 vCPU und 4 GB RAM. Der Rest bleibt für Ubuntu, Docker und die Registry. Die aktuelle Auslastung zeigt `docker stats --no-stream`.

## 2. Healthchecks

Die Healthchecks prüfen regelmässig, ob ein Service funktioniert.

| Service | Prüfung | Intervall | Timeout | Retries | Startperiode |
|---|---|---|---|---|---|
| web | HTTP mit wget | 15s | 3s | 3 | 10s |
| api | HTTP /api/health | 15s | 5s | 3 | 10s |
| db | pg_isready | 10s | 3s | 5 | 20s |

Die Startreihenfolge aus dem README (Abschnitt 1) ist mit `depends_on` und `condition: service_healthy` umgesetzt.

Alle drei Services haben die Restart-Policy `unless-stopped`. Ein abgestürzter Container wird dadurch automatisch neu gestartet. Ein fehlgeschlagener Healthcheck allein führt aber nicht zu einem Neustart.

## 3. Monitoring-Befehle

| Befehl | Funktion |
|---|---|
| `docker compose ps -a` | Zeigt alle Container des Projekts mit ihrem Status. |
| `docker stats --no-stream` | Zeigt die CPU- und RAM-Nutzung. |
| `docker compose logs --tail=50` | Zeigt die letzten Logmeldungen. |
| `docker compose logs api` | Zeigt die Logs der API. |
| `docker compose logs db` | Zeigt die Logs der Datenbank. |
| `curl -i http://127.0.0.1:8080/api/health` | Prüft die API über den Reverse Proxy. |

## 4. Monitoring-Skript

Das Skript `scripts/monitor.sh` zeigt den Status der Container, die Auslastung, die letzten 20 Logmeldungen und den Healthcheck der API auf einmal an. Wenn die API nicht erreichbar ist, beendet sich das Skript mit dem Exit-Code 1.

## 5. Nachweise

Rahimi hat die Tests am 09.12.2026 auf seiner VM (`m169-ubuntu-docker`) mit dem Git-Commit 6b45712 durchgeführt.

| Test | Soll | Ist | OK |
|---|---|---|---|
| T03 | alle Services healthy | web, api und db sind healthy | ja |
| T05 | HTTP 200, API und DB OK | HTTP 200, status: ok, db: ok | ja |
| T17 | Ressourcenlimits sichtbar | web: 64 MiB, api: 128 MiB, db: 512 MiB | ja |

Das Monitoring-Skript lief ohne Fehler durch (Exit-Code 0). Die Ausgaben stehen in `evidence/monitoring_rahimi.txt`. Die Prüfung der Benutzer-IDs (web 101, api 10001, db 70) steht in `evidence/uid-pruefung_rahimi.txt`.

## 6. Erneute Netzwerk- und Monitoring-Prüfung

Am 14.12.2026 hat Rahimi die Netzwerkverbindungen
und das Monitoring auf seiner eigenen Ubuntu-VM
(m169-ubuntu-docker) erneut geprüft.

Git-Stand: f905970

### Netzwerkprüfung

| Prüfung | Ergebnis |
|---|---|
| Frontend-Netzwerk | web und api |
| Backend-Netzwerk | api und db |
| Backend internal | true |
| DNS web zu api | erfolgreich |
| DNS web zu db | nicht auflösbar, erwartet |
| DNS api zu db | erfolgreich |
| HTTP web zu api | status ok, db ok |
| API-Healthcheck | HTTP 200 |

Die Netzwerkzuordnung entspricht dem logischen
Netzwerkschema. Die Container-IP-Adressen können
sich ändern. Deshalb werden die Servicenamen
für die Kommunikation verwendet.

### Monitoring

| Service | Status | RAM gemessen | RAM-Limit | CPU gemessen |
|---|---|---|---|---|
| web | healthy | 14.01 MiB | 64 MiB | 0.00 % |
| api | healthy | 57.21 MiB | 128 MiB | 0.03 % |
| db | healthy | 50.80 MiB | 512 MiB | 0.01 % |

Der gemessene RAM-Verbrauch betrug insgesamt
122.02 MiB bei einem Gesamtlimit von 704 MiB.

Die Compose-Konfiguration war gültig.
Das Monitoring-Skript wurde mit Exit-Code 0
abgeschlossen. Der API-Healthcheck lieferte
HTTP 200 mit status ok und db ok.

Es handelt sich um eine Momentaufnahme,
nicht um einen Lasttest.

### Testumgebung und Image-Digests

Die empfohlene VM hat 2 vCPU und 4 GB RAM.
Die Ziel-VM von Lars hat gemäss Präsentation
4 vCPU und 8 GB RAM.

Die lokalen Images von web und api tragen
den Tag 1.0.0, ihre RepoDigests unterscheiden
sich jedoch von den im README dokumentierten
Digests.

Der PostgreSQL-RepoDigest stimmt mit der
Compose-Konfiguration überein.

Die Ergebnisse gelten deshalb für die lokal
laufenden Images auf der VM von Rahimi.
Die vollständige Übereinstimmung mit den
Referenzimages von Lars ist nicht nachgewiesen.

### Nachweise

- [Netzwerkprüfung vom 14.12.2026](../evidence/netzwerkpruefung_rahimi_2026-12-14.txt)
- [Monitoring vom 14.12.2026](../evidence/monitoring_rahimi_2026-12-14.txt)
