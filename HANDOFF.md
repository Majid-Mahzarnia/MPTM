# MPTM handoff (v5.4.0) | سند تحویل

For an AI assistant or engineer who continues this project. State as recorded on 2026-12-28; nothing on the routers was
checked again when this file was written.

## Start prompt
```text
You continue the MPTM project (two MikroTik routers joined by several tunnels). Read HANDOFF.md, README.md,
docs/en/LIMITS.md, docs/en/TROUBLESHOOTING.md and docs/en/WEB-INGRESS.md. Answer the owner in Persian and briefly.
Start read-only. Get approval before changing a router, rebooting or testing an outage. Never cut your own way in.
Never publish public addresses, domain names, accounts, keys or raw logs. Report PASS, FAIL, PARTIAL and NOT TESTED.
```

## What it is
One router in Iran and one abroad. Four fixed lanes in priority order: IPsec+GRE (active, encrypted), SSTP (encrypted),
GRE and L2TPv3-IP (**not encrypted**). Domestic traffic leaves in Iran, the rest abroad. Web ingress by HAProxy on both
routers. The Iranian IPv4 list is published to [MPTM-Database](https://github.com/Majid-Mahzarnia/MPTM-Database).

![topology](docs/diagrams/topology-en-2026-12.svg)

## Map
| Need | File |
| --- | --- |
| Install with AI / by hand | `docs/AI-INSTALL.md`, `docs/en/INSTALL.md`, `deployment/install/` (one settings file) |
| What runs now (sanitized) | `config/as-built/` |
| Web ingress, reboot, accounts | `docs/en/WEB-INGRESS.md`, `REBOOT.md`, `ACCOUNTS.md` |
| OpenVPN for users (IR) | `docs/en/OPENVPN.md`, `deployment/install/80-ir-openvpn.rsc` |
| Problems and fixes | `docs/en/TROUBLESHOOTING.md` |
| Incidents | `docs/security/` |
| Ready prompts | `docs/PROMPT-LIBRARY.md` |

Documents marked **Historical** describe the removed V4.1 controller. Do not run them.

## Rules
- Security first; management only from an allowlist; keep the blackhole routes and DNS rules.
- Real values only in `env/` (ignored); the publishing token stays on the router.
- No container other than HAProxy; upgrades only with the owner's approval and console access.
- Persian and English documents change together.

## Tested and not tested
Recorded as working on the two real routers: lane fallback, recovery after reboot, DNS leak check, database updater
recovery and publishing, web ingress. **Not tested:** installation from scratch, the web ingress commands on a clean
router, `deployment/take-ownership.rsc` (syntax only), physical or one-sided failure with a leak capture, throughput.

## Errors met (details in docs)
IPsec+GRE dropped after reboot (fixed in 5.1.0); a compromised router and an unknown VPN account (see the incident
report of 2026-12-25); management exposure (see the attack analysis).

## Remaining
1. Replay the installation on a clean router.
2. Confirm RouterOS is 7.23.6 or later on both routers.
3. Pin the HAProxy image to a digest.
4. Test the ownership script, one-sided and physical failure, leaks and throughput.
5. Consider an obfuscated lane only if the owner asks (not built on purpose).

<div dir="rtl">

## خلاصهٔ فارسی
این فایل نقطهٔ شروع ادامه‌دهندهٔ پروژه است: پرامپت شروع، نقشهٔ فایل‌ها، قوانین، آنچه آزموده شده و نشده، و کارهای
باقی‌مانده. نصب از صفر هنوز آزمایش نشده است. اسناد با برچسب «Historical» مربوط به طراحی حذف‌شده‌اند.

</div>
