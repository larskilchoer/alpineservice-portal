# Adressierungstabelle

**Projekt:** AlpineService Portal  
**Umgebung:** Zielumgebung Lars  
**Stand:** 08.12.2026

## 1. Host und virtuelle Maschine

| Gerät / Schnittstelle | Netz | IP-Adresse | Subnetz | Gateway | DNS |
|---|---|---|---|---|---|
| Windows-Host (LAPTOP-TOCBPF1F) | LAN | 192.168.1.197 | 192.168.1.0/24 | 192.168.1.1 | 192.168.1.1 |
| Router | LAN | 192.168.1.1 | 192.168.1.0/24 | – | – |
| Host-Adapter VMnet8 | NAT | 192.168.10.1 | 192.168.10.0/24 | – | – |
| VMware NAT-Gateway | NAT | 192.168.10.2 | 192.168.10.0/24 | – | – |
| Ubuntu-VM (ubuntu-m169) | NAT | 192.168.10.142 | 192.168.10.0/24 | 192.168.10.2 | 192.168.10.2 |

## 2. Docker-Netzwerke

| Netzwerk | Schnittstelle | Subnetz | Gateway / Bridge-IP | Internal | Status |
|---|---|---|---|---|---|
| Standard-Bridge | docker0 | 172.17.0.0/16 | 172.17.0.1 | false | DOWN |
| alpineservice_frontend | br-f07a5184042f | 172.18.0.0/16 | 172.18.0.1 | false | UP |
| alpineservice_backend | br-7e3ca8f583b4 | 172.19.0.0/16 | 172.19.0.1 | true | UP |

## 3. Container und Ports

| Service | Netz | IP-Adresse | Subnetz | Bridge-IP | DNS | Container-Port | Host-Port |
|---|---|---|---|---|---|---|---|
| web | frontend | 172.18.0.3 | 172.18.0.0/16 | 172.18.0.1 | Docker-DNS | 8080/tcp | 127.0.0.1:8080 |
| api | frontend | 172.18.0.2 | 172.18.0.0/16 | 172.18.0.1 | Docker-DNS | 8000/tcp | – |
| api | backend | 172.19.0.3 | 172.19.0.0/16 | 172.19.0.1 | Docker-DNS | 8000/tcp | – |
| db | backend | 172.19.0.2 | 172.19.0.0/16 | 172.19.0.1 | Docker-DNS | 5432/tcp | – |

## 4. Lokaler Zugriff

| Dienst | Adresse | Status |
|---|---|---|
| Web-Portal | http://127.0.0.1:8080 | Container healthy |
| Lokale Registry | 127.0.0.1:5000 | Geplant |

## 5. Technische Hinweise

Die Netzwerkdaten stammen aus der Zielumgebung von Lars. Die Container-IP-Adressen und Bridge-Schnittstellen sind Beispielwerte vom 08.12.2026 und können sich beim Neuerstellen der Container oder Netzwerke ändern.

Die interne Namensauflösung erfolgt über Docker-DNS mit den Servicenamen web, api und db.

Der Web-Service ist nur mit dem Frontend-Netz verbunden. Die API ist mit dem Frontend- und Backend-Netz verbunden. Die Datenbank befindet sich ausschliesslich im internen Backend-Netz.

Web und Datenbank haben kein gemeinsames Netzwerk. Die Bridge-IP des internen Backend-Netzes ermöglicht keinen direkten Internetzugang.

Nur der Web-Service veröffentlicht innerhalb der Compose-Anwendung einen Host-Port. Der Zugriff erfolgt lokal innerhalb der Ubuntu-VM über http://127.0.0.1:8080.

## 6. Quellen

- [Netzwerkdaten der Zielumgebung Lars](../evidence/netzwerk-zielumgebung_lars.txt)
- [Docker-Compose-Konfiguration](../compose.yaml)
- [Physisches Netzwerkschema](netzwerkschema-physisch.png)
- [Logisches Netzwerkschema](netzwerkschema-logisch.png)
