<div dir="rtl" align="right">

# MPTM | مدیر چندپروتکلی تونل

> [!WARNING]
> **۲۵ دسامبر:** رخداد امنیتی و سخت‌سازی؛ و تعویض خودکار V4.1 روی روترهای فعلی **خاموش** است. [گزارش رخداد](docs/fa/INCIDENT-2026-12-25.md) · [وضعیت زنده](docs/live-state-2026-12-25.md)

**نسخه v4.1.0 — کنترل‌پلین با Startup Gate ایران و V4 خارج**

هدف: اتصال دو روتر MikroTik با مسیر مستقل و رمزنگاری‌شده برای ترافیک خارجی، تفکیک ایران/خارج، بازیابی خودکار، Kill Switch و انتشار امن HTTPS. آزمون عملی درخواستی Reboot هر دو روتر موفق بود؛ این نسخه کنترل‌پلین روی baseline موجود است، نه نصب خودکار روتر خام. تمام قابلیت‌ها و شکست‌ها با شواهد و محدودیت‌ها ثبت شده‌اند.

[English ↓](#english) · [دانلود بسته](releases/v4.1.0/MPTM-V41-ACCEPTED-CONTROL-PLANE.zip) · [SHA256](releases/v4.1.0/MPTM-V41-ACCEPTED-CONTROL-PLANE.zip.sha256) · [راهنمای بازیابی](docs/fa/RUNBOOK.md)

![معماری عملیاتی فارسی](docs/diagrams/topology-fa.svg)

| قابلیت | وضعیت واقعی |
|---|---|
| مسیر محافظت‌شده SSTP و تمدید ACK | PASS |
| تغییر کنترل‌شده به IPsec | PASS کنترل‌پلین؛ آخرین Probe قبلی Down |
| تفکیک IP ایران و خارج | PASS؛ ۱۹۸۰ CIDR معتبر |
| دیتابیس به‌روزرسان شش‌ساعته | PASS حالت بدون تغییر؛ بازیابی تغییر ناقص NOT TESTED |
| بازیابی خودکار Reboot خارج | PASS؛ ۶۱ ثانیه تا ACK |
| بازیابی خودکار Reboot ایران پس از Gate | PASS؛ ۱۰۷ ثانیه تا ACK |
| Agent / MCP | PASS؛ MCP بعد از یک Retry |
| قطع فیزیکی، قطع همه تونل‌ها و Capture نشت، Failback زنده | NOT TESTED در محدوده نهایی |
| HAProxy TLS خارجی روی IPsec، Restore کامل Backup، Throughput | NOT TESTED |

*زمان‌های بالا فاصله Route Invalid تا ACK هستند، نه زمان قطعی کل سرویس. راه‌حل فعلی فقط اجازه ترافیک محافظت‌شده روی SSTP یا GRE over IPsec می‌دهد؛ پنج تونل خام مجاز نیستند.*

## از اینجا شروع کنید
| موضوع | فارسی | English |
|---|---|---|
| معماری، تنظیمات، تونل‌ها و NAT/DNS | [مشخصات و دیاگرام](docs/fa/DEPLOYMENT.md) | [Deployment](docs/deployment-2026-12-24.md) · [Inventory](docs/implementation-inventory.md) |
| راه‌اندازی، نگهداری و بازیابی ساده | [راهنما و مراقبت‌ها](docs/fa/RUNBOOK.md) | [Operations runbook](docs/operations-runbook.md) |
| شکست‌ها، علت و اصلاحات | [تاریخچه شکست‌ها](docs/fa/FAILURES.md) | [Failure history](docs/failure-history.md) |
| معیار پذیرش و شواهد | [نتایج و ۳۳ معیار](docs/fa/ACCEPTANCE.md) | [Acceptance](docs/acceptance-matrix.md) · [T01–T33](docs/acceptance-t01-t33.md) |
| پیشنهادات و محدودیت‌ها | [نقشه راه](docs/fa/ROADMAP.md) | [Roadmap](docs/roadmap.md) |
| تاریخچه نسخه‌ها | [Changelog فارسی](docs/fa/CHANGELOG.md) | [Changelog](docs/CHANGELOG-2026-12.md) |
| ادامه با AI | [پرامپت فارسی](docs/ai/CONTINUATION.fa.md) | [English prompt](docs/ai/CONTINUATION.en.md) |
| طرح جامع اولیه | [نسخه اصلی فارسی](MPTM-Master-Plan.md) | [English master plan](docs/en/MASTER-PLAN.md) |
| دانلود و بازیابی نسخه | [راهنمای فارسی Release](releases/v4.1.0/README.fa.md) | [Release record](releases/v4.1.0/README.md) |

## چرا Startup Gate اضافه شد؟
نسخه اولیه هنگام Reboot ایران، Worker را پیش از آماده‌شدن Probe شروع می‌کرد؛ مسیر Blackhole می‌ماند. V4.1 سلامت را محلی کرد و Gate تا uptime حداقل 60s و آماده‌شدن Probe رمزنگاری‌شده صبر می‌کند. Watchdog در این فاصله مسیر خارجی را بسته نگه می‌دارد. پس از ریبوت نهایی بازیابی خودکار و تطبیق ACK ثبت شد. هیچ نیازی به نصب مجدد روترهای فعلی نیست.

![چرخه راه‌اندازی فارسی](docs/diagrams/boot-fa.svg)

## تاریخچه شکست و اصلاح
![شکست‌ها و اصلاحات فارسی](docs/diagrams/failures-fa.svg)

**امنیت پیش از سرعت:** IP عمومی/کلید/رمز منتشر نشده است. دستورهای قدیمی Historical هستند، هیچ تست یا تغییر عملیاتی بدون مجوز. برای بازیابی از Safe-Static محافظت‌شده استفاده کنید؛ Blackhole را خاموش نکنید.

</div>

<div dir="ltr" align="left">

<a name="english"></a>

# MPTM — Multi-Protocol Tunnel Manager

> [!WARNING]
> **2026-12-25:** security incident and hardening; V4.1 automatic failover is **disabled** on the current routers. [Incident report](docs/security/INCIDENT-2026-12-25.md) · [Live state](docs/live-state-2026-12-25.md)

**v4.1.0 — IR V4.1 + Startup Gate / UN V4**

Secure RouterOS-native site-to-site routing, domestic/foreign split, encrypted protected egress, coordinated ACK-based selection, automatic recovery and HTTPS publication over the selected lane. The requested sequential reboot tests passed. This is the control-plane component over the existing baseline, not a fully validated clean-router installer.

[Download ZIP](releases/v4.1.0/MPTM-V41-ACCEPTED-CONTROL-PLANE.zip) · [SHA256](releases/v4.1.0/MPTM-V41-ACCEPTED-CONTROL-PLANE.zip.sha256) · [Install and recover](docs/operations-runbook.md)

![Protected topology](docs/diagrams/topology-en.svg)

| Capability | Verified state |
|---|---|
| SSTP protected routing and ACK renewal | PASS |
| Controlled switch to IPsec | PASS control plane; last previous probe down |
| Domestic and foreign IPv4 split | PASS; 1,980 validated CIDRs |
| Six-hour database updater | PASS no-change; interrupted changed-generation recovery NOT TESTED |
| UN reboot recovery | PASS; 61s to ACK |
| IR reboot with Gate | PASS; 107s to ACK |
| Agent / MCP | PASS; MCP recovered after one retry |
| Physical failures, all-lane leak capture, autonomous failback | NOT TESTED in final narrowed scope |
| Backup application/TLS, off-device restore, load throughput | NOT TESTED |

Timings are route-invalid-to-ACK control-plane measurements, not application outage SLAs. Only SSTP and GRE over IPsec may carry protected data. Five plaintext lanes cannot be fallback for protected traffic.

## How to navigate
- [Architecture and flows](docs/current-topology.md) · [Deployment](docs/deployment-2026-12-24.md) · [Config inventory](docs/implementation-inventory.md)
- [Install/maintain/recover](docs/operations-runbook.md) · [Failure history](docs/failure-history.md) · [Tunnel history](docs/tunnel-test-history.md)
- [Acceptance evidence](docs/acceptance-matrix.md) · [All T01–T33 original criteria](docs/acceptance-t01-t33.md)
- [Roadmap and future proposals](docs/roadmap.md) · [Changelog](docs/CHANGELOG-2026-12.md) · [Current development state](docs/development-status-2026-12-24.md)
- [English AI prompt](docs/ai/CONTINUATION.en.md) · [Persian AI prompt](docs/ai/CONTINUATION.fa.md) · [English master plan](docs/en/MASTER-PLAN.md) · [Original Persian](MPTM-Master-Plan.md)
- [Release record + file links](releases/v4.1.0/README.md) · [Persian release record](releases/v4.1.0/README.fa.md)

![Boot sequence](docs/diagrams/boot-en.svg)

![Failure history and corrective actions](docs/diagrams/failures-en.svg)

**Security first.** Do not reinstall working routers merely to update documentation. Preserve direct management, independent Kill Switch, DNS restrictions and private credentials. Public WAN values, identifying hostnames, MACs, actual secrets and raw sensitive logs are not in new material. Earlier static-only commands are Historical. Do not equate observed recovery with a full zero-leak claim.

[Security](SECURITY.md) · [Contributing](CONTRIBUTING.md) · [License](LICENSE) · [فارسی: امنیت و مشارکت](docs/fa/SECURITY.md)

</div>
