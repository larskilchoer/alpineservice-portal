# Arbeitsjournal AlpineService Portal

## 1. Hinweise

- Die Zeiten sind auf Viertelstunden gerundet. Pausen sind nicht abgezogen.
- Die Teammitglieder haben ihre Zeiten selbst gemeldet. Danach wurden sie mit den Commit-Zeiten im Repository abgeglichen.
- Merge-Commits sind getrennt aufgeführt, da sie nicht als fachliche Commits zählen.
- Jeder Commit kann über https://github.com/larskilchoer/alpineservice-portal/commit/ID geöffnet werden. Dabei wird ID durch die Kurz-ID ersetzt, zum Beispiel https://github.com/larskilchoer/alpineservice-portal/commit/d2a022b

## 2. Rollen

| Name | Rolle | Verantwortliche Dateien |
|---|---|---|
| Lars | Projektleitung, Git, Registry und Re-Deploy, Tests | `compose.yaml`, `README.md`, `docs/testkonzept.md`, `scripts/testlauf.sh` |
| Loran | API und API-Tests | `api/` |
| Gian | Datenbank, Persistenz, Backup und Restore | `db/init.sql`, `docs/backup-restore.md` |
| Ege | Web, Sicherheitskonzept und Sicherheitstests | `web/`, `docs/sicherheitskonzept.md` |
| Rahimi | Netzwerkschema, Monitoring, Ressourcen und Betrieb | `docs/netzwerkschema-logisch.png`, `docs/netzwerkschema-physisch.png`, `docs/betrieb-monitoring.md`, `scripts/monitor.sh` |
| Yemmi | Arbeitsjournal und Präsentation | `docs/arbeitsjournal.md` |
| Rodney | Präsentation und PowerPoint | `praesentation/` |

## 3. Termine und Zeitplan

| Datum | Inhalt |
|---|---|
| Sa 05.12.2026 | Gemeinsamer Start und Aufteilung der Aufgaben |
| Di 08.12.2026 | Frist der Teile und Besprechung des Zwischenstands |
| Mi 09.12. bis Fr 11.12.2026 | Integration der Teile |
| Sa 12.12.2026 | Tests und Zusammenführen der Branches |
| So 13.12.2026 | Probestörung und Probe 1 der Präsentation |
| Mo 14.12.2026 | Endkontrolle und Probe 2 der Präsentation |
| Di 15.12.2026 | Abgabe bis spätestens 17:00 |

### Gemeinsame Termine

| Datum | Zeit | Inhalt | Teilnehmende |
|---|---|---|---|
| Sa 05.12.2026 | 12:45 bis 15:00 | Aufgabe besprochen, Aufgaben aufgeteilt und mit der Arbeit begonnen | Lars, Loran, Gian, Ege und Rahimi. Yemmi und Rodney bis 13:00. |
| Di 08.12.2026 | 18:30 bis 21:00 | Zwischenstand besprochen | Lars, Loran, Gian und Rahimi. Ege, Yemmi und Rodney bis 20:00. |

## 4. Übersicht pro Person

| Person | Zeit total | Fachliche Commits | Merge-Commits |
|---|---|---|---|
| Lars | ca. 8 h 45 min | 17 | 10 |
| Loran | ca. 10 h 45 min | 3 | 0 |
| Gian | ca. 20 h 15 min | 4 | 0 |
| Ege | ca. 7 h 15 min | 7 | 0 |
| Rahimi | ca. 7 h 45 min | 8 | 2 |
| Yemmi | ca. 4 h 45 min | 3 | 0 |
| Rodney | ca. 3 h | 2 | 0 |

Die Zahl der Commits ist auf dem Stand vom 12.12.2026, 16:30 Uhr, inklusive der Branches, welche noch nicht gemergt sind. Am 14.12.2026 werden alle Commits nochmals gezählt und diese Tabelle nachgeführt.

## 5. Arbeitszeiten pro Person

### Lars

