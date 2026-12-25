> **Historical (2026-12-26):** describes the removed V4.1 design. Current design: [README](../README.md).

<div dir="ltr" align="left">

[فارسی / Persian](fa/ACCEPTANCE.md)

# Acceptance evidence — 2026-12-24 Tehran time (UTC+03:30)

| Item | Status | Observation |
|---|---|---|
| Original V4 model | PASS (offline) | 10 scenarios; Python model, not RouterOS execution |
| V4 stage and enabled workers | PASS | Both imports and worker state confirmed |
| SSTP renewal and wrap | PASS (live) | Matching ACKs through 31→16, no unexpected fail-closed in observed steady interval |
| Controlled SSTP-to-IPsec selection | PASS (live control plane) | 11:53:00 HEALTH_CHANGED → 11:53:56 IR ACTIVE IPSEC ACK=40; renewals to 47. SSTP health probe disabled, not physical link cut. 56s is control plane time, not measured application outage. |
| Timed Safe-Static rollback | PASS | Both executed at trial deadline; run counts incremented; static SSTP restored |
| UN reboot | PASS | 12:40:09 boot estimate based on uptime; worker automatically started 12:40:17; route-invalid 12:40:02 → IR ACK27 at 12:41:03 (61s control-plane interval); subsequent ACK28 and MCP OK at 12:41:27 |
| IR V4/V4.1 early startup | FAIL, resolved by Gate | Two reboots: worker launched before probes ready, stayed Blackhole despite healthy later probes. Manual restart after probes ready restored selection and ACK. Exact underlying RouterOS startup behavior not isolated. |
| V4.1 stage | PASS (live) | 16 observations; SSTP selected continuously from test 4 through test 16, worker staged without route changes. |
| V4.1 activation | PASS (live) | 12:57:54 HEALTH=SSTP; 12:58:25 ACTIVE ACK=17; Agent verified, rollback canceled before deadline. |
| IR reboot with Gate | PASS | UN route-invalid 13:08:36; IR auto-worker start 13:09:42, HEALTH=SSTP 13:09:52, REQUEST=17 13:10:07, UN ACK17 13:10:15, IR ACTIVE ACK17 13:10:23. 107s from route-invalid to IR ACK; matching ACK18 follows. IR uptime 2m26s at 13:11:06. Watchdog fail-closed while delayed; three selected SSTP routes active after recovery. |
| Agent/mofid after final reboot | PASS | 13:11:49 expected external egress; HTTP/2 200. No public IP included here. |
| MCP after final reboot | PASS after retry | First connection timed out; test_connection returned OK 13:12:21. No market data freshness or execution assertion. |
| Actual physical asymmetric failure / total cut leak capture | NOT TESTED | Not in user's narrowed test scope. |
| IPsec application traffic and automatic failback | NOT TESTED | Earlier routing switch was observed; last pre-final-reboot IPsec probe down. |
| Database updater changed-generation interrupted recovery | NOT TESTED | Earlier no-change and LKG verification was reported PASS; 6h scheduler enabled. |
| Live HAProxy external TLS on backup | NOT TESTED | Route path observed; actual external request not independently confirmed. |

Neither 61s nor 107s is a measured user-application outage or SLA. No claim of zero packet leakage is made without a capture.

</div>
