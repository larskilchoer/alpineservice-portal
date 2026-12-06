# Störungsprotokoll

**Projekt:** AlpineService Portal  
**Modul:** 169 – LB03  
**Verantwortlich:** Nar Ahmad Rahimi  
**Status:** Entwurf – Test noch nicht durchgeführt

## 1. Beschreibung der Störung

Für den Test T11 wird der Datenbank-Service
absichtlich gestoppt.

Die API kann dadurch nicht mehr auf die
Datenbank zugreifen.

## 2. Störung auslösen

```bash
docker compose stop db
curl -i http://127.0.0.1:8080/api/tickets
```

Erwartetes Ergebnis: HTTP 503 Service Unavailable.

## 3. Fehleranalyse

```bash
docker compose ps -a
docker compose logs --tail=50 api
docker compose logs --tail=50 db
docker stats --no-stream
```

Mit diesen Befehlen werden der Containerstatus,
die Logmeldungen und die Ressourcennutzung geprüft.

Die erwartete Ursache ist die gestoppte Datenbank.

## 4. Fehlerbehebung

```bash
docker compose start db
docker compose up -d --wait
```

Die Datenbank wird wieder gestartet.
Anschliessend wird auf die Betriebsbereitschaft
der Services gewartet.

## 5. Funktionskontrolle

```bash
docker compose ps
curl -i http://127.0.0.1:8080/api/health
curl -i http://127.0.0.1:8080/api/tickets
./scripts/monitor.sh
```

Erwartetes Ergebnis:

- Alle drei Services sind healthy.
- Die API antwortet mit HTTP 200.
- Die vorhandenen Tickets sind weiterhin verfügbar.

## 6. Testergebnis

| Prüfung | Soll | Ist |
|---|---|---|
| Datenbank gestoppt | db exited | Offen |
| API-Zugriff während der Störung | HTTP 503 | Offen |
| Datenbank wieder gestartet | healthy | Offen |
| API nach Fehlerbehebung | HTTP 200 | Offen |
| Daten weiterhin vorhanden | Ja | Offen |

**Testdatum:** Offen

**Git-Commit:** Offen

**Nachweis:** Wird nach dem praktischen Test
im Ordner evidence gespeichert.

**Ergebnis:** Noch nicht getestet.
