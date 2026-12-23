# Implementation roadmap

All implementation gates are NOT TESTED. This document does not authorize changes.

| Gate | Deliverable |
|---|---|
| A–B | Read-only inventory, baseline, secure backup, management recovery and approved addressing plan |
| C–D | Version compatibility, independent tunnel tests, MTU and bidirectional routing |
| E | Policy routing and independent kill switch, verified before enabling foreign egress |
| F–G | Validated local data updater, approved publication target, split DNS and leak tests |
| H–I | Foreign HAProxy validation, approved CDN cutover |
| J–K | Failure injection, resource tests, coordinated reboot, rollback and as-built handoff |

Use T01–T30 from the master plan. For each test record expected and actual results, timestamp, version, sanitized evidence, status and corrective action. No PASS without evidence. Stop dependent changes on failure. New ideas remain proposals until approved.

## Public repository boundaries

No production inventory, secrets, live configuration exports, tokens, private keys or real addresses. Do not publish third-party datasets until redistribution rights are verified. No release badge or installation instructions until an actual tested release exists.
