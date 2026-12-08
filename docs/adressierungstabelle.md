# Adressierungstabelle

**Status:** Entwurf – Testumgebung Rahimi

| Gerät / Container | Netz | IP-Adresse | Subnetz | Gateway | DNS | Ports |
|---|---|---|---|---|---|---|
| Ubuntu VM (Rahimi) | NAT | 192.168.145.132 | 192.168.145.0/24 | 192.168.145.2 | 192.168.145.2 | 127.0.0.1:8080 (Soll) |
| docker0 | Standard-Bridge | 172.17.0.1 | 172.17.0.0/16 | – | – | – |
| web | frontend | Offen | Offen | Offen | Docker-DNS | 8080/tcp |
| api | frontend | Offen | Offen | Offen | Docker-DNS | 8000/tcp |
| api | backend | Offen | Offen | Offen | Docker-DNS | 8000/tcp |
| db | backend | Offen | Offen | Offen | Docker-DNS | 5432/tcp |

Die IP-Adressen der Ubuntu-VM und der Standard-Bridge stammen aus der Testumgebung von Rahimi. Die Container-IP-Adressen, Subnetze und Gateways der Projektnetzwerke werden nach dem Start der Anwendung auf der Ziel-VM von Lars ermittelt.

Die interne Namensauflösung erfolgt über Docker-DNS. Die Container-IP-Adressen werden dynamisch vergeben. Nur der Web-Service veröffentlicht einen Port auf der Loopback-Adresse der Ubuntu-VM.