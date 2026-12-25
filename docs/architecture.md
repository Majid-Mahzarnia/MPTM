> **Historical (2026-12-26):** describes the removed V4.1 design. Current design: [README](../README.md).

<div dir="ltr" align="left">

[فارسی / Persian](fa/DEPLOYMENT.md)

> **Historical conceptual diagram.** Actual current V4.1 + Startup Gate topology is in [current-topology.md](current-topology.md). The runtime GitHub data publication shown in the old diagram was removed by operator decision. Other design intentions without evidence remain proposals.

# Architecture reference

Conceptual only; no real addresses or deployed state are represented.

![Topology](architecture.svg)

## Inbound publishing

```mermaid
flowchart LR
 U[Internet user] --> C[CDN]
 C --> F[Foreign WAN]
 F --> H[HAProxy]
 H --> T[Selected routed tunnel]
 T --> I[Iran router]
 I --> B[Private backend]
 B -. Return route .-> H
```

Private traffic remains routed without intersite NAT. CDN cutover follows backend validation and approval.

## Outbound policy

```mermaid
flowchart TD
 A[Protected traffic] --> L{Local or infrastructure?}
 L -->|Yes| M[Approved local or control route]
 L -->|No| E{Explicit policy?}
 E -->|Yes| P[Apply approved policy]
 E -->|No| D{Validated domestic IP?}
 D -->|Yes| W[Domestic WAN NAT]
 D -->|No| H{Healthy tunnel?}
 H -->|Yes| F[Foreign WAN NAT]
 H -->|No| X[DROP]
```

Explicit tunnel-only policies also fail closed. Policy conflicts default to tunnel-only pending approval.

## Split DNS

```mermaid
flowchart TD
 Q[DNS query] --> C{Domain classification}
 C -->|Internal| I[Internal resolver]
 C -->|Known domestic| D[Approved domestic resolver]
 C -->|Foreign or unknown| H{Healthy tunnel?}
 H -->|Yes| F[Trusted foreign resolver]
 H -->|No| X[Valid cache only or fail closed]
```

No foreign-to-domestic DNS fallback. DNS classification does not override IP routing security.

## Database lifecycle

```mermaid
flowchart TD
 S[Candidate sources] --> V[Bounded download and validation]
 V --> Q{Sufficient evidence?}
 Q -->|No| K[Keep last known good]
 Q -->|Yes| N[Stage and validate candidate]
 N --> A[Safe local activation]
 A --> G[Publish approved data file if changed]
 G -->|Unavailable| K2[Keep local operation independent]
```

## Tunnel lifecycle

```mermaid
stateDiagram-v2
 [*] --> Closed
 Closed --> Probing
 Probing --> Active: Health confirmed
 Active --> Probing: Failure detected
 Probing --> Closed: No healthy path
 Active --> Active: Stable preferred path
```

These diagrams are conceptual, not RouterOS configuration. See the master plan for unresolved coordination, security and resource constraints.

</div>
