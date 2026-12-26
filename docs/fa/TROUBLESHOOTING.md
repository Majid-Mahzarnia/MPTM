<div dir="rtl" align="right">

# رفع اشکال

پیش از هر تغییر، اول وضعیت را ببینید و یک نشست مدیریتی را باز نگه دارید.

| نشانه | بررسی | راه حل |
| --- | --- | --- |
| به روتر وصل نمی‌شوید | IP عمومی خود را با `MGMT-TRUSTED` مقایسه کنید | از کنسول یا یک نشانی مجاز اضافه کنید |
| سایت خارجی باز نمی‌شود، ایرانی باز است | مسیرهای جدول `FOREIGN`؛ فعال بودن `blackhole` یعنی همه‌ی تونل‌ها قطع‌اند | IP عمومی طرف مقابل، IPsec و interfaceها را بررسی کنید |
| مسیر روی SSTP مانده | لاگ `IPSEC-GUARD` و distance برابر ۱۵ | بعد از ۵ دقیقه پایداری خودش برمی‌گردد؛ دستی: distance را ۵ کنید |
| بعد از ریبوت IPsec+GRE قطع است | اتصال GRE داخلی NAT شده | [بعد از ریبوت](REBOOT.md) |
| همه‌ی مسیرها هم‌زمان loss دارند | ping به IP عمومی طرف مقابل | اگر آن هم loss دارد، مشکل از مسیر بین دو سرویس‌دهنده است |
| تونل‌های UDP حدود ۱۰ تا ۳۵٪ loss دارند | VXLAN، L2TPv2، L2TPv3-UDP | در این مسیر استفاده نکنید |
| DNS کار نمی‌کند | `/ip dns print` و قوانین `MPTM-DNS-*` | اول مسیر `FOREIGN` را درست کنید |
| سایت ایرانی از تونل می‌رود | IP آن در `MPTM-DIRECT-ALLOWED` هست؟ | به `MPTM-MANUAL-DIRECT` اضافه کنید |
| فهرست IP قدیمی است | لاگ `MPTM DB` و scheduler | `/system script run MPTM-DB-Updater-V2` |
| خطای `UNFINISHED TRANSACTION` | فهرست‌های نیمه‌کاره | [بلوک بازیابی](../../config/as-built/MPTM-IR.db-recovery.rsc) |
| فهرست در GitHub به‌روز نمی‌شود | لاگ `no token` یا خطای 401/403 | توکن با دسترسی Contents read and write بسازید |
| `/import` می‌نویسد `interrupted` | اسکریپت وسط کار متوقف شده | ببینید کدام خط‌ها اعمال شده و بقیه را تک‌تک اجرا کنید |
| شک به نفوذ | کاربر، scheduler، script، netwatch، DNS و container ناشناس | [گزارش رخداد](INCIDENT-2026-12-25.md) |

</div>
