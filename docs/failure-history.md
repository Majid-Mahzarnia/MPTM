> **Historical (2026-12-26):** describes the removed V4.1 design. Current design: [README](../README.md).

# Failure and corrective-action history
[فارسی — تاریخچه شکست‌ها و اصلاح](fa/FAILURES.md)

![Failures and fixes](diagrams/failures-en.svg)

This is sanitized reconstruction from observed operator results, not raw router logs or undocumented guarantees.

## Transport candidates
| Candidate | Observed outcome | Decision |
|---|---|---|
| IPIP | protocol 4 TX, no RX | Removed |
| EoIP | GRE TX, no RX | Removed |
| WireGuard | UDP 51820/443 no handshake | Removed |
| GRE | 60/60 initial DF1476, ~100ms; historical reboot recovered | Retained, not a protected lane |
| L2TPv2 | 75/75 mean87.779ms, later 30% loss | Retained, plaintext |
| L2TPv3 UDP | 75/75 mean88.520ms, later 20–40% loss | Retained, plaintext |
| L2TPv3 IP | 115/115 DF1450 mean98.842ms | Retained, plaintext |
| VXLAN | VNI104/UDP4789, intermittent loss up to50%; UDP8472/fast-path change did not resolve | Retained, plaintext |
| 6to4/IPIPv6 | Outer IPv6 worked, inner IPv4 failed | Removed, IPv6 disabled |
| PPTP | TCP established, PPP/GRE failed | Removed |
| Native SSH L3 | TCP forwarding is not L3; native TUN/TAP unverified | BLOCKED |
| OpenVPN | TLS handshake timeout UDP/TCP | Disabled |
| IPsec | IKE/SA initially established but GRE error22 | Peer /32 via WAN fixed; 5/5 mean90.58ms; last prior probe down |
| SSTP | 60/60 DF1450 AES256, later degraded after reboot | Encrypted primary retained |

Historical scoped require-policy drops, ICMP failover and blackhole observations are not full LAN leak captures. See [older tunnel history](tunnel-test-history.md).

## 24 December failure → fix
1. **TCP timeout despite DNS/ping:** IR generic masquerade changed LAN traffic to tunnel source; UN then forwarded private source on WAN. Sniffer demonstrated path. Scoped NO-INTERSITE-NAT before generic masquerade preserved LAN source; UN SNAT restored HTTPS 200.
2. **All traffic through UN:** domestic CIDR list was empty. Verified two HTTPS datasets and mathematical interval intersection instead of exact CIDR strings; 1,980 entries, 10,840,576 addresses. Domestic broker HTTP 200 and counters verified. V2 no-change LKG and 6h updater verified; changed-generation interruption untested.
3. **V1 controller reset:** global Heartbeat not visible in scheduler context, Watchdog killed worker every 5s. TTL15s address-list marker substituted; isolated probes and authenticated OSPF, shadow test and manual ACK successful.
4. **V2/V3 apply/renewal:** V2 invalid HAProxy route pairing due to table filter; V3 unique-comment apply corrected it, but repeated fail-closed renewal/SIGNAL LOST led to Agent DNS and MCP timeouts. Safe-Static recovered service.
5. **V4:** same-lane two-token overlap, fresh matching ACK and live proof, independent Watchdog and Kill Switch. Controlled SSTP probe disable triggered IPsec ACK40–47; timed rollback and SSTP token wrap31→16 verified. Physical failure/no-leak captures not accepted.
6. **V4 reboot:** UN recovered in 61s. IR worker and Tunnel Manager started, but Health-Select retained BLACKHOLE although Netwatch metrics healthy later.
7. **V4.1:** local counters instead of external global; stage observed SSTP for 13 consecutive observations. Early boot still stalled, restart worker only when probes ready gave HEALTH=SSTP in10s, ACK17 and18. Inner RouterOS startup behavior not isolated; practical dependency verified.
8. **Startup Gate:** uptime≥60s and enabled, up, completed health/internet probes on a protected lane. Watchdog remained fail-closed until startup; IR Master 13:09:42, Health 13:09:52, ACK17 13:10:23; Agent HTTP200, MCP OK after initial timeout at13:12:21. IR recovery107s. See [acceptance](acceptance-matrix.md).

Lessons: transport up is not application success, IKE SA is not proof of GRE data path, readiness matters after cold boot, static fallback is recovery not evidence of dynamic success. Distinguish offline model, observed application traffic and no-leak capture; do not make unsupported guarantees.
