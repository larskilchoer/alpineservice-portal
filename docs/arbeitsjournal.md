# Arbeitsjournal AlpineService Portal

## 1. Hinweise

Die Zeiten sind auf Viertelstunden gerundet, und die Pausen sind nicht abgezogen. Die Teammitglieder haben ihre Zeiten selbst gemeldet. Danach wurden sie mit den Commit-Zeiten im Repository abgeglichen. Die Merge-Commits sind getrennt aufgeführt, da sie nicht als fachliche Commits zählen.

Jeder Commit kann über https://github.com/larskilchoer/alpineservice-portal/commit/ID geöffnet werden. Dabei wird ID durch die Kurz-ID ersetzt, zum Beispiel https://github.com/larskilchoer/alpineservice-portal/commit/d2a022b

## 2. Rollen

Die Rollen und die Dateien pro Person stehen im README in Abschnitt 11.

## 3. Termine und Zeitplan

| Datum | Inhalt |
|---|---|
| Sa 05.12.2026 | Gemeinsamer Start und Aufteilung der Aufgaben |
| Di 08.12.2026 | Frist der Teile und Besprechung des Zwischenstands |
| Mi 09.12. bis Fr 11.12.2026 | Integration der Teile |
| Sa 12.12.2026 | Tests und Zusammenführen der Branches |
| So 13.12.2026 | Probestörung und Probe 1 der Präsentation. Dieser Termin fand nicht statt. |
| Mo 14.12.2026 | Endkontrolle und Probe 2 der Präsentation. Das Repo haben wir bereits an diesem Tag abgegeben. |
| Di 15.12.2026 | Abgabe bis spätestens 17:00 |

### Gemeinsame Termine

| Datum | Zeit | Inhalt | Teilnehmende |
|---|---|---|---|
| Sa 05.12.2026 | 12:45 bis 15:00 | Aufgabe besprochen, Aufgaben aufgeteilt und mit der Arbeit begonnen | Lars, Loran, Gian, Ege und Rahimi. Yemmi und Rodney bis 13:00. |
| Di 08.12.2026 | 18:30 bis 21:00 | Zwischenstand besprochen | Lars, Loran, Gian und Rahimi. Ege, Yemmi und Rodney bis 20:00. |

## 4. Übersicht pro Person

| Person | Zeit total | Fachliche Commits | Merge-Commits |
|---|---|---|---|
| Lars | ca. 16 h 45 min | 28 | 16 |
| Loran | ca. 13 h 45 min | 6 | 0 |
| Gian | ca. 20 h 15 min | 4 | 0 |
| Ege | ca. 7 h 15 min | 7 | 0 |
| Rahimi | ca. 8 h 45 min | 9 | 2 |
| Yemmi | ca. 4 h 45 min | 4 | 0 |
| Rodney | ca. 3 h | 3 | 0 |

Die Zahl der Commits ist auf dem Stand vom 14.12.2026, 12:00 Uhr, und wurde mit `git shortlog -sn --all` gezählt. Lars erscheint dabei unter zwei Namen, als "Lars Kilchoer" für Commits aus der VM und als "Lars Kilchör" für Commits über GitHub. Der letzte Commit von Lars, auf welchen der Tag `v1.0.0` zeigt, ist mitgezählt. Bei Yemmi ist der Commit `78cc503` nicht mitgezählt, da er keine Änderung enthält. Bei Lars ist der Commit `60fd5db` nicht mitgezählt, da die Dateien dabei im falschen Ordner gelandet sind und mit dem nächsten Commit verschoben wurden. Bei Yemmi und Rodney fehlt die Zeit vom 14.12.2026, da sie nicht angegeben wurde.

## 5. Arbeitszeiten pro Person

### Lars

