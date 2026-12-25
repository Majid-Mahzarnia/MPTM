> **Historical (2026-12-26):** describes the removed V4.1 design. Current design: [README](../README.md).

<div dir="ltr" align="left">

[فارسی / Persian](fa/ROADMAP.md)

# Roadmap and future proposals — not authorized production changes
| Priority | Proposal and acceptance |
|---|---|
| 1 | Resolve current IPsec health after reboot; verify exact endpoint routes, GRE Running, policy require and probes, then new application sessions on backup. |
| 2 | Authorized failure matrix: asymmetric one-sided failure, current-lane physical loss, manual failback preference, total-link loss and no-leak WAN capture, restore; measure loss and application downtime, not only ACK time. |
| 3 | Updater durable transactional commit: retain active generation and separate LKG, stage fully before mutation, persist journal, recover interrupted generation across reboot, test failure at each boundary with synthetic CIDRs; never reduce verified active list silently. |
| 4 | DNS: classify domestic domains separately from IP allocations; use approved domestic resolvers and redundant foreign resolver through tunnel only, monitor injection/DoH/DoT/DoQ risk. |
| 5 | Management: audit SSH/WinBox exposure and authentication, restrict to approved management networks only with independent access and rollback; no automated rate-limit changes without operator approval. |
| 6 | HAProxy: verify external HTTPS/TLS and both backend availability on protected lanes. CDN origin certificate trust; no disabling certificate verification. |
| 7 | Performance: sustained throughput/RTT/jitter/loss/CPU/RAM during peak, capacity and link quality; tune only from measured evidence. |
| 8 | Recovery rehearsal: protected copy of sanitized config + encrypted private backup, offline restore on identical versions and reconciliation. |
| 9 | Version upgrade/security patch review in lab, not automatic production upgrade. |
| 10 | Status and monitoring: export read-only health, active lane, last ACK, database generation, watchdog and recovery duration without secrets; alerts only on meaningful failures and recovery. |

Reboot acceptance selected by operator is completed; these are not additional changes approved in the present session.

</div>
