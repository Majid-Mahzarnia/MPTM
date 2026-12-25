<div dir="rtl" align="right">

# تاریخچه تغییرات

- ۲۶ دسامبر: [آناتومی حمله و تطبیق CVE](ATTACK-ANALYSIS-2026-12-26.md)؛ ارتقای RouterOS لازم است.

- ۲۶ دسامبر: پس از آزمایش ۱۵ دقیقه‌ای، مسیر فعال از SSTP به IPsec منتقل شد و نگهبان برگشت خودکار اضافه شد. [وضعیت زنده](../live-state-2026-12-25.md)

- ۲۵ دسامبر: حذف بدافزار روتر خارج و حساب VPN ناشناس روتر ایران، محدود کردن دسترسی مدیریت و پورت تونل‌ها، حذف حساب‌های بلااستفاده؛ خاموش بودن V4.1 مشخص شد و تنظیمات پاک‌سازی‌شده منتشر شد. [گزارش رخداد](INCIDENT-2026-12-25.md)
[English changelog](../CHANGELOG-2026-12.md) · [تاریخچه شکست با جزئیات](FAILURES.md)

- ۲۳ دسامبر: baseline تمیز، هویت IR/UN، NTP، IPv6 غیرفعال، ارزیابی تونل‌ها و ریبوت تاریخی؛ هفت مسیر نگهداری شدند.
- ۲۳–۲۴ دسامبر: GRE روی IPsec، آزمون scoped، Shadow Manager، OSPF، Probeهای مستقل، Signal/ACK اولیه، HAProxy و Database Loader آماده شدند. انتشار runtime دیتابیس در GitHub به خواسته مالک حذف شد.
- ۲۴ دسامبر: خطای NAT روی TCP برطرف شد؛ Split ایران/خارج با شواهد HTTP و شمارنده، ۱۹۸۰ CIDR، LKG و Scheduler هر۶h.
- V1: Heartbeat global و Watchdog؛ V2: route pair invalid؛ V3: Apply با نام یکتا؛ V4: اصلاح تراکنش Signal/ACK و Renewal، آزمون کنترل‌شده IPsec و Timed Rollback و گردش توکن.
- V4.1: Health Local، Startup Gate پس از شکست Cold Boot ایران؛ Reboot جداگانه هر دو روتر PASS و Agent/MCP برگشت. سایر تست‌ها طبق scope کاربر انجام نشدند.
- ثبت مستندات دو زبانه، تصویرها، کد کنترل‌پلین، SHA256، Rollback، پرامپت‌های ادامه AI و جدول تطبیق همه ۳۳ معیار اولیه. انتشار رسمی هیچ تغییری روی Production نمی‌دهد.

</div>