| Datum | Zeit | Dauer | Tätigkeit | Commits |
|---|---|---|---|---|
| Sa 05.12. | 12:45 bis 15:15 | 2 h 30 min | Gemeinsamer Start, Repository erstellt und Grundgerüst gepusht, Aufgaben pro Person verschickt, Team ins Repository eingeladen, Kommentare in compose.yaml überarbeitet, Vorgaben der Lehrperson geprüft | `647eae9` `e2da052` `048b688` `18f0cf3` `89af75b` |
| Di 08.12. | 18:30 bis 21:00 | 2 h 30 min | Zwischenstand besprochen, Pull Requests #1 bis #4 gemergt, Commits und Platzhalter geprüft, lokale Registry eingerichtet und getestet, erster Testlauf, Digests der Basisimages im README eingetragen, Struktur der Präsentation festgelegt | `e74de88` `3e752e5` `aa0d187` `bf02cb2` `dc2d389` `db1cb89`, Merges: `81b278e` `85b41e9` `0656c77` `4374965` `87e859a` |
| Mi 09.12. | 10:00 bis 11:00 | 1 h | Branches geprüft, Pull Requests #5 bis #7 gemergt, Testlauf mit 28 OK, Images in die Registry gepusht, Digests im README eingetragen, Testkonzept nachgetragen, Tests T04 und T18 durchgeführt | `286a04b` `b83d5c8` `a3a759c` `fd2d386` `9b16a24` `6b45712`, Merges: `01d3f08` `77982dc` `7c7ab9a` |
| Mi 09.12. | 13:30 bis 14:15 | 45 min | Abgaben von Ege und Rahimi entgegengenommen, Arbeitszeiten gesammelt und mit den Commits abgeglichen | keine |
| Sa 12.12. | 12:00 bis 13:00 | 1 h | In der Schule den Entwurf der PowerPoint und die Aufträge für Yemmi und Rodney erstellt | keine |
| Sa 12.12. | 16:00 bis 21:15 | 5 h 15 min | Pull Requests #8 bis #11 gemergt, Arbeitsjournal ergänzt, Demo-Video aufgenommen, PowerPoint überarbeitet, Texte im Repo vereinheitlicht, alle Tests wiederholt, das Projekt nach den Bewertungskriterien geprüft, postgres mit dem Digest festgelegt, das Testskript verbessert und die Doku angepasst | `29c4e67` `681631f` `4dd56cc` `fb5823c` `007b131` `d2b744c` `13a3fb9` `d053578` `689c071`, Merges: `241311f` `539d4b7` `d3833d8` `4b6b149` |
| Sa 12.12. | 23:45 bis 00:30 | 45 min | T19 von Loran geprüft, Pull Request #12 gemergt, T19 im Testkonzept eingetragen und die Branches nachgeführt | `f905970`, Merge: `9591c92` |
| So 13.12. | 16:15 bis 16:45 | 30 min | Sprechzeiten pro Folie festgelegt und eine Frage zur Störung an die Lehrperson vorbereitet | keine |
| Mo 14.12. | 09:30 bis 12:00 | 2 h 30 min | Fazit der PowerPoint und Arbeitsjournal für Rodney und Yemmi vorbereitet, Pull Requests #13 bis #15 geprüft und gemergt, Arbeitsjournal und Störungsprotokoll abgeschlossen, Rückmeldung der Lehrperson zur Störung eingetragen und die Abgabe vorbereitet | `60fd5db` und der Commit mit dem Tag `v1.0.0`, Merges: `22026de` `2efbdbc` `627d735` |
| Total | | 16 h 45 min | | 28 fachlich und 16 Merges |

### Loran

