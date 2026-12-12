# Adressierungstabelle

Diese Tabelle hat Rahimi erstellt. Die Werte stammen von der VM von Lars und haben den Stand vom 08.12.2026.

## 1. Host und virtuelle Maschine

| Gerät / Schnittstelle | Netz | IP-Adresse | Subnetz | Gateway | DNS |
|---|---|---|---|---|---|
| Windows-Host (LAPTOP-TOCBPF1F) | LAN | 192.168.1.197 | 192.168.1.0/24 | 192.168.1.1 | 192.168.1.1 |
| Router | LAN | 192.168.1.1 | 192.168.1.0/24 | - | - |
| Host-Adapter VMnet8 | NAT | 192.168.10.1 | 192.168.10.0/24 | - | - |
| VMware NAT-Gateway | NAT | 192.168.10.2 | 192.168.10.0/24 | - | - |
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
| api | frontend | 172.18.0.2 | 172.18.0.0/16 | 172.18.0.1 | Docker-DNS | 8000/tcp | - |
| api | backend | 172.19.0.3 | 172.19.0.0/16 | 172.19.0.1 | Docker-DNS | 8000/tcp | - |
| db | backend | 172.19.0.2 | 172.19.0.0/16 | 172.19.0.1 | Docker-DNS | 5432/tcp | - |

## 4. Lokaler Zugriff

| Dienst | Adresse | Status |
|---|---|---|
| Web-Portal | http://127.0.0.1:8080 | Container healthy |
| Lokale Registry | 127.0.0.1:5000 | Container läuft |

## 5. Hinweise

Die IP-Adressen der Container und die Namen der Bridge-Schnittstellen sind Beispielwerte vom 08.12.2026. Sie können sich ändern, wenn die Container oder die Netze neu erstellt werden. Die Container finden sich über das DNS von Docker mit den Servicenamen web, api und db. Welcher Service in welchem Netz ist und warum, steht im README in Abschnitt 1.

## 6. Quellen

- [Netzwerkdaten der Zielumgebung Lars](../evidence/netzwerk-zielumgebung_lars.txt)
- [Docker-Compose-Konfiguration](../compose.yaml)
- [Physisches Netzwerkschema](netzwerkschema-physisch.png)
- [Logisches Netzwerkschema](netzwerkschema-logisch.png)
