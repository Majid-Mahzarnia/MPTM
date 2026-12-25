# Attack anatomy and CVE mapping

[فارسی](../fa/ATTACK-ANALYSIS-2026-12-26.md) · [Incident report](INCIDENT-2026-12-25.md)

## Verdict

**No evidence of a zero-day.** The affected routers ran RouterOS 7.13.x, which is inside the range of publicly disclosed and actively exploited flaws (disclosed September 2026). **The entry vector is not proven**: a known SSH flaw and password access both fit what was observed.

## Anatomy

| Stage | Observed |
| --- | --- |
| Exposure | SSH and WinBox reachable from the internet before the allowlist. Constant password guessing from many addresses in the surviving log; no successful guess in that window. |
| Initial access | Unknown. Logs and `/system history` do not reach back far enough (the foreign router rebooted on 12-24, after the first artefact). |
| Persistence 1 | Script and scheduler `rza` (every minute, full policy): fetches a file from `2.26.145.136:8888` and `/import`s it. |
| Persistence 2 | User `nxsvc` with script and scheduler `nexus-agent3` (every 30 s). |
| Command and control | `rza`: a Netwatch probe to port 10001. `nexus-agent`: HTTPS heartbeat and poll to `p.plagixmanager.tech`. |
| DNS | Router DNS changed to the controller address. |
| Impact | DDoS node. |

### `rza` DDoS bot

The Netwatch up and down scripts resolve `atk.rz` (target), `atkm.rz` (mode), `atkport.rz` (port) and `atkdur.rz` (duration) through the hijacked DNS, so orders arrive as A records. Depending on the mode it sends ICMP floods, UDP or TCP floods with chosen flags through `/tool traffic-generator`, or repeated HTTP requests. A target of `0.0.0.0` stops the attack.

### `nexus-agent` 3.1.0

A generic remote-execution agent. It reports identity, board, version, uptime, load, memory, neighbour and ARP counts, public address and capabilities (container, WireGuard, wireless, LTE), then polls for a task and runs it. It removes leftovers of its older versions and has Russian-language comments. It can run any change its permissions allow, so its effects may go beyond what was found.

## CVE mapping (RouterOS 7.13.x)

| CVE | Issue | Applies here | Evidence of use |
| --- | --- | --- | --- |
| CVE-2026-86060 | SSH crafted username gives excess rights | Yes, SSH was exposed | None found |
| CVE-2026-67279 | SSH command execution without login | Yes, SSH was exposed | None found |
| CVE-2026-67276 | SSH public-key check bypass | Needs an authorized SSH key; none present at audit | None |
| CVE-2026-67277 | Bandwidth-test crash or memory leak | Service was off at audit | None |
| CVE-2026-67278 | Forged TLS certificates accepted | Affects outbound TLS | Not assessed |
| CVE-2026-67281 | WebFig file read | No: needs 7.20+, and WebFig was off | None |

Published indicators of the known campaign (SSH user `-2`, account `ops`, addresses `82.192.72.4` and `103.102.31.18`) were **not** found in the saved logs, exports or current history. Their absence does not rule it out.

Public searches found no report matching `rza`, `nexus-agent` or `p.plagixmanager.tech`. That is not evidence of a new vulnerability: the payload and the entry flaw are separate things.

## Required action

1. Upgrade to **7.23.6 (long-term)** or **7.24.3 (stable)** or later. It needs a reboot and a tested path back.
2. Until then keep SSH limited to trusted addresses and the bandwidth-test server off.
3. A clean reinstall and new credentials and keys remain the recommended recovery.

## Sources

- CERT Polska, [vulnerabilities](https://cert.pl/en/posts/2026/09/mikrotik-routeros-cve/) and [active exploitation](https://cert.pl/en/posts/2026/09/vulnerabilities-in-mikrotik-routeros-actively-exploited/)
- MikroTik, [September 2026 advisory](https://mikrotik.com/supportsec/september-2026-vulnerability/)
- Security Affairs, [the SSH user "-2" indicator](https://securityaffairs.com/198538/security/your-mikrotik-router-may-already-be-compromised-look-for-ssh-user-2.html)
