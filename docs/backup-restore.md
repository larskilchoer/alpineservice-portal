# Backup und Restore

## 1. Backup erstellen

Mit diesem Befehl wird eine Sicherung der Datenbank erstellt:

```bash
docker compose exec -T db pg_dump -U alpine -d alpineservice --clean --if-exists > backup/backup_$(date +%F_%H%M).sql
```

Die Sicherungsdatei wird im Ordner backup gespeichert.

## 2. Restore durchführen

Mit diesem Befehl wird ein Backup in die ursprüngliche Datenbank zurückgespielt:

```bash
docker compose exec -T db psql -U alpine -d alpineservice -v ON_ERROR_STOP=1 < backup/backup_2026-12-06_0959.sql
```

Achtung: Dabei können vorhandene Daten überschrieben werden.

## 3. Restore testen (T13)

Für den Test wurde eine separate Datenbank erstellt:

```bash
docker compose exec -T db createdb -U alpine alpineservice_restore
```

Anschliessend wurde das Backup wiederhergestellt:

```bash
docker compose exec -T db psql -U alpine -d alpineservice_restore -v ON_ERROR_STOP=1 < backup/backup_2026-12-06_0959.sql
```

## 4. Ergebnis

Originaldatenbank:
alpineservice = 3 Tickets

Restore-Datenbank:
alpineservice_restore = 3 Tickets

Ergebnis:
Backup und Restore erfolgreich getestet.
Test T13 bestanden.
