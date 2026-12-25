> **Historical (2026-12-26):** describes the removed V4.1 design. Current design: [README](../../README.md).

# Original master plan — English reference
[Original Persian plan v1.2](../../MPTM-Master-Plan.md) · [Current acceptance 33 criteria](../acceptance-t01-t33.md)

This is the English equivalent of design scope + 24 December as-built update; newer operator-approved implementation and evidence supersede the original design states. Runtime GitHub database publishing in original section 10/T18 was canceled. Not a ready bare-metal installer.

## 1. Governing rules
Do not guess addresses, interface names, output, test results, versions, capacity, credentials, source URLs, or alleged execution. UNKNOWN and NOT TESTED explicitly; PASS only real evidence; PARTIAL and FAIL separate. Historical evidence does not replace live readback. Begin with read-only discovery, no production modification, upgrade, reboot, deletion, reset, management route or firewall change without explicit authorization. Fixed scope; new features require owner approval. Version-compatible syntax/prechecks; reversible idempotent changes, postchecks and rollback, no arbitrary downloaded script execution. No secret in GitHub/exports/logs/screenshots. Security/no-leak before speed, then stability/resource/simplicity. Final coordinated reboot and auto-recovery evidence essential.

## 2. Scope
Two MikroTik routers, static public IPv4, no public IPv6, one foreign physical interface; IR controller and UN peer/Internet gateway/HAProxy. Native processing only, no extra VPS/worker/SQL/container beyond foreign HAProxy. Inbound CDN to IR backends; Iran direct, foreign/unknown tunnel-only; manual exceptions, split DNS, automatic IP DB, failover/failback, minimum overhead and preserved services.

## 3. Logical topology
Foreign WAN → HAProxy → independent routed tunnels → IR → backend; outbound domestic direct IR WAN, external/unknown selected tunnel→UN WAN, no healthy path DROP. VETH/bridge independent of WAN; no bridging L2 tunnels to LAN or each other. Private traversal without NAT, NAT only internet edge/required container publication. Preserve default gateway; use independent policy routing. See current diagrams in both languages.

## 4. Confirmed inventory and limitations

| Area | Documented value |
|---|---|
| RouterOS/platform | IR 7.13.3 x86; UN 7.13.4 x86; UN container package used |
| Historical baseline resources | IR four CPU, UN two CPU, both RAM 1952 MiB and storage 5.9 GiB; historical idle CPU ~0%, RAM IR~7%, UN~3.6%. Current free capacity/peak unmeasured. |
| Interfaces and WAN | Both ether1 WAN, IR ether2 LAN; actual WAN IPv4/gateways kept private. SSTP/L2TP MTU1450, GRE1476, GRE-IPsec1420, VXLAN1450. |
| Private networks | 192.168.176.0/24, IR gateway/DNS 192.168.176.254, Agent .108, Atlas .109, host .110; UN HAProxy 172.30.100.1/24 and VETH .2. |
| Routing/policy/NAT/filter | FOREIGN, MPTM-CONTROL, isolated probe tables, three distance254 blackholes, domestic split, IR no-inter-site-NAT, UN SNAT and return route. Full raw/FastTrack and bypass capture not tested. |
| Management/recovery | Direct SSH verified after both reboots; timed Safe-Static and source rollback evidence. Off-device backup restoration and emergency management through all failure cases not tested. |
| HAProxy container | UN 3.2-alpine (3.2.29 historical), config mount, root containers/haproxy, start-on-boot reported, listener8443. |
| Ingress/TLS | TCP SNI passthrough, DNAT443→8443 seen, HTTPS private backends. FQDNs privately configured; full external/CDN TLS on backup not tested. |
| DNS | IR .254, foreign resolver protected only, approved domestic and internal direct; 53/853 guards. Full domain classification and secondary failover not accepted. |
| Scope & exceptions | LAN and verified 1980-CIDR domestic list; forced/manual/direct/foreign DNS rule priorities documented. Full conflicts not tested. |
| Repository | Majid-Mahzarnia/MPTM main; deployment, docs, releases/v4.1.0. Authorized GitHub connection; credentials private. Runtime database publishing canceled. |
| Resource ceiling/SLA | No approved numeric SLA; actual route-invalid-to-ACK UN61s and IR107s, not measured application downtime; peak throughput untested. |

