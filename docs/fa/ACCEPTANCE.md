> **Historical (2026-12-26):** describes the removed V4.1 design. Current design: [README](../../README.md).

<div dir="rtl" align="right">

# پذیرش، شواهد واقعی و محدودیت‌ها
[English evidence](../acceptance-matrix.md) · [English T01–T33](../acceptance-t01-t33.md)

| آزمون | وضعیت | شاهد |
|---|---|---|
| مدل آفلاین V4 | PASS آفلاین | ۱۰ سناریو Python؛ نه اجرای RouterOS |
| Stage/Activation V4 | PASS واقعی | Import دوطرفه، Workerها و Route صحیح |
| Renewal و گردش توکن | PASS واقعی | ACK مشترک و 31→16 |
| تغییر SSTP به IPsec | PASS کنترل‌پلین | 11:53:00 تا 11:53:56، ACK40→47؛ غیرفعال کردن Probe، نه قطع فیزیکی |
| Timed Rollback | PASS | Safe-Static هر دو در انقضا و افزایش Run-count |
| Reboot UN | PASS بازیابی | 12:40:02 Route Invalid → 12:41:03 ACK27، ۶۱ ثانیه؛ ACK28 و MCP ساعت 12:41:27 |
| IR قبل از Gate | FAIL، اصلاح شد | بعد از دو ریبوت Master پیش از آمادگی Probe در Blackhole ماند؛ Restart پس از آماده‌شدن Probe موفق شد |
| V4.1 Stage | PASS | انتخاب پیوسته SSTP در مشاهده 4 تا 16، بدون تغییر Route |
| V4.1 فعال | PASS | 12:57:54 Health=SSTP، 12:58:25 ACK17؛ Agent صحیح و لغو Rollback |
| Reboot IR با Gate | PASS بازیابی | 13:08:36 Route Invalid، 13:09:42 Master launch، 13:09:52 Health=SSTP، 13:10:07 Request17، 13:10:23 ACK17؛ ۱۰۷ ثانیه؛ ACK18/19 بعدی |
| Agent/مفید | PASS | 13:11:49 خروج خارجی درست و HTTP/2 200 |
| MCP نهایی | PASS بعد از Retry | اولین timeout، سپس OK ساعت 13:12:21 |
| Failover فیزیکی/نامتقارن، تمام قطع و Capture نشت | NOT TESTED | کاربر آزمون نهایی را به Reboot محدود کرد |
| IPsec کاربردی یا Failback | NOT TESTED | آخرین Probe پیشین Down؛ وضعیت پس از بوت آخر تأیید نشده |
| DB تغییر واقعی/Recovery ناقص | NOT TESTED | بدون تغییر و LKG=1980 و scheduler6h تأیید شد |
| HAProxy TLS خارجی روی Backup | NOT TESTED | Route مشاهده شد نه TLS خارجی |
| CPU/RAM Peak و Restore کامل خارج دستگاه | NOT TESTED | پیشنهاد آینده |

زمان ۶۱ و ۱۰۷ ثانیه فاصله Route Invalid تا ACK کنترل‌پلین است، نه SLA قطعی کاربردی. Blackhole در ریبوت مشاهده شد ولی عدم نشت مطلق بدون Capture قبول نیست. Testهای بازار مالی یا تازگی داده از MCP test_connection نتیجه نمی‌شوند.

![بازیابی ریبوت](../diagrams/boot-fa.svg)

