> **Historical (2026-12-26):** describes the removed V4.1 design. Current design: [README](../README.md).

<div dir="ltr" align="left">

[فارسی / Persian](fa/RUNBOOK.md)

# Operations and recovery — current V4.1

## Safe start
Work from independent direct router management or console. RouterOS identity guards, Ctrl+L rather than invalid clear; command blocks for paste are single lines (semicolon separated). Save private encrypted backup and sanitized non-secret export before authorized modifications. Do not copy secrets into public GitHub. Never reset configuration remotely without recovery access.

## Install / restore
- This is the control-plane component over compatible preconfigured MPTM baseline. For a fresh router, first recreate the physical topology, private addressing, WAN gateways, tunnel auth, exact route comments, routing tables, OSPF templates, probe rules, token loopbacks and Safe-Static scripts in an isolated lab from [inventory](implementation-inventory.md). Do not use any archived command blindly.
- Download [ZIP](https://github.com/Majid-Mahzarnia/MPTM/blob/v4.1.0/releases/v4.1.0/MPTM-V41-ACCEPTED-CONTROL-PLANE.zip) and [hash](https://github.com/Majid-Mahzarnia/MPTM/blob/v4.1.0/releases/v4.1.0/MPTM-V41-ACCEPTED-CONTROL-PLANE.zip.sha256); extract and verify SHA256. Use original V4 STAGE on both only if not already staged, protected static valid, original workers/schedulers stopped. Then IR V4.1 STAGE, which checks 16 actual observations before modifying only IR Master script; require PASS. Apply exact IR Startup Gate CLI; UN remains V4.
- Activate via V4 ACTIVATE UN first then IR. Eight-minute timed rollback guards both. Wait for fresh matched ACK and active routes, Agent actual external egress, domestic HTTPS, MCP if configured. Cancel rollback on **both** before deadlines only after the evidence passes; confirm X and unchanged run counts. Expired timer may already have reverted to static; never assume X alone means active.
- For future authorized reboot, reboot one router and verify fresh matching ACK/routes and application flow before rebooting the other. IR waits at least 60 seconds before worker launch; do not interrupt while Watchdog blackholes are present in this interval.

## Read-only verification
```routeros
/system identity print; :put [/system resource get uptime]; /system scheduler print detail without-paging; /system script job print
```
IR: `/import file-name=MPTM-IR-V4-CHECK.rsc` and UN: `/import file-name=MPTM-UN-V4-CHECK.rsc`. Check timestamp after latest boot, fresh common token, expected protected route, no unexplained repeated resets.
```bash
clear; curl -4 -sS --max-time 10 https://ifconfig.io; echo; curl -4 -IsS --max-time 10 https://example.com/ | head -n 1
```
Compare egress **privately** with expected UN WAN; replace example with authorized domestic test URL when checking split routing. Do not send portfolios, cookies or credentials to public repo. Broker read-only and MCP test connection are separate application evidence.

## Quick recovery
If V4 negotiation stalls and both direct management sessions are accessible, coordinate `/system script run MPTM-Safe-Static` on UN then IR. This was used successfully to restore the known protected static baseline; confirm active routes share a healthy encrypted lane, verify egress and protect management. Do not enable all seven routes or disable blackholes. To undo Startup Gate use its rollback CLI on IR (restores Static first), then V4.1 rollback script. Full V4 rollback restores pre-V4 source only after reversing Gate and V4.1. Restore actual backups with an approved maintenance window; do not claim clean off-router restore until rehearsed.

## Fault isolation
- Probes up but no request: inspect completed tests, thresholds, Master health, Uptime and Gate scheduler; do not weaken thresholds just to pass.
- Signal/ACK: inspect OSPF neighbors and token aliases, matching live proof, Watchdog TTL; old+new same-lane aliases are normal during renewal. Keep fail-closed on stale/conflicting evidence.
- DNS/HTTPS: if DNS works but TCP times out capture specific authorized flow on both tunnel and WAN; check LAN source preserved at UN and NAT to actual foreign WAN. Do not reset unrelated connections.
- HAProxy: check container running, SNI host configuration, listener8443, DNAT, same protected return path and backend TLS, no public certificate bypass for third-party integrations.
- Database: confirm active bank and persistent LKG counts, scheduler state and logs. If interrupted stages remain, disable updater only with approved recovery; inspect active and LKG before touching entries. Never clear active/LKG or import remote scripts unsafely.

## Important
The last live reboot acceptance passed. Other tests marked NOT TESTED remain proposals only. No claims of all-link leak-free production or current IPsec availability.

</div>