## 5. Tunnel candidates and selection
IPIP protocol4 ~20B; GRE protocol47 ≥24B; EoIP L2/GRE ~42B; VXLAN L2/UDP ~50B with Ethernet; L2TPv2 PPP and L2TPv3 Ethernet IP/UDP variable; 6to4+IPIPv6 ~60B; WireGuard IPv4 UDP ~60B before padding; IPsec ESP/UDP, OpenVPN UDP/TCP, SSTP TLS/TCP variable. Verify version-specific support; benchmark, MTU, return, resource cost. L3 over L2 only with routed interface, no loops. GRE/EoIP share transport; not all candidates must be live. Plain transport lacks confidentiality and peer filtering is not encryption. No guarantee of invisibility or browser equivalence; check port conflicts with HAProxy. SSH forwarding preliminary TCP WinBox session (~296s) is not L3; native TUN/TAP or equivalent must prove TCP/UDP/ICMP, private no-NAT paths, backend/egress, MTU/MSS throughput/latency/CPU/RAM/auth key/host key/reconnect/reboot/kill switch. If unsupported BLOCKED, no extra worker/container without approval.

## 6. Tunnel Manager
IR chooses, each tunnel has independent subnet and pinned endpoint route via WAN, one active path plus limited standby. Peer, actual external egress, loss/latency/DNS, scoped per-tunnel probes never escape other tunnel/direct WAN; UN validates return/backend. Running alone and single destination insufficient. Light ICMP, limited app probes; thresholds, intervals, hysteresis, hold-down and priorities after evidence; prevent flapping, stable failback, manual selection keeps Kill Switch, log transitions/reasons. Native low-resource two-sided coordination, test stale ACK/races/split-brain/asymmetric failures, controller loss and existing sessions. Neither protocol diversity nor routing solves shared WAN failure. MTU/MSS/PMTUD per tunnel. No guarantee all TCP sessions survive.

## 7. Policy, Kill Switch, NAT
Prioritize local and HAProxy return, infrastructure-only endpoint/control routing, explicit exceptions/force tunnel conflicts resolved with owner, known Iran IP then unknown/foreign tunnel-only. Dedicated lookup-only table and terminal Blackhole, independent firewall blocks unauthorized forward/output WAN including router fetch/DNS/probe. Validate FastTrack/conntrack/mangle/NAT order, established cannot bypass. Preserve HAProxy return before general policy. Prevent uncontrolled IPv6 without blindly blocking needed internal IPv6. Domestic stays direct if WAN available; foreign/unknown uses protected active/standby or DROP; during controller loss/startup fail closed until healthy. Direct approved NAT in IR, foreign NAT UN; private LAN/backend no NAT; inbound CDN distinct from outbound.

## 8. HAProxy/CDN
Preserve backend/SNI/TLS/domain config and migrate only after approved direct validation. Backend private routed return. HAProxy unaware of selected tunnel. Check TCP/TLS modes, certificate/SNI and health, timeout, long sessions, optional real client IP only supported, CDN ingress restrictions, mounts/boot. TLS passthrough cannot insert HTTP headers; PROXY protocol both ends only if authorized. Preserve rollback origin until final cutover approval; all tunnels down = backend unavailable, not unintended exposure.

## 9. Native IP Intelligence
Candidate evidence sources RIR delegated/RIPEstat, RIS/BGP, other RIRs, MaxMind/other geo datasets and candidate GitHub lists; confirm URLs, availability, provenance, source independence, licensing, accuracy before use. Allocation ≠ physical geography, derived data not independent. CIDR/text or bounded small JSON not heavy MMDB. HTTPS certificate verification, limits/timeout, serial jobs, no external scripts, remove temp files, validate prefix bounds, invalid/special/public, overlap, duplicates, abnormal changes. Normalize exact address coverage; add only sufficient evidence, unknown/conflict tunnel, remove only supported evidence not source loss. Durable LKG through outages, reject bad/empty downloads, stale warning not timed deletion; stale geography risk remains. Stage and safe atomic/reference switch if supported or tested guarded alternative; memory overhead considered, Kill Switch always on. Six-hour suggested refresh, bounded backoff, log version/time/count/delta/errors. SHA256 if actually supported; don't invent.

## 10. Repository
Original design contemplated native router GitHub API publication of one approved data file, least-privilege token, encoding/file limits, change-only update, compare SHA/conflict handling and no credential exposure, local DB not dependent on GitHub. **Superseded:** owner explicitly removed this runtime publishing; GitHub now stores documentation, sanitized code, configuration templates and authorized release. Never expose tokens.

## 11. Split DNS
Domestic known domain→approved IR resolver, internal zone→internal resolver, foreign/unknown through protected foreign DNS. Suffix alone insufficient; recognized domain lists/explicit exceptions and CNAME/final IP evidence. Domestic domain classification cannot authorize direct foreign IP. No direct foreign public DNS even familiar resolver IP due observed hijacking; trustworthy resolver/TLS verification where possible, no foreign-to-IR fallback. Fixed tunnel endpoints, TLS time/bootstrap no loops, TTL cache, restricted recursion/no WAN open resolver. Forward and router DNS guard UDP/TCP53 and DoT/DoH; shared HTTPS DoH cannot be fully classified by port; no unsupported blanket claims. All lanes down domestic/internal may continue, external cache only until TTL then fail closed; authorized secondary domestic resolver only. Verify RouterOS native conditional forwarding and resource cost; no extra container without changed scope.

