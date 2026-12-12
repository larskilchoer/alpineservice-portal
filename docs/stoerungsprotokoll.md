# Störungsprotokoll

Dieses Protokoll hat Rahimi vorbereitet. Es zeigt, wie wir bei einer Störung vorgehen. Als Beispiel ist eine gestoppte Datenbank beschrieben. Die allgemeinen Schritte für das Troubleshooting stehen im README in Abschnitt 10.

## 1. Störung auslösen

Für das Beispiel wird der Service db absichtlich gestoppt. Die API kann dann nicht mehr auf die Datenbank zugreifen und antwortet mit HTTP 503. Diesen Teil prüft auch der Test T11 im Testkonzept. In diesem Protokoll geht es zusätzlich um die Analyse und die Behebung.

```bash
docker compose stop db
curl -i http://127.0.0.1:8080/api/tickets
```

## 2. Fehleranalyse

```bash
docker compose ps -a
docker compose logs --tail=50 api
docker compose logs --tail=50 db
docker stats --no-stream
```

Mit diesen Befehlen prüfen wir den Status der Container, die Logs und die Auslastung. Die Ursache ist hier die gestoppte Datenbank.

## 3. Fehlerbehebung

```bash
docker compose start db
docker compose up -d --wait
```

Die Datenbank wird wieder gestartet. Danach wartet Docker Compose, bis alle Services healthy sind.

## 4. Funktionskontrolle

```bash
docker compose ps
curl -i http://127.0.0.1:8080/api/health
curl -i http://127.0.0.1:8080/api/tickets
./scripts/monitor.sh
```

Danach müssen alle drei Services healthy sein, und die API muss mit HTTP 200 antworten. Die Tickets müssen auch noch vorhanden sein.

## 5. Ergebnis

Die Spalte Ist füllen wir aus, sobald wir diese Störung durchgespielt haben.

| Prüfung | Soll | Ist |
|---|---|---|
| Datenbank gestoppt | db ist exited | (folgt) |
| API während der Störung | HTTP 503 | (folgt) |
| Datenbank wieder gestartet | db ist healthy | (folgt) |
| API nach der Behebung | HTTP 200 | (folgt) |
| Tickets noch vorhanden | ja | (folgt) |

| Angabe | Wert |
|---|---|
| Datum | (folgt) |
| Git-Commit | (folgt) |
| Nachweis | (folgt) |
