# MPTM — Multi-Protocol Tunnel Manager

![V4.1 protected control plane](docs/current-topology.svg)

**Current version: V4.1 + IR Startup Gate / UN V4.** Operational on the documented RouterOS 7.13.x baseline; the user-requested sequential reboot acceptance passed on 2026-12-24. Not a complete fresh-router provisioner and not a claim of full production acceptance of every failure mode.

## Download and start here

- [Version v4.1.0 release record](releases/v4.1.0/README.md) · [فارسی](releases/v4.1.0/README.fa.md)
- [Control-plane ZIP](releases/v4.1.0/MPTM-V41-ACCEPTED-CONTROL-PLANE.zip) · [SHA256](releases/v4.1.0/MPTM-V41-ACCEPTED-CONTROL-PLANE.zip.sha256)
- [Installation and recovery](docs/operations-runbook.md) · [Configuration inventory](docs/implementation-inventory.md)
- [Current deployment and architecture](docs/deployment-2026-12-24.md) · [Diagrams](docs/current-topology.md)
- [Acceptance evidence](docs/acceptance-matrix.md) · [Original T01–T33 traceability](docs/acceptance-t01-t33.md) · [History](docs/tunnel-test-history.md) · [Changelog](docs/CHANGELOG-2026-12.md)
- [AI continuation & setup prompt — English](docs/ai/CONTINUATION.en.md) · [پرامپت فارسی](docs/ai/CONTINUATION.fa.md)
- [Roadmap and future proposals](docs/roadmap.md) · [Master plan (historical Persian)](MPTM-Master-Plan.md)

## Capabilities

- RouterOS-native site-to-site multi-transport network; protected forwarding on SSTP or GRE-over-IPsec only, with independent health probes.
- Split IPv4: domestic destinations direct on IR, unknown/foreign via encrypted tunnel; validated 1,980-CIDR country list and 6h updater, with explicit limitations.
- Native OSPF control table, transaction-token Signal/ACK and live proof; synchronized forward, return, and HAProxy-return routes, local health hysteresis, watchdog and fail-closed routing.
- Startup Gate prevents IR Master from starting before probes are ready. Sequential reboot tests passed: UN 61s and IR 107s from route-invalid to fresh ACK; these are not measured application-outage SLAs.
- Router-managed DNS, no intersite NAT, external egress NAT on UN, TCP/SNI HAProxy ingress design. Direct management preserved. IPv6 disabled on the observed baseline.
- Existing tunnel sessions: SSTP, IPsec/GRE, L2TPv3 IP, GRE, L2TPv2, L2TPv3 UDP, VXLAN. The five plaintext transports must never carry protected data.

## Important boundaries

IR is server/responder for client/server tunnels and UN initiates. Both maintain blackhole safety routes. Public router addresses, WAN gateways, credentials, private keys, exact public hostnames and machine identifiers are deliberately excluded from new material. Restore them privately; examples are not an automatic bare-metal deployment. Current IPsec backup availability is not certified; last prior probe was down. Remaining physical failure, all-link leakage, IPsec application/failback, updater interruption and external HAProxy acceptance are explicitly not tested under the requested narrowed scope.

The exact tested V4/V4.1 control-plane files are in `deployment/`; the Startup Gate is the exact CLI line applied live. The archive is also available for offline recovery. Old documents marked historical must not be used as live commands. Do not reinstall the running routers simply to validate documentation.

[Security](SECURITY.md) · [Contributing](CONTRIBUTING.md) · [License](LICENSE). Third-party software and datasets retain their licenses.
