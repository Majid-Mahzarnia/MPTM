# MPTM — Multi-Protocol Tunnel Manager

![Current operational topology](docs/current-topology.svg)

**Status: operational baseline — Agent connectivity reported working; full production acceptance pending.** RouterOS-native, IPv4 underlay.

## Start here
- [Continuation prompt](docs/CONTINUATION-PROMPT.md)
- [Current deployment checkpoint](docs/deployment-2026-12-24.md)
- [Acceptance matrix](docs/acceptance-matrix.md)
- [Operations and recovery runbook](docs/operations-runbook.md)

## Architecture and engineering
- [Master plan (Persian)](MPTM-Master-Plan.md)
- [Original architecture](docs/architecture.md) · [Original SVG](docs/architecture.svg)
- [Current and target diagrams](docs/current-topology.md) · [Current SVG](docs/current-topology.svg)
- [Implementation roadmap](docs/roadmap.md)
- [Implementation inventory](docs/implementation-inventory.md)
- [Development status](docs/development-status-2026-12-24.md)
- [Tunnel test history](docs/tunnel-test-history.md)
- [Changelog](docs/CHANGELOG-2026-12.md)

## Deployment configuration
- [Applied RouterOS baseline and DNS commands](deployment/applied-baseline.md)
- [Agent Netplan](deployment/agent-netplan.yaml)
- [HAProxy configuration](deployment/haproxy.cfg)

## Design principles
IR is controller/responder; UN initiator and foreign egress. Independent routed tunnels, no intersite NAT, fail-closed foreign traffic, router-managed DNS, native low-resource processing. Current baseline uses static route distances and blocks direct LAN WAN egress on IR. Smart coordination, domestic IP database and public HAProxy publishing remain incomplete or disabled. Runtime GitHub database publishing is no longer required.

Later operator-confirmed deployment changes supersede earlier design descriptions. Public router addresses, WAN gateways and credentials are omitted. Private network details are documented. Exact historical script exports and raw logs are incomplete; this repository is not yet a clean-install release.

## Project policies
- [Security](SECURITY.md)
- [Contributing](CONTRIBUTING.md)
- [MIT License](LICENSE)

Third-party software and datasets retain their own licenses.