## 12. Exceptions/security
Separate lists for local networks, tunnel endpoints, Iran IP, direct IP, direct domain, force tunnel, protected networks, trusted resolvers; avoid overwriting manual exceptions. Shared-CDN IP exception can inadvertently exempt other hosts; ambiguous stays tunnel-only. Management/API restrictions, least privilege, no open management/DNS, peer allowlists, spoofing/replay checks as supported; validated time/certs and token rotation. No secrets in docs.

## 13. Resources/operations
Native scripts/scheduler/fetch/netwatch/routing/firewall/DNS; no per-prefix routes, packet logging, continuous benchmark, heavy simultaneous DBs or unnecessary ECMP; measure CPU/RAM/storage before/during refresh/peak/failover. Limit time/size and safe abort under pressure; choose probe cadence/standby after baseline. Log transitions/errors with rate limit/rotation; optional monitoring approved only, service not dependent on it.

## 14. Persistence/startup
Firewall/Blackhole before foreign traffic, WAN/endpoint routes, last valid DB, tunnels/probes, selected routes/DNS, container+health then updater. Test actual scheduler boot order; HAProxy boot/mount/image. No uncontrolled leak windows. Separate approved reboots then joint failure scenario if authorized, verify management/routes/NAT/DNS/CDN/data/resource. Actual final user scope was narrowed to separate reboot recovery, which passed; no new tests without authority.

## 15. Phases/gates
A discovery, B private backup/export/recovery/IP plan/rollback with owner approval, C version-specific independent tunnel/MTU tests, D routed two-sided failover/no private NAT, E policy+Kill Switch before egress and leak test, F native validated local DB (original GitHub data export later canceled), G DNS/hijack tests, H foreign HAProxy direct backend validation, I approved CDN origin+service cutover, J failure/resources/sessions/reboot/rollback evidence, K old HAProxy removal only with separate approval and final as-built. Each phase has baseline, exact delta, rationale, risk, prerequisites, method, actual evidence, acceptance and rollback; halt dependencies on failure and preserve management/service. Avoid repetitive discovery and midstream architecture changes.

## 16. Acceptance
Original T01–T33 cover independent tunnels, routed L2, primary loss, failback, all loss/drop, controller loss, asymmetry, Iran and foreign egress, exceptions/conflicts, FastTrack, router output, DNS classes/leaks/outages, sources fail/invalid, runtime GitHub (removed), update during traffic, HAProxy backend, CDN/TLS, sessions, MTU/throughput/resources, IR/UN reboots, reboot without sources, rollback, IPv6 leakage, shared WAN loss, SSH forwarding/L3/reconnect. [Exact current T01–T33 crosswalk](../acceptance-t01-t33.md) includes actual status and scope; evidence method, device/version/time, expected/actual, result and correction.

## 17. Recovery/docs
Private backup/export before change, off-device protected storage and version/model restore test subject to approval. Step IDs/diffs, rollback only scoped changes, Safe Mode where supported, emergency management/window confirm. CDN previous origin and original HAProxy preserved until accepted. Rollback must not disable Kill Switch unexpectedly; no restore/reboot automatically without authority. Final as-built, inventory kept secure, policy matrix, source/schema version, scheduler/startup, actual scripts, acceptance/limitations, rollback/handoff.

## 18. Risks/open decisions
RouterOS limitations, DB size/native resource conflicts, stale geo allocations, shared CDN IP/DNS injection, shared WAN point of failure, plaintext confidentiality, session survival, licensing, coordination/threshold/resolver/schedule/resource/schema. Verify rather than silently weaken security or invent support.

## 19. Future proposals
Light existing monitoring, DB-age/change alerts, approved periodic recovery drills, exception/token review, RPKI/BGP as corroboration not geography proof, independent WAN if needed. No automatic authorization.

## 20. Handoff
Read actual latest deployment and approved phase. Preserve accepted evidence and inspect unknowns; later documented operator decision supersedes old design. Use [English AI prompt](../ai/CONTINUATION.en.md), [Persian](../ai/CONTINUATION.fa.md), [runbook](../operations-runbook.md), [release record](https://github.com/Majid-Mahzarnia/MPTM/blob/v4.1.0/releases/v4.1.0/README.md).
