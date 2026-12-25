> **Historical (2026-12-26):** describes the removed V4.1 design. Current design: [README](../README.md).

<div dir="ltr" align="left">

[فارسی / Persian](fa/DEPLOYMENT.md)

# Latest deployment checkpoint — 2026-12-24 Tehran
Supersedes earlier static-only checkpoint. Source: sanitized operator terminal observations, not a byte-for-byte export of the complete routers.

| Component | State |
|---|---|
| IR RouterOS | 7.13.3 x86; Master V4.1, Startup Gate enabled, Watchdog running |
| UN RouterOS | 7.13.4 x86; Return V4, Watchdog running |
| Current protected route | SSTP; both directional routes and HAProxy return active following reboot |
| IPsec | Earlier GRE-over-IPsec endpoint repair and controlled route switch passed; later pre-final-reboot internet and health probes down; current status unverified |
| LAN / DNS | 192.168.176.0/24; gateway/router DNS .254; Agent .108, Atlas .109, other host .110; no untrusted direct public DNS fallback |
| Foreign route | IR FOREIGN table to selected protected lane; UN main return to LAN; HAProxy return IR main to 172.30.100.0/24 |
| Kill switch | Independent distance-254 blackholes, watchdog fail-closed; observed at reboot, no full all-tunnel leak capture |
| NAT | IR LAN foreign routing bypasses generic intersite masquerade; UN source NAT on WAN. Domestic approved LAN traffic NATs to IR WAN. |
| Country database | 1,980 validated IPv4 CIDRs (10,840,576 addresses), LKG count 1,980, six-hour MPTM-DB-Updater-V2 scheduler enabled |
| HAProxy | UN 172.30.100.2:8443, public 443 DNAT was observed enabled; external HAProxy application/TLS after final release not independently confirmed |
| Services | Expected external IP verified privately; Mofid HTTP/2 200; hosted MCP test_connection OK at 13:12:21 after one timeout |

Both routers returned automatically after separate reboots. Rollback scheduler remained disabled; worker startup, ACK selection/renewal, and active route state were read directly. See [acceptance](acceptance-matrix.md) for precise timings and NOT TESTED items.

## Addressing and roles
| Tunnel | IR peer | UN peer | Priority distance | Protected data? |
|---|---|---|---:|---|
| SSTP | 10.250.0.45 | 10.250.0.46 | 10 | Yes, TLS/PPP |
| GRE over IPsec | 10.250.0.61 | 10.250.0.62 | 15 | Yes, policy require |
| L2TPv3 IP | 10.250.0.53 | 10.250.0.54 | 20 | No |
| GRE | 10.250.0.5 | 10.250.0.6 | 30 | No |
| L2TPv2 | 10.250.0.21 | 10.250.0.22 | 40 | No |
| L2TPv3 UDP | 10.250.0.25 | 10.250.0.26 | 50 | No |
| VXLAN | 10.250.0.13 | 10.250.0.14 | 60 | No |

IR server/responder and UN client/initiator where protocol has roles, symmetric GRE/VXLAN otherwise. WAN endpoints, public ports used for private management, WAN gateways, secrets, certificate fingerprints and machine-specific MACs must be set privately, not copied from logs.

</div>
