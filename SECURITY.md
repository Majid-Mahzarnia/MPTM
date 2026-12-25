# Security policy

Report suspected vulnerabilities through GitHub private vulnerability reporting or contact the owner privately.
Never post credentials, raw exports, public addresses, device identifiers, keys or live logs in public issues.

- Management (SSH, WinBox) only from an allowlist; tunnel ports on IR only from the peer router.
- Keep the blackhole routes and DNS rules; lanes 3 and 4 are not encrypted, so disable them if that is unacceptable.
- Keep RouterOS at 7.23.6 or later.
- Real values stay in `env/` (never pushed); the GitHub token stays only on the router.
- This is not a validated security product and no SLA is given.

[فارسی / Persian](docs/fa/SECURITY.md)