| Datum | Zeit | Dauer | Tätigkeit | Commits |
|---|---|---|---|---|
| Sa 05.12. | 12:45 bis 15:15 | 2 h 30 min | Gemeinsamer Start, Repository erstellt und Grundgerüst gepusht, Aufgaben pro Person verschickt, Team ins Repository eingeladen, Kommentare in compose.yaml überarbeitet, Vorgaben der Lehrperson geprüft | `647eae9` `e2da052` `048b688` `18f0cf3` `89af75b` |
| Di 08.12. | 18:30 bis 21:00 | 2 h 30 min | Zwischenstand besprochen, Pull Requests #1 bis #4 gemergt, Commits und Platzhalter geprüft, lokale Registry eingerichtet und getestet, erster Testlauf, Digests der Basisimages im README eingetragen, Struktur der Präsentation festgelegt | `e74de88` `3e752e5` `aa0d187` `bf02cb2` `dc2d389` `db1cb89`, Merges: `81b278e` `85b41e9` `0656c77` `4374965` `87e859a` |
| Mi 09.12. | 10:00 bis 11:00 | 1 h | Branches geprüft, Pull Requests #5 bis #7 gemergt, Testlauf mit 28 OK, Images in die Registry gepusht, Digests im README eingetragen, Testkonzept nachgetragen, Tests T04 und T18 durchgeführt | `286a04b` `b83d5c8` `a3a759c` `fd2d386` `9b16a24` `6b45712`, Merges: `01d3f08` `77982dc` `7c7ab9a` |
| Mi 09.12. | 13:30 bis 14:15 | 45 min | Abgaben von Ege und Rahimi entgegengenommen, Arbeitszeiten gesammelt und mit den Commits abgeglichen | keine |
| Sa 12.12. | in der Schule | 1 h | Entwurf der PowerPoint erstellt, Aufträge für Yemmi und Rodney erstellt | keine |
| Sa 12.12. | am Nachmittag | 1 h | Branches geprüft, Pull Requests #8 und #9 gemergt, Arbeitsjournal ergänzt | Merges: `241311f` `539d4b7` |
| Total | | 8 h 45 min | | 17 fachlich und 10 Merges |

### Loran

