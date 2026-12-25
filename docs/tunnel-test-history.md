> **Historical (2026-12-26):** describes the removed V4.1 design. Current design: [README](../README.md).

<div dir="ltr" align="left">

[فارسی / Persian](fa/FAILURES.md)

# Tunnel engineering and test history
Reconstructed from conversation records; not raw logs. WAN addresses and credentials omitted.
- IPIP: failed, protocol 4 TX without RX; removed both ends.
- EoIP: tunnel ID103 MTU1458, protocol47 TX without RX; removed.
- WireGuard: UDP51820 and 443, no handshake; IR some RX, UN none; public packet loss15–20%; removed.
- GRE: MTU1476, keepalive1s,3, MSS clamp, fast path enabled, 60/60 initial including DF1476, ~100ms. Reboot recovery passed.
- L2TPv2: 75/75 initial including DF1450, average87.779ms; later30% loss.
- L2TPv3 UDP: 75/75 initial, average88.520ms; later20–40% loss.
- L2TPv3 IP: 115/115 initial including DF1450, average98.842ms.
- VXLAN: VNI104 UDP4789 MTU1450; intermittent0–50% loss; UDP8472 and fast-path disabled did not resolve; retained.
- 6to4/IPIPv6: temporary ULA fd42:250:9::1/64 and ::2/64; outer IPv6 connectivity worked, inner IPv4 failed; removed and IPv6 disabled.
- PPTP: TCP established, PPP failed, GRE no RX even with ordinary GRE disabled; removed.
- SSH native L3: blocked, no demonstrated TUN/TAP capability.
- IPsec: IKEv2 AES128/SHA256 MODP2048, ESP AES128-GCM PFS MODP2048; 80/80, average90.639ms, DF1446; hardware AEAD observed.
- SSTP: TLS1.2 TCP443, verified private CA and server IP SAN, AES256-CBC observed; 60/60 including DF1450, average94.71ms; degraded after reboot.
- OpenVPN UDP1194/443 and TCP1194/8443: TLS handshake timeout; disabled, configs retained.
- GRE over IPsec: loopbacks .33/.34, routed .61/.62, MTU1420, keepalive1s,3, fast path disabled. 10/10 both directions DF1420 ~90ms. Policy disabled caused tunnel down and scoped cleartext drop counter increment; restored successfully. SSTP to IPsec and IPsec to L2TPv3 IP transitions yielded internet20/20. UN WAN capture 15 outgoing and 15 replies over ~11.7s; IR WAN no matching packets during observed interval. All seven down: blackhole both ends, scoped ping0/5; restored SSTP internet20/20.
## Reboots
IR SSH recovered25s, seven sessions44s; UN SSH12s, sessions31s. Direct DF1500 10/10 each. Idle CPU0%, RAM IR~7%, UN~3.6%. Later IR manager restart demonstrated shadow IPsec selection while SSTP route remained active and internet down; UN SSTP RTT251.736ms vs250ms threshold. No throughput benchmark, exact failover time, full LAN outage or final reboot acceptance.


## 24 December later verified control-plane changes
- IR foreign LAN NAT fix: correct private source reached UN, expected egress and HTTP 200 returned; domestic list split verified.
- GRE-over-IPsec endpoint /32 routing added after error 22; IR overlay ping 5/5, mean 90.582ms. Later IPsec health probe went down; do not treat historical link success as current availability.
- V4 live renewal, SSTP→IPsec controlled health-probe switch ACK40–47, timed rollback, and SSTP token wrap 31→16 passed. 56s route-selection interval, not service outage.
- UN reboot automatic recovery 61s to ACK. IR required V4.1 local health and Startup Gate; final separate reboot recovery 107s to ACK, Agent HTTP200 and MCP OK after retry. [Full acceptance](acceptance-matrix.md).

</div>