| Datum | Zeit | Dauer | Tätigkeit | Commits |
|---|---|---|---|---|
| Sa 05.12. | 12:45 bis 15:00 | 2 h 15 min | Gemeinsamer Start | keine |
| So 06.12. | 19:00 bis 23:00 | 4 h | Python-API erstellt und die Schnittstelle im README dokumentiert (Pull Request #4) | `06c0aca` `5bb249e` |
| Di 08.12. | 18:00 bis 22:30 | 4 h 30 min | Zwischenstand besprochen, Healthcheck korrigiert, API-Tests durchgeführt und dokumentiert (Pull Request #5) | `d2a022b` |
| Sa 12.12. | 17:30 bis 18:10 | 45 min | Installation nach dem README auf einem neuen Host getestet und dokumentiert (T19) | `a59b803` |
| Sa 12.12. | 21:00 bis 23:20 | 2 h 15 min | T19 auf einem neuen Git-Clone wiederholt, die Container neu erstellt, den Healthcheck und die Tickets geprüft und den Nachweis hochgeladen | `4f415a6` |
| So 13.12. | nicht angegeben | nicht angegeben | T19 mit dem aktuellen Stand von main wiederholt (Pull Request #12). Der Commit ist von 00:10 Uhr. | `b682a85` |
| Total | | 13 h 45 min | | 6 |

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

Diese Zeiten sind aus den Commit-Zeiten und den Nachweisen abgeleitet. Rahimi hat sie bestätigt.

| Datum | Zeit | Dauer | Tätigkeit | Commits |
|---|---|---|---|---|
| Sa 05.12. | 12:45 bis 15:00 | 2 h 15 min | Gemeinsamer Start | keine |
| So 06.12. | ca. 18:00 bis 19:30 | 1 h 30 min | offen (Pull Request #3) | `eff2300` `c724434` |
| Di 08.12. | 18:30 bis 21:00 | 2 h 30 min | Zwischenstand besprochen | keine |
| Di 08.12. | ca. 22:30 bis 23:30 | 1 h | README Abschnitte 6, 9 und 10, Adressierungstabelle und Netzwerkschemas (Pull Request #7) | `220d746` `fb06596` `6842859` `ce6b60f`, Merge: `75a9e27` |
| Mi 09.12. | ca. 12:00 bis 12:30 | 30 min | Netzwerkschemas korrigiert, Monitoring und UID-Prüfung dokumentiert (Pull Request #8) | `670475e` `08847a4`, Merge: `23cab96` |
| Mo 14.12. | ca. 10:00 bis 11:00 | 1 h | Netzwerke und Monitoring mit dem Stand f905970 erneut geprüft und in `docs/betrieb-monitoring.md` dokumentiert (Pull Request #13) | `3f14129` |
| Total | | 8 h 45 min | | 9 fachlich und 2 Merges |

### Yemmi

| Datum | Zeit | Dauer | Tätigkeit | Commits |
|---|---|---|---|---|
| Sa 05.12. | 12:45 bis 13:00 | 15 min | Gemeinsamer Start | keine |
| Di 08.12. | 18:30 bis 20:00 | 1 h 30 min | Zwischenstand besprochen | keine |
| Mi 09.12. | nicht angegeben | ca. 45 min | Dem Team bei kleineren Sachen geholfen und das Projekt verbessert | keine |
| Do 10.12. | nicht angegeben | ca. 45 min | Anderen geholfen und Probleme im Projekt gelöst | keine |
| Fr 11.12. | nicht angegeben | ca. 45 min | Beim Projekt mitgeholfen und an der Präsentation gearbeitet | keine |
| Sa 12.12. | nicht angegeben | ca. 45 min | Das Projekt überprüft, dem Team geholfen und das Arbeitsjournal erstellt | `21c9ce3` `0d4fb27` `3ff492c` |
| Mo 14.12. | nicht angegeben | nicht angegeben | Arbeitsjournal bis zum 14.12. nachgeführt und hochgeladen (Pull Request #15). Der erste Commit enthält keine Änderung. | `78cc503` `bf2ad03` |
| Total | | 4 h 45 min ohne Mo 14.12. | | 4 |

### Rodney

| Datum | Zeit | Dauer | Tätigkeit | Commits |
|---|---|---|---|---|
| Sa 05.12. | 12:45 bis 13:00 | 15 min | Gemeinsamer Start | keine |
| Di 08.12. | 18:30 bis 20:00 | 1 h 30 min | Zwischenstand besprochen | keine |
| Fr 11.12. | nicht angegeben | ca. 1 h | PowerPoint-Präsentation vorbereitet | keine |
| Sa 12.12. | 13:08 bis 13:22 | ca. 15 min | PowerPoint im Ordner praesentation hochgeladen. Die Zeit ist aus den Commit-Zeiten abgeleitet. | `7bde612` `790a748` |
| Mo 14.12. | nicht angegeben | nicht angegeben | PowerPoint mit dem ergänzten Fazit auf Folie 15 hochgeladen (Pull Request #14) | `0ea58a8` |
| Total | | 3 h ohne Mo 14.12. | | 3 |

## 6. Entscheidungen

- PostgreSQL ist die Datenbank, da wir es im Unterricht geübt haben und die Tabelle einfach ist.
- Die API ist in Python ohne Framework geschrieben, damit sie klein und einfach bleibt.
- Die API kann Tickets nur anzeigen und erstellen. Ändern und Löschen ist bewusst nicht eingebaut, damit das Projekt einfach bleibt.
- Eigene Images liegen in einer lokalen Registry auf localhost:5000 (registry:2.8.3), wie im Übungsauftrag 02.
- Der Trivy-Scan läuft über eine .tar-Datei und nicht über den Docker-Socket, da man mit dem Docker-Socket den ganzen Host steuern kann.
- Der Restore-Test läuft in eine separate Datenbank `alpineservice_restore`, damit die richtige Datenbank nicht überschrieben wird.
- Pull Requests werden mit "Create a merge commit" gemergt, damit jeder Commit mit Namen sichtbar bleibt.
- Die Demo wird in der Präsentation als Video gezeigt, welches Lars am 12.12.2026 aufgenommen hat.
- Das Image von postgres ist in der `compose.yaml` mit dem Digest festgelegt, da der Tag `17-alpine` während des Projekts auf ein anderes Image umgestellt wurde.
- Wir haben die Lehrperson gefragt, wie wir die Störungsanalyse machen sollen. Laut ihrer Rückmeldung vom 14.12.2026 ist keine eigene Störung nötig. Das Störungsprotokoll bleibt deshalb eine Vorlage für den Betrieb.
- Die Abgabe erfolgt als öffentliches GitHub-Repo. Das Repo wird am 14.12.2026 nach dem letzten Commit öffentlich gemacht.
