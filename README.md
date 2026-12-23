# MPTM — Multi-Protocol Tunnel Manager

![MPTM architecture](docs/architecture.svg)

**Status: DESIGN / NOT IMPLEMENTED** · RouterOS-native · IPv4 underlay

MPTM is a proposed lightweight two-router architecture for resilient multi-protocol connectivity, selective routing, split DNS, and reverse-proxy publishing. No installable release or verified performance claims exist yet.

## Documentation

- [Master design and implementation plan (Persian)](MPTM-Master-Plan.md) — normative scope and acceptance criteria.
- [Architecture and flows](docs/architecture.md) — visual reference.
- [Implementation roadmap](docs/roadmap.md) — gates and evidence.
- [Security policy](SECURITY.md)
- [Contribution guidelines](CONTRIBUTING.md)
- [License](LICENSE)

## Design principles

- Iran-side router is the controller; foreign router hosts HAProxy and provides foreign egress.
- Independent routed tunnels, no intersite NAT, fail-closed foreign/unknown traffic.
- Domestic DNS for known domestic domains; foreign DNS through a healthy tunnel.
- Retain the last validated database when sources are unavailable.
- Native RouterOS processing; no additional compute or containers except HAProxy.
- No fabricated values, unverified test claims, or production changes without approval.

The master plan takes precedence over supplementary documentation. Actual addresses, secrets, device inventory and operational evidence must remain outside the public repository. Runtime database publishing is limited to a separately approved data file and destination.

## License

MIT for original project materials; third-party software and datasets retain their own licenses.