## تطبیق همه معیارهای طرح اولیه T01–T33
| ID | معیار | وضعیت و محدودیت |
|---|---|---|
| T01 | تونل‌های مستقل | PARTIAL؛ تاریخچه هفت تونل، SSTP فعلی، IPsec آخرین Down |
| T02 | L2 به‌صورت L3 | PARTIAL؛ Interface مجزا، Capture حلقه/ Broadcast کامل موجود نیست |
| T03 | قطع تونل اصلی | PARTIAL؛ Probe قطع و ACK IPsec، نه قطع فیزیکی و تست عدم نشت |
| T04 | Failback | NOT TESTED؛ بازگشت در Reboot مستقل از Failback خودکار |
| T05 | همه تونل‌ها قطع | PARTIAL؛ Blackhole تاریخی و ریبوت، Capture all-LAN جدید انجام نشده |
| T06 | توقف Controller | PARTIAL؛ لاگ و Guard مشاهده شد، Capture کامل نه |
| T07 | قطع یک‌طرفه | NOT TESTED؛ مدل آفلاین PASS |
| T08 | ایران مستقیم | PASS؛ HTTP 200 و شمارنده NAT/Mangle |
| T09 | خارج/ناشناس از UN | PASS؛ IP خروج مورد انتظار خصوصی و HTTPS 200 |
| T10 | استثناها/تعارض | NOT TESTED؛ ماتریس کامل انجام نشده |
| T11 | FastTrack/Connection Tracking | NOT TESTED؛ Capture عبور غیرمجاز کامل نیست |
| T12 | Output خود روتر | PARTIAL؛ Probe/DNS مشاهده شد نه همه خروجی |
| T13 | DNS ایرانی/خارجی/داخلی | PARTIAL؛ resolution و HTTPS، ماتریس کامل نه |
| T14 | DNS hijack/leak | PARTIAL؛ Guard تاریخی، DoH/نشت کامل نه |
| T15 | قطع DNS یا همه تونل‌ها | NOT TESTED |
| T16 | قطع منابع دیتابیس | NOT TESTED؛ کد رد خطا دارد اما Fixture زنده نه |
| T17 | فایل خراب/خالی/اختلاف | PARTIAL؛ اعتبارسنجی دو منبع و کد، Fixture خطا نه |
| T18 | GitHub outage/conflict | OUT OF SCOPE؛ انتشار runtime دیتابیس حذف شد |
| T19 | آپدیت دیتابیس با ترافیک | PARTIAL؛ no-change PASS، interrupt/update واقعی نه |
| T20 | HAProxy بدون NAT خصوصی | PARTIAL؛ Route و no-NAT، درخواست خارجی کامل نه |
| T21 | CDN/TLS/SNI | NOT TESTED؛ کانفیگ تاریخی موجود |
| T22 | تغییر تونل در اتصال فعال | NOT TESTED؛ قطعی کاربردی/نشت کامل نه |
| T23 | MTU/MSS/Throughput | PARTIAL؛ DF/Ping تاریخی، Throughput فعلی نه |
| T24 | CPU/RAM/Storage | PARTIAL؛ Idle تاریخی، بار واقعی نه |
| T25 | Iran Reboot/no-leak | PARTIAL برای معیار کامل؛ **Recovery PASS**، Capture نه |
| T26 | Foreign Reboot/HAProxy | PARTIAL برای معیار کامل؛ **Recovery PASS**، TLS خارجی نه |
| T27 | Reboot بدون منابع | NOT TESTED |
| T28 | Rollback عملی و مدیریت | PARTIAL؛ Safe-Static زمان‌دار و Agent، Restore خارج دستگاه نه |
| T29 | IPv6 کنترل‌شده | PARTIAL؛ baseline غیرفعال، Capture جدید نه |
| T30 | WAN مشترک قطع | NOT TESTED؛ نقطه شکست مشترک |
| T31 | SSH Forwarding Native | PARTIAL؛ TCP تاریخی، محدودسازی کامل نه |
| T32 | SSH inter-router L3 | BLOCKED؛ TUN/TAP Native اثبات نشده |
| T33 | SSH reconnect/reboot | PARTIAL؛ مدیریت مستقیم برگشت، SSH L3 پذیرفته نشده |

این جدول با ۳۳ معیار سند اولیه هم‌ارز است و دامنه آخرین آزمون کاربر را گسترش نمی‌دهد.

</div>