| Datum | Zeit | Dauer | Tätigkeit | Commits |
|---|---|---|---|---|
| Sa 05.12. | 12:45 bis 15:00 | 2 h 15 min | Gemeinsamer Start | keine |
| So 06.12. | 19:00 bis 23:00 | 4 h | Python-API erstellt und die Schnittstelle im README dokumentiert (Pull Request #4) | `06c0aca` `5bb249e` |
| Di 08.12. | 18:00 bis 22:30 | 4 h 30 min | Zwischenstand besprochen, Healthcheck korrigiert, API-Tests durchgeführt und dokumentiert (Pull Request #5) | `d2a022b` |
| Total | | 10 h 45 min | | 3 |

### Gian

| Datum | Zeit | Dauer | Tätigkeit | Commits |
|---|---|---|---|---|
| Sa 05.12. | 12:45 bis 15:00 | 2 h 15 min | Gemeinsamer Start | keine |
| Sa 05.12. | 16:00 bis 21:00 | 5 h | Dokumentationen und Quellen im Internet gesucht und gelesen | keine |
| So 06.12. | 13:00 bis 21:00 | 8 h | Dateien erstellt, Secrets eingerichtet und Docker-Befehle getestet | keine |
| Mo 07.12. | 18:00 bis 20:00 | 2 h | Dokumentationen gelesen, Arbeit vom Sonntag committet und gepusht (Pull Request #1) | `7bcb8fd` `6459182` |
| Di 08.12. | 18:30 bis 21:30 | 3 h | Zwischenstand besprochen, Git-Befehle ausgeführt, Commits geprüft, Backup-Anleitung bearbeitet (Pull Request #6) | `569aaa6` `715b95c` |
| Total | | 20 h 15 min | | 4 |

### Ege

| Datum | Zeit | Dauer | Tätigkeit | Commits |
|---|---|---|---|---|
| Sa 05.12. | 12:45 bis 15:00 | 2 h 15 min | Gemeinsamer Start, Web-Entwicklung | `728c1a3` `0d41caf` |
| So 06.12. | 18:00 bis 19:45 | 1 h 45 min | Sicherheitstests, Trivy, Sicherheitskonzept und Secrets (Pull Request #2) | `39da23b` `2cd44fb` `ee9b5f3` |
| Di 08.12. | 18:30 bis 20:00 | 1 h 30 min | Zwischenstand besprochen, GitHub kontrolliert | keine |
| Mi 09.12. | 12:00 bis 13:45 | 1 h 45 min | README Abschnitt 8, Integrationstests, Trivy-Scans, Screenshot und Dokumentation (Pull Request #9) | `6d45872` `3983ffa` |
| Total | | 7 h 15 min | | 7 |

### Rahimi

Diese Zeiten sind aus den Commit-Zeiten abgeleitet. Rahimi muss sie noch bestätigen.

| Datum | Zeit | Dauer | Tätigkeit | Commits |
|---|---|---|---|---|
| Sa 05.12. | 12:45 bis 15:00 | 2 h 15 min | Gemeinsamer Start | keine |
| So 06.12. | ca. 18:00 bis 19:30 | 1 h 30 min | offen (Pull Request #3) | `eff2300` `c724434` |
| Di 08.12. | 18:30 bis 21:00 | 2 h 30 min | Zwischenstand besprochen | keine |
| Di 08.12. | ca. 22:30 bis 23:30 | 1 h | README Abschnitte 6, 9 und 10, Adressierungstabelle und Netzwerkschemas (Pull Request #7) | `220d746` `fb06596` `6842859` `ce6b60f`, Merge: `75a9e27` |
| Mi 09.12. | ca. 12:00 bis 12:30 | 30 min | Netzwerkschemas korrigiert, Monitoring und UID-Prüfung dokumentiert (Pull Request #8) | `670475e` `08847a4`, Merge: `23cab96` |
| Total | | 7 h 45 min | | 8 fachlich und 2 Merges |

### Yemmi

| Datum | Zeit | Dauer | Tätigkeit | Commits |
|---|---|---|---|---|
| Sa 05.12. | 12:45 bis 13:00 | 15 min | Gemeinsamer Start | keine |
| Di 08.12. | 18:30 bis 20:00 | 1 h 30 min | Zwischenstand besprochen | keine |
| Mi 09.12. | nicht angegeben | ca. 45 min | Dem Team bei kleineren Sachen geholfen und das Projekt verbessert | keine |
| Do 10.12. | nicht angegeben | ca. 45 min | Anderen geholfen und Probleme im Projekt gelöst | keine |
| Fr 11.12. | nicht angegeben | ca. 45 min | Beim Projekt mitgeholfen und an der Präsentation gearbeitet | keine |
| Sa 12.12. | nicht angegeben | ca. 45 min | Das Projekt überprüft, dem Team geholfen und das Arbeitsjournal erstellt | `21c9ce3` `0d4fb27` `3ff492c` |
| Total | | 4 h 45 min | | 3 |

### Rodney

| Datum | Zeit | Dauer | Tätigkeit | Commits |
|---|---|---|---|---|
| Sa 05.12. | 12:45 bis 13:00 | 15 min | Gemeinsamer Start | keine |
| Di 08.12. | 18:30 bis 20:00 | 1 h 30 min | Zwischenstand besprochen | keine |
| Fr 11.12. | nicht angegeben | ca. 1 h | PowerPoint-Präsentation vorbereitet | keine |
| Sa 12.12. | 13:08 bis 13:22 | ca. 15 min | PowerPoint im Ordner praesentation hochgeladen. Die Zeit ist aus den Commit-Zeiten abgeleitet. | `7bde612` `790a748` |
| Total | | 3 h | | 2 |

## 6. Entscheidungen

- PostgreSQL ist die Datenbank, da wir es im Unterricht geübt haben und die Tabelle einfach ist.
- Die API ist in Python ohne Framework geschrieben, damit sie klein und einfach bleibt.
- Die API kann Tickets nur anzeigen und erstellen. Ändern und Löschen ist bewusst nicht eingebaut, damit das Projekt einfach bleibt.
- Eigene Images liegen in einer lokalen Registry auf localhost:5000 (registry:2.8.3), wie im Übungsauftrag 02.
- Der Trivy-Scan läuft über eine .tar-Datei und nicht über den Docker-Socket, da man mit dem Docker-Socket den ganzen Host steuern kann.
- Der Restore-Test läuft in eine separate Datenbank `alpineservice_restore`, damit die richtige Datenbank nicht überschrieben wird.
- Pull Requests werden mit "Create a merge commit" gemergt, damit jeder Commit mit Namen sichtbar bleibt.
- Die Demo wird in der Präsentation als Video gezeigt, welches Lars aufnimmt.
- Die Abgabe erfolgt als öffentliches GitHub-Repo. Das Repo wird erst am 15.12. öffentlich.
- Die Probestörung und Probe 1 vom 13.12. und Probe 2 vom 14.12. werden eingetragen.
- Am 14.12. werden die Commits nochmals gezählt und die Tabellen nachgeführt.
