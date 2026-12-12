# Backup und Restore

Dieses Dokument hat Gian erstellt. Die Backups enthalten echte Daten. Deshalb speichern wir sie nur im Ordner `backup` auf der VM und laden sie nicht ins Git hoch.

## 1. Backup erstellen

Mit diesem Befehl wird die Datenbank `alpineservice` als SQL-Datei im Ordner `backup` gesichert. Der Dateiname enthält das Datum und die Uhrzeit.

```bash
docker compose exec -T db pg_dump -U alpine -d alpineservice --clean --if-exists > backup/backup_$(date +%F_%H%M).sql
```

## 2. Restore durchführen

Mit diesem Befehl wird ein Backup in die richtige Datenbank zurückgespielt. Dabei werden die vorhandenen Daten überschrieben. Im Beispiel ist es das Backup vom 06.12.2026. Den Dateinamen muss man durch das gewünschte Backup ersetzen.

```bash
docker compose exec -T db psql -U alpine -d alpineservice -v ON_ERROR_STOP=1 < backup/backup_2026-12-06_0959.sql
```

## 3. Restore testen (T13)

Damit die richtige Datenbank nicht überschrieben wird, testen wir den Restore in einer separaten Datenbank `alpineservice_restore`. Zuerst wird diese Datenbank erstellt:

```bash
docker compose exec -T db createdb -U alpine alpineservice_restore
```

Danach wird das Backup in diese Datenbank zurückgespielt:

```bash
docker compose exec -T db psql -U alpine -d alpineservice_restore -v ON_ERROR_STOP=1 < backup/backup_2026-12-06_0959.sql
```

Zum Schluss zählen wir die Tickets in beiden Datenbanken:

```bash
docker compose exec -T db psql -U alpine -d alpineservice -t -A -c "SELECT count(*) FROM tickets;"
docker compose exec -T db psql -U alpine -d alpineservice_restore -t -A -c "SELECT count(*) FROM tickets;"
```

## 4. Ergebnis

Gian hat den Test am 06.12.2026 zum ersten Mal gemacht. Damals waren 3 Tickets in der Datenbank `alpineservice` und nach dem Restore auch 3 in `alpineservice_restore` (`evidence/backup-restore_gian.txt`). Im automatischen Testlauf vom 09.12.2026 waren es 7 Tickets in beiden Datenbanken (`evidence/testlauf_2026-12-09_1023.txt`) und im letzten Testlauf vom 12.12.2026 waren es 5 (`evidence/testlauf_2026-12-12_2044.txt`). Die Anzahl ändert sich, da bei jedem Testlauf ein Ticket dazukommt und die Datenbank beim Re-Deploy geleert wird. Der Test T13 ist damit bestanden.
