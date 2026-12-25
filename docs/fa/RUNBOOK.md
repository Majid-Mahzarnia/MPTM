> **Historical (2026-12-26):** describes the removed V4.1 design. Current design: [README](../../README.md).

<div dir="rtl" align="right">

# راه‌اندازی، نگهداری، مراقبت‌ها و بازیابی ساده
[English operations runbook](../operations-runbook.md) · [نسخه و هش](https://github.com/Majid-Mahzarnia/MPTM/blob/v4.1.0/releases/v4.1.0/README.fa.md)

## پیش از کار
مدیریت مستقیم هر دو روتر و کنسول اضطراری را حفظ کنید؛ Backup خصوصی رمزنگاری‌شده و Export پاک‌سازی‌شده تهیه کنید. Backup واقعی خارج دستگاه هنوز Restore عملی تأییدشده ندارد. هیچ رمز، PSK، Token، IP عمومی، WAN Gateway، MAC یا لاگ خام را در GitHub نگذارید. تغییر Rule/Port مدیریت، ارتقا، ریبوت، حذف، Reset و آزمایش قطع بدون مجوز ممنوع. در RouterOS از Ctrl+L استفاده کنید، نه دستور clear؛ بلوک Paste یک خط با semicolon. هویت دستگاه را قبل از تغییر احراز کنید.

## نصب روی baseline سازگار یا بازیابی
1. نسخه و SHA256 را تطبیق دهید. روی روترهای سالم فعلی هیچ نصب مجددی لازم نیست.
2. برای محیط جدید، ابتدا در Lab شبکه خصوصی، آدرس WAN/Gateway خصوصی، گواهی‌ها و احراز هویت، هفت تونل مستقل، نتایج Probe، جدول OSPF و 128 توکن هر طرف، route commentهای یکتا، Safe-Static، DNS و NAT/Firewall پایه را طبق [Inventory](DEPLOYMENT.md) آماده کنید. بسته کنترل‌پلین Installer روتر خام نیست.
3. هر دو در حالت Static محافظت‌شده؛ Worker/Watchdogهای لازم متوقف شوند. V4 STAGE روی هر دو فقط برای baseline سازگار و اگر قبلاً Stage نشده. سپس V4.1 STAGE فقط IR؛ ۱۶ مشاهده واقعی بدون تغییر Route، خروجی LOCAL HEALTH PRECHECK PASS و V4.1 STAGED الزامی است. پس از آن فایل CLI دقیق Startup Gate فقط روی IR اجرا شود؛ Worker فعال را متوقف نمی‌کند. UN تغییر نکند.
4. ACTIVATE ابتدا UN و سپس IR؛ Rollback مستقل هر روتر هشت دقیقه مسلح است. پس از ACK مشترک تازه و Route صحیح و تست Agent، قبل از انقضا Rollback هر دو غیرفعال و X و شمارنده بدون تغییر ثبت شود. اگر Timer گذشته باشد، X به‌تنهایی تأیید Dynamic نیست. Worker و run-count/log را بررسی کنید.
5. ریبوت مجاز آینده جداگانه؛ اول UN، تأیید، سپس IR. Gate در IR حداقل 60s منتظر Probe می‌ماند؛ در این مدت Watchdog/Blackhole طبیعی است. پس از اتصال، دو دقیقه تا negotiation فرصت دهید؛ از دست‌کاری مسیر به قصد سرعت بخشیدن پرهیز کنید.

## فرمان‌های بررسی

</div>

<div dir="ltr" align="left">

```routeros
/system identity print; :put [/system resource get uptime]; /system scheduler print detail without-paging; /system script job print
```

</div>

<div dir="rtl" align="right">

**IR**

</div>

<div dir="ltr" align="left">

```routeros
/import file-name=MPTM-IR-V4-CHECK.rsc
```

</div>

<div dir="rtl" align="right">

**UN**

</div>

<div dir="ltr" align="left">

```routeros
/import file-name=MPTM-UN-V4-CHECK.rsc
```

</div>

<div dir="rtl" align="right">

**Agent**

</div>

<div dir="ltr" align="left">

```bash
clear; curl -4 -sS --max-time 10 https://ifconfig.io; echo; curl -4 -IsS --max-time 10 https://example.com/ | head -n 1
```

</div>

<div dir="rtl" align="right">

IP خروجی را خصوصی با مقدار UN مقایسه کنید. مقصد example.com فقط نمونه؛ یک نشانی داخلی مورد تأیید برای Split انتخاب کنید. نتیجه MCP، HTTP و داده تازه بازار سه شواهد جداگانه‌اند.

## بازیابی اضطراری (بدون حذف Kill Switch)
در صورت مشکل negotiation، ارتباط مدیریتی مستقل هر دو را احراز کنید. ابتدا UN و سپس IR حالت محافظت‌شده Static.

</div>

<div dir="ltr" align="left">

```routeros
/system script run MPTM-Safe-Static
```

</div>

<div dir="rtl" align="right">

مسیر رفت‌وبرگشت هر دو باید روی همان تونل رمزنگاری‌شده سالم باشد؛ Agent مجدداً بررسی شود. همه هفت Route فعال نشوند. برای بازگرداندن Startup Gate، روی IR فایل <code dir="ltr">MPTM-IR-V41-STARTUP-GATE-ROLLBACK.cli.txt</code> را اجرا کنید؛ ابتدا Safe-Static را اجرا می‌کند و سپس on-event ذخیره‌شده را بازمی‌گرداند. سپس در صورت نیاز <code dir="ltr">MPTM-IR-V41-ROLLBACK.rsc</code> برای Source قدیمی Worker و Rollback اصل V4 برای نسخه پیش از V4. Restore کامل Backup فقط در Maintenance مجاز و با کنسول؛ نتیجه فرضی PASS ممنوع.

## تشخیص خطا و مراقبت‌ها
| نشانه | مسیر بررسی/اقدام امن |
|---|---|
| Peer Up ولی HTTPS Timeout | Capture هدف مشخص روی تونل/WAN، حفظ Source LAN تا UN و NAT درست؛ DNS سالم به معنی TCP سالم نیست. |
| Probe Up و Master Blackhole | done-tests، آستانه RTT/Loss، لاگ Health، uptime، Gate. آستانه‌ها برای ثبت PASS تضعیف نشوند. |
| Signal/ACK ناسازگار | OSPF، توکن تازه متناظر، Live Proof، Watchdog. دو توکن همان تونل در Renewal طبیعی؛ stale یا تضاد Fail-Closed. |
| خطای HAProxy | Container، Mount، LF پایان فایل، TCP8443، SNI، DNAT، Route برگشت و TLS Backend؛ SSL verification خارجی را کورکورانه خاموش نکنید. |
| DNS Hijack یا Timeout | جدول FOREIGN، lookup-only، output mangle، NAT و guard پورت 53/853؛ هیچ DNS خارجی مستقیم از WAN ایران. |
| خطای دیتابیس | Scheduler، active/LKG و STAGE؛ فایل نامعتبر نباید active را پاک کند. توقف تراکنش ناقص نیازمند بررسی است. |
| قطع مدیریت | کنسول مستقل/Backup خصوصی؛ Rule WAN یا مدیریت را حدسی تغییر ندهید. |
| IPsec Down | آخرین وضعیت قبلی Down بود؛ endpoint route، GRE Running و Policy require باید با مجوز readback شود. از GRE خام برای مسیر محافظت‌شده استفاده نکنید. |

[پذیرش](ACCEPTANCE.md) · [تاریخچه شکست‌ها](FAILURES.md) · [پرامپت فارسی](../ai/CONTINUATION.fa.md)

</div>
