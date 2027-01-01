<div dir="ltr" align="left">

[فارسی / Persian](fa/CHANGELOG.md)

# Engineering changelog — December 2026
- Jan 1 2027: **v5.4.0** — OpenVPN for users on the IR router (UDP 1194, 1 Mbit/s per user). [Guide](en/OPENVPN.md)
- Dec 28: **v5.3.0** — web ingress on the IR router (second public IP, HAProxy container, name-based routing); both routers now share one HAProxy file and publish 443 and 80; SSH forwarding to the second server removed. [Guide](en/WEB-INGRESS.md)
- Dec 26: **v5.1.0** — fixed IPsec+GRE after reboot (NAT exemption); guard waits 2 minutes after boot and returns after 5 healthy minutes; accounts, reboot, limits and prompt documents.
- Dec 26: **release v5.0.0** (static four-lane design; V4.1 controller removed).
- Dec 26: installation and troubleshooting guides, new diagrams, prompts and `env.example` added; as-built refreshed.
- Dec 26: unused test entries, disabled rules, old database scripts, OpenVPN profile/certificate and old files removed from the routers; DNS leak check passed.
- Dec 26: VXLAN, L2TPv2, L2TPv3-UDP and OpenVPN leftovers removed from both routers.
- Dec 26: V4.1 controller, its OSPF control plane, deployment files, release package and model tests removed.
- Dec 26: L2TPv3-IP added as fourth lane (not encrypted).
- Dec 26: GRE added as third lane; lossy VXLAN, L2TPv2 and L2TPv3-UDP disabled; `.ir` addresses routed direct. [Live state](live-state-2026-12-25.md).
- Dec 26: database updater recovers interrupted transactions (tested); router-side publisher to MPTM-Database added and verified with a real push (token limited to that repository, no expiry).
- Dec 26: [attack anatomy and CVE mapping](security/ATTACK-ANALYSIS-2026-12-26.md); RouterOS upgrade required.
- Dec 26: active lane moved from SSTP to IPsec after a 15-minute test, with an automatic return guard. [Live state](live-state-2026-12-25.md).
- Dec 25: foreign router malware removed, unknown VPN account removed on the home router, management and tunnel ports restricted, unused accounts deleted; V4.1 found disabled; sanitized as-built configuration published. [Incident](security/INCIDENT-2026-12-25.md), [live state](live-state-2026-12-25.md).
- Dec 23: clean baselines restored, identities and time configured, IPv6 disabled; candidate tunnel evaluation and reboot recovery; seven retained.
- Dec 23–24: routed GRE over IPsec integrated, scoped failover and blackhole tests; shadow health manager; OSPF coordination and independent probes staged.
- Dec 24: UN HAProxy container and return routing staged; database loader, A/B commit and rollback staged; split routing and DNS policies developed.
- Dec 24: GitHub runtime database publishing removed by operator; static all-foreign LAN baseline activated, direct WAN LAN drop, router DNS activated; Agent operation confirmed by operator.
- Dec 24: sanitized deployment documentation, test history, inventory, acceptance matrix, baseline commands, topology, runbook and continuation prompt published.
Exact timestamps and raw exports are not available for every change. See test history for measured evidence and acceptance matrix for remaining gates.


## 24 December current release v4.1.0
- Corrected IR intersite NAT exception, enabled and validated domestic IPv4 split; two-source mathematical overlap and 1,980 entries, no-change LKG and 6h updater confirmed.
- Activated OSPF authenticated control and fresh transaction-probe coordination; V1/V2/V3 corrections, V4 lease and renewal proof, controlled IPsec switch and timed rollback accepted.
- IR V4.1 health local-state implementation and Startup Gate after early-reboot issue; both separate reboot tests and Agent/MCP recovery passed. Other final failure scenarios expressly not tested.
- Published version-recorded control-plane bundle with hashes, exact staging/scheduler CLI, rollback, recovery runbook, sanitized configs, architecture, current status, future proposals, English and Persian AI prompts. No router config changed during publication.

</div>

## v5.2.0 (2026-12-26)

- Parameterized installation templates (`deployment/install/`), one settings file for your own addresses.
- One-prompt AI installation (`docs/AI-INSTALL.md`) and a rewritten manual guide with illustrated WinBox screens.
- Installation troubleshooting. Both routers rebooted and verified.
- Not tested: the templates on clean routers.
