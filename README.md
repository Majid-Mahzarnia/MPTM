<div dir="rtl" align="right">

# MPTM | مدیر چندپروتکلی تونل

**ادامهٔ پروژه | Handoff:** [HANDOFF.md](HANDOFF.md)

اتصال دو روتر MikroTik (ایران و خارج) با چند تونل، تفکیک ترافیک ایران و خارج، و پشتیبان‌گیری مسیر.

[English](#mptm--multi-protocol-tunnel-manager)

## نصب

| روش | شروع |
| --- | --- |
| 🤖 **نصب تک‌پرامپتی با AI** (SSH یا راهنمای UI) | [docs/AI-INSTALL.md](docs/AI-INSTALL.md) |
| 🛠 **نصب دستی، بدون AI** (WinBox و SSH، با تصویر) | [docs/fa/INSTALL.md](docs/fa/INSTALL.md) |

برای IPهای خودتان کافی است [یک فایل تنظیمات](deployment/install/00-settings.rsc) را پر کنید. **قالب‌ها هنوز روی روتر خام آزمایش نشده‌اند.**

![معماری](docs/diagrams/topology-fa-2026-12.svg)

![انتشار وب](docs/diagrams/web-fa-2026-12.svg)

| اولویت | مسیر | رمزنگاری |
| --- | --- | --- |
| ۱ (فعال) | IPsec + GRE | دارد |
| ۲ | SSTP | دارد |
| ۳ | GRE | **ندارد** |
| ۴ | L2TPv3-IP | **ندارد** |

![تفکیک ترافیک](docs/diagrams/traffic-fa-2026-12.svg)

![پشتیبان‌گیری](docs/diagrams/failover-fa-2026-12.svg)

| سند | موضوع |
| --- | --- |
| [نصب و راه‌اندازی](docs/fa/INSTALL.md) | ترتیب کار |
| [رفع اشکال](docs/fa/TROUBLESHOOTING.md) | نشانه و راه حل |
| [ورودی وب روی روتر ایران](docs/fa/WEB-INGRESS.md) | HAProxy و انتشار وب |
| [OpenVPN برای کاربران](docs/fa/OPENVPN.md) | اتصال کاربران و ساخت حساب |
| [بعد از ریبوت](docs/fa/REBOOT.md) · [یوزرها](docs/fa/ACCOUNTS.md) · [محدودیت‌ها](docs/en/LIMITS.md#فارسی) | نگهداری |
| [پرامپت‌های آماده](docs/PROMPT-LIBRARY.md) | کارهای رایج |
| [پرامپت‌ها](docs/prompts.md) | درخواست‌های پروژه و پرامپت ادامه‌ی کار |
| [نمونه‌ی env](env.example/README.md) | مقادیر خصوصی |
| [گزارش رخداد](docs/fa/INCIDENT-2026-12-25.md) · [تحلیل حمله](docs/fa/ATTACK-ANALYSIS-2026-12-26.md) | امنیت |
| [تغییرات](docs/fa/CHANGELOG.md) · [وضعیت زنده](docs/live-state-2026-12-25.md) | تاریخچه |

فهرست IP ایران در [MPTM-Database](https://github.com/Majid-Mahzarnia/MPTM-Database) منتشر می‌شود.

**محدودیت‌ها:** نصب از صفر روی روتر خام آزمایش نشده است. دو مسیر آخر رمز ندارند. پیش از استفاده RouterOS را به 7.23.6 یا بالاتر ببرید.

</div>

---

# MPTM — Multi-Protocol Tunnel Manager

Two MikroTik routers (Iran and abroad) joined by several tunnels, with a domestic/foreign split and route fallback.

## Install

| Way | Start here |
| --- | --- |
| 🤖 **One-prompt installation with AI** (SSH or guided UI) | [docs/AI-INSTALL.md](docs/AI-INSTALL.md) |
| 🛠 **Manual installation, no AI** (WinBox and SSH, illustrated) | [docs/en/INSTALL.md](docs/en/INSTALL.md) |

For your own IP addresses you only fill in [one settings file](deployment/install/00-settings.rsc). **The templates are not yet tested on clean routers.**

![Topology](docs/diagrams/topology-en-2026-12.svg)

![Web publishing](docs/diagrams/web-en-2026-12.svg)

- Static routes: IPsec+GRE (5), SSTP (10), GRE (30), L2TPv3-IP (40). **The last two are not encrypted.**
- `MPTM-IPsec-Guard` falls back to SSTP when IPsec turns unstable and returns after 5 healthy minutes.
- Iranian IP ranges and `.ir` names go direct. If every lane is down, foreign traffic is blackholed, not leaked.

![Traffic split](docs/diagrams/traffic-en-2026-12.svg)

![Failover](docs/diagrams/failover-en-2026-12.svg)

| Document | Topic |
| --- | --- |
| [Installation](docs/en/INSTALL.md) | step by step |
| [Web ingress on IR](docs/en/WEB-INGRESS.md) | HAProxy, publishing web servers |
| [Troubleshooting](docs/en/TROUBLESHOOTING.md) | symptom and fix |
| [After a reboot](docs/en/REBOOT.md) · [Accounts](docs/en/ACCOUNTS.md) · [Known limits](docs/en/LIMITS.md) | operation |
| [Prompt library](docs/PROMPT-LIBRARY.md) | common tasks |
| [Prompts](docs/prompts.md) | the project's prompts and a prompt to continue with |
| [env.example](env.example/README.md) | private values |
| [As-built configuration](config/as-built/) | sanitized router exports |
| [Incident](docs/security/INCIDENT-2026-12-25.md) · [Attack analysis](docs/security/ATTACK-ANALYSIS-2026-12-26.md) | security |
| [Changelog](docs/CHANGELOG-2026-12.md) · [Live state](docs/live-state-2026-12-25.md) | history |

**Limits:** a from-scratch installation has not been tested. Upgrade RouterOS to 7.23.6 or later before use.

The V4.1 automatic switching controller was removed on 2026-12-26; documents that describe it are marked historical.

[License](LICENSE) (MIT) · [Security](SECURITY.md) · [Contributing](CONTRIBUTING.md)
