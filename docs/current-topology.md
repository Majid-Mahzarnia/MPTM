# Current and target topology
## Operational baseline (operator reported working Agent)
```mermaid
flowchart LR
 A[Agent / Atlas LAN] --> I[MPTM-IR gateway and DNS]
 I --> F[FOREIGN routing table]
 F --> T[Seven tunnels: static distance]
 T --> U[MPTM-UN]
 U --> N[WAN source NAT]
 N --> W[Internet]
 F --> B[Blackhole fallback]
 I -. LAN direct WAN blocked .-> X[IR WAN]
```
## DNS
```mermaid
flowchart TD
 L[LAN DNS client] --> R[IR DNS cache]
 R --> Q{Domain .ir?}
 Q -->|Yes| D[Domestic resolver via IR]
 Q -->|No| F[Foreign resolver via FOREIGN]
 F --> T[Selected tunnel]
 F --> B[Blackhole when no route]
```
## Target inbound publishing — not activated
```mermaid
flowchart LR
 C[Client / CDN] --> U[UN WAN TCP443]
 U --> H[DNAT to HAProxy 8443]
 H --> S{TLS SNI}
 S --> A[Agent 192.168.176.108:443]
 S --> B[Atlas 192.168.176.109:443]
 A -. routed return .-> H
 B -. routed return .-> H
```
## Target database and coordination — staged, not accepted
```mermaid
flowchart TD
 S[Independent validated sources] --> V[Validate and normalize]
 V -->|Reject| L[Retain last known good]
 V -->|Accept| B[Inactive bank]
 B --> C[Safe commit and recovery journal]
 C --> R[Routing / guard / NAT]
 H[Per-path health] --> M[IR master]
 M --> K[UN return manager]
 K --> A[ACK and lease]
 A --> M
 M -->|No valid path| X[Blackhole]
```
No public router addresses shown. See deployment and acceptance documents for limitations.
