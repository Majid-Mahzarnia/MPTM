> **Historical (2026-12-26):** describes the removed V4.1 design. Current design: [README](../README.md).

<div dir="ltr" align="left">

[فارسی / Persian](fa/DEPLOYMENT.md)

# Implementation inventory (current + known historical details)

## RouterOS baseline
IR 7.13.3 x86, UN 7.13.4 x86. No upgrade approved. NTP synced, IPv6 disabled, IR direct management and UN management independent. Previous backups exist on routers; encrypted/off-device restore is **not tested**. Both WAN on ether1, IR LAN on ether2. Production users may choose other private IP ranges; all matching rules and token tables must be adjusted together and validated.

## Tunnel settings
SSTP IR server/private CA with verified UN client, TLS1.2, certificate/address verification, MSCHAP2, keepalive5, MTU/MRU1450. GRE over IPsec: IR passive IKE2 responder, UN initiator; profile 8h, DPD10s/3, NAT traversal; proposal ESP AES128-GCM, PFS MODP2048, lifetime30m. GRE bridge loopback .33 IR /.34 UN, exact peer endpoint /32 via each WAN gateway (use PRIVATE variables, not public repo); reciprocal required IPsec policies, GRE MTU1420, no fast-path, scoped output and input GRE IPsec-policy=none drops. Ordinary GRE MTU1476, keepalive1s,3; VXLAN VNI104, UDP4789, MTU1450; L2TP versions 2/v3-IP/v3-UDP MTU/MRU1450, no default route; plaintext paths are not eligible for protected data.

## Routing, split and NAT
- Explicit protected route set: IR MPTM-FOREIGN-SSTP/IPSEC in FOREIGN; IR MPTM-HAPROXY-RETURN-SSTP/IPSEC to 172.30.100.0/24 main; UN MPTM-RETURN-SSTP/IPSEC to 192.168.176.0/24 main. Unique comments; gateway peer IP; check-gateway=ping.
- Same three families for other tunnels retained but blocked from protected selection; blackholes distance 254 always enabled.
- LAN prerouting rules must preserve inbound connection-return marks first; accept local, LAN, HAProxy, then enforce forced tunnel, foreign DNS, domestic DNS, manual authorized direct, verified domestic CIDR list, default mark FOREIGN. A managed filter must block unauthorized direct WAN egress. Never add a generic bypass around kill switch.
- IR MPTM-NO-INTERSITE-NAT: chain srcnat, src-address 192.168.176.0/24, routing-mark FOREIGN, action accept before generic masquerade. Domestic NAT only approved domestic/manual entries via ether1. UN MPTM-FOREIGN-EGRESS private LAN via ether1, src-nat to private configuration WAN address.
- Keep existing router DNS guards and lookup-only rules; foreign public resolver traffic only protected route, no direct DNS fallback. Domain database and domestic resolver failover remain incomplete.

## Health / control
Netwatch MPTM-HEALTH-* per peer/source, interval5s; MPTM-INTERNET-* in isolated MPTM-PROBE-* tables, interval15s, foreign test target configurable, restricted source NAT for probes. Three fresh good/two fresh bad, tunnel loss threshold 20%, RTT≤250ms tunnel/≤300ms internet; stale counters 15s/45s reject. No plaintext data fallback. IR V4.1 uses per-worker local scalars; Gate only launches when uptime≥60s and valid protected probe pair completed. Scheduler starts workers in 5s polling; Watchdog detects missing/suspended worker and TTL heartbeat; protected fail-closed reset. OSPF authenticated SHA256, key configured privately, MPTM-CONTROL only; token address ranges IR 10.250.1.0/25 and UN 10.250.2.0/25, index×16+sequence. V4 only accepts 16–47 tokens (SSTP 16–31; IPsec 32–47). Master quiet25s, Return quiet18s; renew12s, pending22s, Master lease40s, Return55s, live peer ping proof every4s and loss12s fail-closed. Two compatible same-lane tokens during renewal are normal; absence/conflict or stale proof fail closed.

## Database
Sources HTTPS certificate verification: ipverse/country-ip-blocks country/ir/ipv4-aggregated.txt and aminvakil/ir-ip-list ipv4.txt. Exact CIDR-string intersection would discard valid partial overlaps; use mathematical interval intersection. Two sources share allocation origins, not wholly independent. Validated coverage 10,840,576 addresses, 1,980 entries. Lists MPTM-DIRECT-ALLOWED, MPTM-IR-DB-STAGE, MPTM-IR-DB-LKG, MPTM-IR-DB-LKG-NEXT. Native V2 tests source validity/coverage/divergence and managed labels; no-change execution verified, changed-generation not tested. Scheduler 6h. Historical V2 installer retained separately in docs/historical, **do not run blindly**; unfinished transactions currently stop rather than proving automatic restoration. No raw third-party IP list redistribution, no runtime GitHub dependency.

## Publishing
UN HAProxy container 3.2-alpine, bridge 172.30.100.1, container .2, TCP listener8443, DNAT public443 to container8443. TLS SNI passthrough to private backends, no application termination on RouterOS. [Generic HAProxy template](../deployment/haproxy.cfg). Backend TLS verification/availability from external clients must be accepted separately.

</div>
