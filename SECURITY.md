# Security policy

MPTM V4.1 + Startup Gate is an operationally observed control-plane release with limited reboot acceptance, not a fully validated clean-router security product. See [acceptance](docs/acceptance-matrix.md) and [original test traceability](docs/acceptance-t01-t33.md).

Report suspected vulnerabilities privately through GitHub private vulnerability reporting if enabled or contact the owner privately. Never post credentials, raw configuration exports, WAN/router public addresses, device identifiers, private keys, live logs or exploitable operational details in public issues.

Protected data forwarding uses encrypted lanes only; plaintext transport is not a fallback. Keep independent Kill Switch, DNS controls, authenticated OSPF and Watchdog. Do not claim zero leakage or confidentiality without the corresponding verified capture/transport. No guarantee of undetectability.

Use least privilege, private encrypted backups, explicit maintenance and independent recovery access; never test systems without authorization. Public evidence must be sanitized. No SLA promised.