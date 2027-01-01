# OpenVPN for users (IR router)

[فارسی](../fa/OPENVPN.md)

Users connect to the Iran router. Domestic destinations leave in Iran, everything else goes through the tunnels.

| Item | Value |
| --- | --- |
| Port | UDP 1194 |
| Login | user name and password |
| Speed | 1 Mbit/s each way, per user |
| Sessions | one per user name |
| Addresses | 10.251.0.0/24 |
| Access | Internet and DNS only; no router management, no private networks |

## Install
Import [80-ir-openvpn.rsc](../../deployment/install/80-ir-openvpn.rsc) after `00-settings.rsc`. Then copy
[openvpn-client.ovpn.example](../../deployment/openvpn-client.ovpn.example), set the router address and paste the CA.

## Add a user (WinBox)
`PPP` > `Secrets` > `+`: Name, Password, Service `ovpn`, Profile `ovpn-users`.
Connected users: `PPP` > `Active Connections`. Usage: `Queues` > `Simple Queues`.

## Checked on 2027-01-01 (RouterOS 7.13.3)
With a temporary client behind the IR router: foreign exit on the UN router, domestic route direct, about 0.94 Mbit/s
each way, router management and LAN blocked from inside the tunnel. The owner connected once from an outside network.

## Limits
- `netmask=24` is needed; with 30 the client connects but its routes are not added.
- IPv4 only.
- The service is open to the Internet: use strong passwords and upgrade RouterOS (7.23.6 or later).
- The install file has not been run on a clean router.

## Remove
Disable the server (`/interface ovpn-server server set enabled=no`) and delete the entries commented `OVPN...`,
the pool, the profile and the two certificates.
