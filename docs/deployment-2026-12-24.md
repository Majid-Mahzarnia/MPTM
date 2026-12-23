# Deployment checkpoint — 2026-12-24
Operator reports Agent connectivity and DNS working. This is a reconstructed checkpoint, not a live router export or full production acceptance.
## Platform
IR RouterOS 7.13.3 x86, 4 CPU, 1952 MiB RAM; UN 7.13.4 x86, 2 CPU, 1952 MiB RAM. Both 5.9 GiB disk. No upgrade or extra compute. IR responder/controller; UN initiator/egress. WAN addresses and gateways intentionally omitted. IPv6 disabled on routers. NTP Asia/Tehran. Preserve UN SSH and WinBox access.
## Topology
IR ether1 WAN, ether2 LAN 192.168.176.254/24. Agent 192.168.176.108, Atlas 192.168.176.109, HTTPS 443. Agent gateway and DNS 192.168.176.254. UN ether1 WAN; HAProxy bridge 172.30.100.1/24, VETH 172.30.100.2. No intersite NAT. UN source NAT LAN traffic to its WAN IP.
## Tunnel inventory
| Path | IR | UN | MTU | Distance | Historical result |
|---|---|---|---|---|---|---|
| SSTP |10.250.0.45|10.250.0.46|1450|10|PASS then degraded |
| GRE over IPsec |10.250.0.61|10.250.0.62|1420|15|PASS |
| L2TPv3 IP |10.250.0.53|10.250.0.54|1450|20|PASS |
| GRE |10.250.0.5|10.250.0.6|1476|30|PASS |
| L2TPv2 |10.250.0.21|10.250.0.22|1450|40|intermittent loss |
| L2TPv3 UDP |10.250.0.25|10.250.0.26|1450|50|intermittent loss |
| VXLAN |10.250.0.13|10.250.0.14|1450|60|degraded |
GRE keepalive 1s,3; clamp TCP MSS. VXLAN VNI104 UDP4789, check-gateway ping. L2TP MSCHAP2, no encryption, no compression, no default route; server IR. SSTP TCP443 TLS1.2, certificate/address verification, private CA on IR, public CA on UN. IPsec IKEv2 AES128/SHA256 MODP2048, ESP AES128-GCM PFS MODP2048, DPD10s/3; loopbacks 10.250.0.33/32 and .34/32, GRE protected by required IPsec policy and scoped cleartext drops. Secrets omitted. IPIP, EoIP, WireGuard, PPTP, 6to4/IPIPv6, OVPN UDP/TCP failed; native SSH L3 blocked/unverified.
## Current baseline
IR FOREIGN FIB has seven default routes via UN peers with distances above, blackhole254. UN main has seven return routes to LAN via IR peers, blackhole254. IR main has seven return routes to HAProxy subnet via UN peers, blackhole254. LAN prerouting accepts local/LAN/HAProxy destinations then marks remaining traffic FOREIGN. Top forward drop blocks LAN traffic exiting IR ether1. No domestic direct LAN routing currently. Static distance failover is not equivalent to health-aware selection.
DNS IR router listens for LAN requests; foreign resolvers 1.1.1.1 and 1.0.0.1 via FOREIGN, source NAT to LAN gateway address, UN egress NAT. Domestic .ir forwarding to 217.218.127.127; second domestic resolver 217.218.155.155 staged, failover not implemented. WAN output TCP/UDP53 restricted to domestic resolvers, TCP/UDP853 blocked; input DNS from non-LAN blocked. Full DoH protection and non-.ir domestic domains incomplete.
## HAProxy
UN container library/haproxy:3.2-alpine (3.2.29 observed), root containers/haproxy, config mount /haproxy-config to /usr/local/etc/haproxy, start-on-boot=yes, logging=yes. TCP SNI passthrough on 8443, agent.dapa.ir -> 192.168.176.108:443, atlas.dapa.ir -> 192.168.176.109:443. Public TCP443 DNAT to container8443 remains disabled in last known configuration. Backend availability and public publishing not verified.
## Acceptance
Historical tunnel reboot and scoped ICMP failover/blackhole checks passed; throughput not tested. Current Agent operation confirmed by operator, exact command output not supplied. Current full LAN kill-switch outage test, full reboot recovery, HAProxy public publishing, security hardening and smart failover NOT TESTED. Public management exposure requires review. No production-ready claim.
