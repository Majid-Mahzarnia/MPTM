> **Historical (2026-12-26):** describes the removed V4.1 design. Current design: [README](../README.md).

<div dir="ltr" align="left">

[فارسی / Persian](fa/FAILURES.md)

# Development state: V4.1 + Startup Gate

## Completed and observed
1. Restored outgoing TCP on LAN by preserving the original private LAN source through tunnels, then NATing on foreign WAN. Split domestic and external addresses validated with egress check, HTTP 200 on domestic broker and increasing mangle/NAT counters.
2. Native IR IPv4 database seed normalized intersection of two HTTPS sources; 1,980 CIDRs, 10,840,576 addresses. No-change updater and LKG counts verified, six-hour scheduler enabled.
3. OSPF control adjacencies, separate routing table, exact /32 token loopbacks (128 per side) and independent per-tunnel internet probes. Disabled/unknown routes fail closed. Only encrypted SSTP/IPsec allowed for protected forwarding.
4. V1 failed due to Scheduler-global heartbeat visibility; dynamic TTL address-list marker substituted. V2 route pairing failed due to incorrect table filtering; V3 unique-comment apply corrected it, but renewal instability remained.
5. V4 transaction model and live trial: make-before-break same-lane renewal, explicit fresh matching ACK and live proof, route validation, fail-closed on loss; controlled switch to IPsec, scheduled Safe-Static rollback and token wrap verified.
6. V4 IR cold boot stalled Health-Select although completed probes were healthy; V4.1 inlined local health counters. Early cold start still stalled until Worker was restarted after probes were ready. Startup Gate now waits for uptime ≥60 seconds and a valid protected probe pair before launching Master; actual IR reboot passed.
7. UN V4 restart and IR V4.1+Gate restart both recovered automatically. Agent expected external address, domestic HTTP 200 and hosted MCP after retry confirmed.

## Still unverified or out of narrowed acceptance
IPsec availability after final reboot, physical asymmetric failure, all-link outage leak capture, application flow during backup and automatic reverse failback, full domain classification and domestic DNS secondary, changed-generation updater commit interruption/recovery, inbound HAProxy external TLS, throughput/CPU under load, off-device restore, direct management hardening. Do not assume complete production acceptance. The user narrowed the last live acceptance to sequential reboot, which passed.

Detailed exact release files in deployment; [acceptance](acceptance-matrix.md), [inventory](implementation-inventory.md), [recovery](operations-runbook.md), [AI prompts](ai/CONTINUATION.en.md).

</div>
