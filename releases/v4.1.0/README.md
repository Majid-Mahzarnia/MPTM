# v4.1.0 — control-plane release for the accepted reboot scope
[Download ZIP](MPTM-V41-ACCEPTED-CONTROL-PLANE.zip) · [SHA256](MPTM-V41-ACCEPTED-CONTROL-PLANE.zip.sha256) · [فارسی](README.fa.md)

- IR V4.1 + Startup Gate; UN V4; original stage, activation, check and rollback; exact tested IR gate CLI and rollback; offline model tests.
- Sequential actual reboot: UN 61s and IR 107s from route-invalid to fresh ACK; Agent and MCP recovered. Controlled switch to IPsec passed previously but backup application traffic and current IPsec availability are not verified.
- This is a limited-scope release on existing provisioned baseline, not a fully validated clean-install image or zero-leak SLA. No need to reinstall the running system.
- Extract into a fresh directory, verify hashes; follow the README **inside the archive** or [current runbook](../../docs/operations-runbook.md). [Real acceptance](../../docs/acceptance-matrix.md), [configuration inventory](../../docs/implementation-inventory.md), [bilingual AI handover](../../docs/CONTINUATION-PROMPT.md).

[Full bilingual documentation index](../../README.md) · [Failure and recovery history](../../docs/failure-history.md) · [Persian equivalent](../../docs/fa/FAILURES.md). The updated ZIP includes the complete bilingual documentation tree, both diagram editions, T01–T33 crosswalk and checksummed scripts, not just the earlier control-plane subset.
