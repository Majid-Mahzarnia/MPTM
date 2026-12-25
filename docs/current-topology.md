> **Historical (2026-12-26):** describes the removed V4.1 design. Current design: [README](../README.md).

<div dir="ltr" align="left">

[فارسی / Persian](fa/DEPLOYMENT.md)

# Current as-built topology (sanitized)
![V4.1 protected control plane](current-topology.svg)

```mermaid
flowchart LR
 A[LAN/Agent/Atlas] --> I[IR Master V4.1 + Gate]
 I -->|Validated domestic| D[IR WAN]
 I -->|Foreign| T[Encrypted SSTP / GRE over IPsec]
 T --> U[UN Return V4]
 U --> N[Foreign WAN SNAT]
 N --> W[Internet]
 I <-->|OSPF control / Signal / fresh ACK| U
 I --> B[Blackhole on invalid path]
 U --> B
 C[Client / CDN] --> U --> H[HAProxy TCP 8443] --> I --> A
```
Only two encrypted lanes may carry protected data. The other five tunnel paths remain engineering/control paths, not protected fallback.

```mermaid
flowchart TD
 S[Boot] --> W[Watchdog: protected blackholes]
 S --> G{Uptime ≥60s and encrypted probes ready?}
 G -->|No| W
 W --> G
 G -->|Yes| M[Master local health: 3 fresh good]
 M --> Q[Publish fresh token]
 Q --> R[UN validates return route + ACK]
 R --> P[IR proves ACK and applies same lane]
 P --> N[Renew with old+new token overlap]
 N --> Q
 P -->|Health / route / ACK lost| W
```

</div>
