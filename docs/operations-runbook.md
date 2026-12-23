# Operations and recovery runbook
## Before changes
Preserve UN management access and WAN/default gateway. Use console or approved recovery access. RouterOS terminal Ctrl+L before blocks; identity guard MPTM-IR or MPTM-UN. Save private backup and sanitized export; never publish credentials or WAN addresses. No upgrade or extra container without approval.
## Read-only inspection
```routeros
/system identity print
/system resource print
/ip route print detail
/routing rule print detail
/ip firewall filter print stats
/ip firewall mangle print stats
/ip firewall nat print stats
/ip dns print
/tool netwatch print detail
/system scheduler print detail
/system script job print
```
On UN also inspect /container print and container logs. Redact public endpoints and sensitive data before sharing.
## Agent acceptance
```bash
clear
ip -4 route
resolvectl query nic.ir
resolvectl query google.com
curl -4 --max-time 10 https://api.ipify.org
```
Expected gateway and DNS 192.168.176.254; public egress must match privately recorded UN address. Never publish that result. Confirm backend TLS separately.
## Incident handling
- DNS failure: inspect FOREIGN route, output mangle, lookup-only rules, source NAT, WAN DNS drops and resolver availability. Never enable direct foreign DNS fallback.
- Internet failure: inspect selected route and peer health; retain blackhole. Do not remove kill switch to restore service.
- HAProxy failure: inspect container state, mount, final LF in config, listener8443, backend reachability and return route. Public DNAT currently staged disabled.
- Database failure: leave updater disabled and preserve last good data; do not activate unvalidated banks.
- UN access failure: use approved console recovery; do not modify WAN or management ports blindly.
## Recovery and change acceptance
Coordinate reboot, confirm persistent routes/firewall/DNS, container auto-start, tunnel recovery, LAN egress and outage leak checks. Restore private known-good backup only with explicit approval and console access. Historical backup restore off-router not verified. Do not claim production acceptance without evidence. Current baseline is not a full clean-install package.
