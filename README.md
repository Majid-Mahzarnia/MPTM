<div dir="rtl" align="right">

# MPTM | مدیر چندپروتکلی تونل

اتصال دو روتر MikroTik (ایران و خارج) با چند تونل، تفکیک ترافیک ایران و خارج، و پشتیبان‌گیری مسیر.

[English](#mptm--multi-protocol-tunnel-manager) · [وضعیت زنده](docs/live-state-2026-12-25.md) · [گزارش رخداد](docs/fa/INCIDENT-2026-12-25.md) · [تغییرات](docs/fa/CHANGELOG.md)

## طرح فعلی (۲۶ دسامبر ۲۰۲۶)

| اولویت | مسیر | رمزنگاری |
| --- | --- | --- |
| ۱ (فعال) | IPsec + GRE | دارد |
| ۲ | SSTP | دارد |
| ۳ | GRE | ندارد |
| ۴ | L2TPv3-IP | ندارد |

- مسیرها ثابت‌اند. پشتیبان وقتی فعال می‌شود که سر دیگر مسیر بالاتر به ping جواب ندهد.
- `MPTM-IPsec-Guard` اگر IPsec ناپایدار شود، یک‌طرفه به SSTP برمی‌گردد.
- ترافیک ایران (فهرست IP و دامنه‌های `.ir`) مستقیم می‌رود. فهرست در [MPTM-Database](https://github.com/Majid-Mahzarnia/MPTM-Database) منتشر می‌شود.
- **کنترل‌کننده‌ی تعویض خودکار V4.1 در ۲۶ دسامبر حذف شد**، چون جابه‌جایی مکرر مسیر هنگام نوسان کیفیت ارتباط کاربران را مختل می‌کرد. سابقه‌اش در تاریخچه‌ی گیت و تگ `v4.1.0` است.

اسناد دیگر پوشه‌ی `docs` که V4.1 را توصیف می‌کنند، تاریخی‌اند.

</div>

---

# MPTM — Multi-Protocol Tunnel Manager

Two MikroTik routers (Iran and abroad) joined by several tunnels, with domestic/foreign split and route fallback.

[Live state](docs/live-state-2026-12-25.md) · [Incident report](docs/security/INCIDENT-2026-12-25.md) · [Changelog](docs/CHANGELOG-2026-12.md)

## Current design (2026-12-26)

| Priority | Lane | Encrypted |
| --- | --- | --- |
| 1 (active) | IPsec + GRE | yes |
| 2 | SSTP | yes |
| 3 | GRE | no |
| 4 | L2TPv3-IP | no |

- Routes are static. A backup takes over when the far end of the higher lane stops answering ping.
- `MPTM-IPsec-Guard` returns one way to SSTP if IPsec turns unstable.
- Iranian traffic (IP list and `.ir` names) goes direct. The list is published to [MPTM-Database](https://github.com/Majid-Mahzarnia/MPTM-Database).
- **The V4.1 automatic switching controller was removed on 2026-12-26**: repeated switching on unstable quality would disrupt users. It remains in Git history and tag `v4.1.0`.

Other documents under `docs` that describe V4.1 are historical.

[License](LICENSE) · [Security](SECURITY.md) · [Contributing](CONTRIBUTING.md)
