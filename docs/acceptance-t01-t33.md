> **Historical (2026-12-26):** describes the removed V4.1 design. Current design: [README](../README.md).

<div dir="ltr" align="left">

[فارسی / Persian](fa/ACCEPTANCE.md)

# Original Master Plan acceptance traceability — T01–T33

This crosswalk preserves the original 1.2 master-plan criteria. The user narrowed the final live acceptance window to sequential reboot recovery. A PASS for a narrower observation in the release evidence does not make the entire original test PASS. Evidence status as of 2026-12-24, Tehran time.

| ID | Original criterion | Status | Evidence / remaining |
|---|---|---|---|
| T01 | Each selected tunnel independently | PARTIAL | Seven lab paths tested historically; current SSTP verified, last IPsec probe down. |
| T02 | L2 used as routed L3 | PARTIAL | Configured separate routed interfaces; comprehensive loop/broadcast capture not preserved. |
| T03 | Primary tunnel loss | PARTIAL | Controlled SSTP probe disable triggered fresh IPsec ACK on both; physical-cut and no-leak application acceptance not tested. |
| T04 | Stable failback | NOT TESTED | Startup SSTP recovery after reboot verified; live autonomous IPsec→SSTP failback not accepted. |
| T05 | All tunnels down, foreign/unknown DROP | PARTIAL | Historical scoped blackhole and current reboot blackholes seen; new all-LAN leak capture not performed. |
| T06 | Controller stops, no WAN fallback | PARTIAL | Watchdog fail-closed logs/routes during reboot, no full traffic capture. |
| T07 | One-sided failure and return routing | NOT TESTED | Offline model passed; actual asymmetric failure not induced. |
| T08 | Iranian known destination via IR | PASS | Broker resolved to domestic IP, HTTP 200; matching domestic mangle/NAT counters increased. |
| T09 | Foreign/unknown via UN | PASS | Expected foreign source address and HTTPS 200 verified repeatedly, including final reboot. |
| T10 | Exceptions and conflicts | NOT TESTED | Manual/forced rule design exists; full conflict matrix not executed. |
| T11 | FastTrack and connection state | NOT TESTED | No full bypass capture across existing connections. |
| T12 | Router-originated policy | PARTIAL | Scoped probe and DNS routes observed; all-origin egress enforcement not exhaustively tested. |
| T13 | Domestic/foreign/internal DNS | PARTIAL | Agent resolution and broker/foreign HTTPS observed; full three-class DNS and secondary failover not tested. |
| T14 | DNS hijack/leak and fallback | PARTIAL | Direct DNS guard configured historically; complete leakage/DoH acceptance missing. |
| T15 | DNS or all-tunnel loss | NOT TESTED | Expected fail-closed behavior; no complete live test. |
| T16 | Loss of one/all database sources | NOT TESTED | V2 rejects fetch failure; actual failure fixture still needed. |
| T17 | Invalid/empty/divergent input | PARTIAL | Parser/range checks and dual-source validation in code; actual bad-input fixture not performed. |
| T18 | GitHub outage/conflict | OUT OF SCOPE | Operator removed runtime GitHub database publishing; this repository remains deployment/documentation only. |
| T19 | Database update during traffic | PARTIAL | No-change run verified, changed-generation interruption/recovery not tested. |
| T20 | HAProxy backend route without NAT | PARTIAL | Return route and no intersite NAT observed; backend request through both lanes not verified after final reboot. |
| T21 | CDN/TLS/domains | NOT TESTED | Published endpoint SNI/DNAT configuration observed historically; no new final external acceptance. |
| T22 | Tunnel switch during connection | NOT TESTED | No measured active-connection continuity or full leak capture. |
| T23 | MTU/MSS throughput | PARTIAL | Historical ping/DF tests; no current throughput SLA. |
| T24 | CPU/RAM/storage within budget | PARTIAL | Historical idle snapshot only; no accepted peak/update/failure resource budget. |
| T25 | Iran reboot and no leak | PARTIAL (recovery PASS) | IR auto launch after Gate, matching ACK and Agent/MCP success; 107s route-invalid→ACK; full no-leak capture not tested. |
| T26 | Foreign reboot, tunnel and HAProxy | PARTIAL (recovery PASS) | UN worker auto launch, fresh SSTP ACK, Agent/MCP; 61s route-invalid→ACK. External HAProxy TLS independent acceptance missing. |
| T27 | Reboot without data sources | NOT TESTED | Persistence of valid list after source failure at reboot not rehearsed. |
| T28 | Actual rollback and management | PARTIAL | Timed Safe-Static activated on both; Agent restored, direct management verified. Full off-device backup restore not tested. |
| T29 | Uncontrolled IPv6 | PARTIAL | IPv6 disabled in baseline; final traffic capture and alternative IPv6 path not tested. |
| T30 | Shared WAN cut | NOT TESTED | Single WAN failure remains common-point risk. |
| T31 | Native SSH forwarding | PARTIAL | Earlier TCP forwarding demonstrated; hardened auth/access and current route test missing. |
| T32 | Native SSH inter-router L3 tunnel | BLOCKED | No verified native TUN/TAP or L3 IP transport in RouterOS baseline; SSH TCP forwarding does not satisfy L3. |
| T33 | Native SSH reconnect/reboot | PARTIAL | Direct SSH access restored following sequential router reboots; no accepted native SSH L3 transport test. |

See [detailed timestamped acceptance](acceptance-matrix.md). Partial/untested are not approved tasks for automatic testing; request authorization and protect existing production. The user only requested reboot acceptance in the final window and that scoped test passed.

</div>
