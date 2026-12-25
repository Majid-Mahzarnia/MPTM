> **Historical (2026-12-26):** describes the removed V4.1 design. Current design: [README](../../README.md).

<div dir="rtl" align="right">

# پیشنهادهای تکمیلی و وضعیت کارهای انجام‌نشده
[English roadmap](../roadmap.md)

موارد زیر مجوز اجرا محسوب نمی‌شوند؛ تست نهایی مورد درخواست کاربر فقط Reboot بود و PASS شد.

| اولویت | پیشنهاد و معیار |
|---|---|
| ۱ | احراز IPsec بعد از Reboot: مسیر /32، Policy require، GRE Running و Probe؛ سپس نشست کاربردی جدید روی Backup. |
| ۲ | ماتریس خرابی مجاز: قطع یک‌طرفه/فیزیکی، Failback، قطع همه تونل‌ها و Capture نشت WAN، بازیابی و زمان واقعی سرویس. |
| ۳ | DB نسخه پایدار و Journal؛ staging کامل قبل از mutation، LKG جداگانه، بازیابی قطع ناگهانی و ریبوت با داده ساختگی؛ حذف خودکار active ممنوع. |
| ۴ | Split DNS: تفکیک domain از تخصیص IP، DNS ایرانی تأییدشده ثانویه و خارجی فقط تونل؛ DoH/DoT/DoQ و Hijack. |
| ۵ | امنیت مدیریت: محدودکردن SSH/WinBox و احراز هویت با مسیر مستقل و Rollback؛ بدون تغییر Rate-limit خودکار. |
| ۶ | HAProxy: TLS خارجی و دسترسی Backend روی دو مسیر رمزنگاری‌شده؛ اعتبار گواهی CDN/Origin بدون bypass. |
| ۷ | Throughput و CPU/RAM در Peak و Failover؛ تنظیمات فقط بر اساس شاهد. |
| ۸ | تمرین Restore خصوصی خارج دستگاه با نسخه RouterOS سازگار؛ بازیابی و تطبیق. |
| ۹ | بررسی ارتقا و وصله امنیتی در Lab، نه Production خودکار. |
| ۱۰ | مانیتورینگ Read-only سبک فعال‌بودن مسیر، ACK، DB generation، Watchdog و زمان بازیابی؛ هشدار فقط تغییر معنی‌دار. |

نقطه شکست مشترک WAN واحد با تنوع پروتکل رفع نمی‌شود. تست بار و پوشش کامل امنیتی خارج محدوده فعلی باقی‌اند.

</div>
