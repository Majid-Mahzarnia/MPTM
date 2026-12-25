> **Historical (2026-12-26):** describes the removed V4.1 design. Current design: [README](./README.md).

<div dir="rtl" align="right">

> **طرح جامع به‌روزشده بر مبنای وضعیت اجرایی.** قواعد و محدوده اولیه حفظ شده‌اند. وضعیت‌های واقعی در [معماری فارسی](docs/fa/DEPLOYMENT.md)، [پذیرش و ۳۳ معیار](docs/fa/ACCEPTANCE.md) و [Release](https://github.com/Majid-Mahzarnia/MPTM/blob/v4.1.0/releases/v4.1.0/README.fa.md) ثبت شده‌اند. انتشار runtime دیتابیس به GitHub با تصمیم مالک حذف شد. این سند مجوز تغییر روتر سالم نیست. [English](docs/en/MASTER-PLAN.md).

# Multi-Protocol Tunnel Manager (MPTM)

## Master Design & Implementation Plan

نسخه سند: 1.3 (As-built) | تاریخ: 2026-12-24 | وضعیت: عملیاتی در محدوده پذیرش Reboot، V4.1 + Startup Gate

این سند مرجع محدوده، تصمیمات معماری، وضعیت اجرایی، کنترل تغییر و پذیرش پروژه است. مقادیر تأییدشده جایگزین UNKNOWN تاریخی شده‌اند؛ مقادیر خصوصی عمداً حذف و سنجش‌های انجام‌نشده صریح ثبت شده‌اند. نصب روتر خام نیازمند پیش‌نیازها و تأیید مالک است.

## 1. قواعد حاکم بر پروژه

- حدس زدن، ساختن IP، نام Interface، خروجی فرمان، نتیجه تست، نسخه، ظرفیت، Credential، URL منبع یا ادعای اجرای انجام‌نشده ممنوع است.
- داده نامعلوم با UNKNOWN و تست انجام‌نشده با NOT TESTED مشخص می‌شود. نتیجه ناقص PARTIAL و شکست FAIL است؛ PASS فقط با شواهد واقعی.
- اطلاعات تاریخی جایگزین ممیزی زنده نیستند. تعارض اطلاعات باید ثبت و رفع شود؛ نه اینکه پنهانی یکی انتخاب شود.
- شروع هر مرحله با Read-only discovery است. هیچ تغییر Production، ارتقا، reboot، حذف، reset، تغییر مسیر مدیریت یا Firewall بدون تأیید صریح انجام نمی‌شود.
- محدوده این سند ثابت است؛ تغییر معماری یا افزودن قابلیت نیازمند تأیید مالک است. پیشنهادهای جدید جداگانه ثبت می‌شوند.
- دستورات بعدی باید متناسب با نسخه واقعی RouterOS و قابلیت دستگاه باشند؛ ابتدا syntax و پیش‌نیازها بررسی شوند. دستورات غیرقابل بازگشت یا اجرای اسکریپت ناشناس ممنوع.
- خروجی‌ها باید قابل تکرار، idempotent، دارای pre-check، post-check و rollback باشند. از ایجاد Rule تکراری یا تغییر Rule نامرتبط جلوگیری شود.
- هیچ Secret در GitHub، export عمومی، log، screenshot یا گزارش درج نشود. داده حساس در خروجی ممیزی redact شود.
- امنیت و جلوگیری از نشت مقدم بر سرعت، سپس پایداری، مصرف منابع و سادگی است. هیچ بهینه‌سازی نباید Kill Switch را تضعیف کند.
- تکمیل پروژه فقط پس از تست عملی هماهنگ‌شده reboot هر دو دستگاه، بازیابی خودکار و ثبت شواهد ممکن است.

## 2. اهداف و محدوده

دو MikroTik با IPv4 عمومی ثابت، بدون IPv6 عمومی، با یک Interface فیزیکی در خارج. ایران Master و خارج Peer، Internet Gateway و میزبان HAProxy است. همه پردازش‌ها روی خود MikroTik انجام می‌شوند؛ هیچ VPS، Worker، SQL، سرویس پردازشی یا Container اضافی مجاز نیست. تنها Container نهایی HAProxy خارج است.

اهداف: ورودی CDN به Backend ایران؛ خروج مستقیم مقصد ایرانی؛ خروج خارجی و ناشناس صرفاً تونل؛ استثناهای دستی؛ Split DNS؛ مدیریت خودکار دیتابیس؛ Failover/Failback؛ کمترین سربار و مصرف RAM/CPU؛ حفظ سرویس‌های موجود.

## 3. معماری منطقی

</div>

<div dir="ltr" align="left">

```mermaid
flowchart TD
 U[Internet Users] --> C[CDN]
 C --> F[Foreign MikroTik WAN]
 F --> H[HAProxy Container]
 H <--> T[Independent Tunnel Interfaces]
 T <--> I[Iran MikroTik Master]
 I <--> L[Internal Networks and Backends]
 L --> I
 I -->|Iran or approved exception| W[Iran WAN]
 I -->|Foreign or unknown| T
 T --> F
 F --> E[Foreign Internet]
 I -->|No healthy tunnel| D[Drop]
```

</div>

<div dir="rtl" align="right">

شبکه VETH/Bridge کانتینر از WAN جداست. تونل‌های L2 به LAN یا یکدیگر Bridge نمی‌شوند. هر تونل مسیر L3 مستقل دارد. مسیر رفت و برگشت شبکه‌های خصوصی بدون NAT است. NAT فقط در مرز اینترنت و انتشار Container در صورت نیاز. Default Gateway موجود تغییر نمی‌کند؛ Policy Routing مستقل برای شبکه‌های مشمول اعمال می‌شود.

## 4. اطلاعات واقعی محیط و وضعیت جاری

| داده | مقدار و وضعیت مستند |
|---|---|
| مدل، معماری، نسخه و Package | IR RouterOS 7.13.3 x86؛ UN RouterOS 7.13.4 x86؛ Container در UN نصب و استفاده شد. |
| CPU، RAM، Storage و baseline | گزارش baseline تاریخی: IR 4 CPU و UN 2 CPU، هر دو RAM 1952 MiB و disk 5.9 GiB. CPU Idle حدود صفر؛ RAM IR≈7% و UN≈3.6% تاریخی. بار Peak و فضای آزاد فعلی اندازه‌گیری نشده‌اند. |
| Interface، WAN، Gateway، MTU | WAN هر دو ether1؛ LAN ایران ether2؛ WAN IP و Gateway واقعی خصوصی و در Repo منتشر نمی‌شوند. MTU: SSTP/L2TP=1450، GRE=1476، GRE-IPsec=1420، VXLAN=1450. |
| LAN، GW سرورها و Container | 192.168.176.0/24، GW/DNS برابر 192.168.176.254؛ Agent .108، Atlas .109، میزبان .110. HAProxy bridge 172.30.100.1/24 و VETH .2. |
| Routing/Policy/NAT/Firewall | FOREIGN و MPTM-CONTROL مجزا، Blackhole distance254 در هر مسیر، IR split/domestic NAT و no-inter-site NAT؛ UN foreign SNAT و Route برگشت؛ Routeهای اختصاصی Probe. ترتیب کامل FastTrack و raw، و Capture جامع عدم bypass آزمون نشده‌اند. |
| مدیریت و Recovery | SSH مستقیم هر دو روتر بعد از Reboot احراز شد. Safe-Static زمان‌دار و Rollback Source آزموده شد. Backupهای خصوصی موجود؛ Restore کامل خارج دستگاه و کنسول اضطراری مستقل از هر خرابی آزمایش نشده. |
| Container/image/mount/startup | HAProxy UN، image 3.2-alpine (3.2.29 تاریخی)، mount مسیر config، ریشه containers/haproxy، Start-on-boot فعال گزارش‌شده؛ Listener TCP8443. |
| HAProxy/CDN/TLS/Backend | SNI passthrough و DNAT 443→8443 مشاهده شده؛ Backend HTTPS در LAN. FQDNها در Template نمونه، نام واقعی خصوصی. TLS خارجی نهایی/CDN روی Backup آزمایش نشده. |
| DNS | DNS روتر ایران .254؛ DNS خارجی فقط FOREIGN، resolverهای خارجی شناخته‌شده طبق baseline، DNS داخلی/ایرانی از مسیر تأییدشده، کنترل UDP/TCP53 و DoT/DoQ. آزمون کامل domain classification و secondary failover باقی. |
| Scope و استثناها/Force | LAN 192.168.176.0/24؛ MPTM-DIRECT-ALLOWED دارای 1980 CIDR معتبر؛ Force/Manual/Foreign DNS/Domestic DNS و اولویت Ruleها در Inventory. تست همه تعارض‌ها NOT TESTED. |
| GitHub/Branch/Path/Authentication | Majid-Mahzarnia/MPTM، main، deployment و docs و releases/v4.1.0؛ انتشار مستندات با اتصال GitHub مجاز. Token و کلیدها خصوصی. انتشار runtime دیتابیس از RouterOS حذف شده. |
| سقف مصرف منابع و SLA | عدد SLA مصوب اعلام نشده؛ شواهد کنترل‌پلین واقعی 61s برای UN و 107s برای IR تا ACK پس از Reboot. این اعداد قطعی کاربردی یا SLA نیستند. Benchmark بار/Throughput هنوز تصویب/تست نشده. |

مقادیر خصوصی به‌عمد جدا از Repo نگهداری می‌شوند؛ مقدار اندازه‌گیری‌نشده با عدد فرضی جایگزین نشده است.

## 5. خانواده‌های تونل و انتخاب

| گزینه | نوع | بستر | سربار پایه تقریبی / ملاحظه |
|---|---|---|---|
| IPIP | L3 | IPv4 protocol 4 | 20 bytes |
| GRE | L3 | protocol 47 | حداقل 24 bytes |
| EoIP | L2 | GRE | حدود 42 bytes |
| VXLAN | L2 | UDP | حدود 50 bytes با Ethernet داخلی |
| L2TPv2 | L3 PPP | UDP | متغیر |
| L2TPv3 Ethernet | L2 | IP/UDP | متغیر؛ پشتیبانی نسخه بررسی شود |
| 6to4 + IPIPv6 | L3 ترکیبی | IPv4 protocol 41 | حدود 60 bytes |
| WireGuard | L3 | UDP | حدود 60 bytes روی IPv4، بدون padding |
| IPsec | L3 | ESP یا UDP encapsulation | متغیر |
| OpenVPN UDP/TCP | L3 | UDP/TCP | متغیر؛ قابلیت نسخه بررسی شود |
| SSTP | L3 | TLS/TCP | متغیر |

IPIPv6 بدون IPv6 عمومی تنها با بستر IPv6-over-IPv4 قابل بررسی است؛ پشتیبانی دقیق، آدرس‌دهی، MTU و مسیر برگشت باید آزمایش شوند. GRE و EoIP خانواده مستقل انتقال نیستند. همه گزینه‌ها کاندید هستند نه الزام فعال‌سازی هم‌زمان. اولویت نهایی با Benchmark از ایران و ظرفیت واقعی تعیین می‌شود. رمزنگاری وابسته به حساسیت داده و سناریو است؛ تونل خام محرمانگی و اصالت داده را تضمین نمی‌کند. محدودسازی peer در Firewall جایگزین رمزنگاری نیست. SSTP شبیه TLS است اما هیچ پروتکلی تضمین غیرقابل شناسایی بودن یا شباهت کامل به مرورگر ندارد. پورت مشترک به معنای پروتکل مشترک نیست. تداخل listener با HAProxy بررسی شود.


### 5.1. SSH-based inter-router IP tunnel — نسخه 1.2

هدف اصلی SSH در MPTM یک تونل مستقل انتقال IP بین دو MikroTik، هم‌رده سایر کاندیدهای تونل، برای routing دوطرفه TCP/UDP/ICMP، HAProxy به Backend، خروج اینترنت خارجی، failover/failback و بدون NAT خصوصی است؛ نه صرفاً مدیریت یا WinBox. تست مقدماتی SSH forwarding و نشست 296 ثانیه‌ای WinBox شاهد پایداری نسبی transport TCP است، نه اثبات IP tunneling. امکان TUN/TAP یا روش Native معادل روی هر دو RouterOS باید با شواهد بررسی شود. SSH port forwarding معمولی فقط TCP است و جایگزین L3 نیست. در صورت نبود قابلیت Native، وضعیت BLOCKED ثبت شود؛ هیچ Container، Worker یا تغییر معماری بدون تأیید مجاز نیست. در صورت اثبات قابلیت، همان معیارهای سایر تونل‌ها شامل MTU/MSS، throughput، latency، CPU/RAM، احراز هویت کلیدی و host key، reconnect، reboot، مسیر برگشت و Kill Switch اعمال شوند. مسیر endpoint فقط برای ترافیک زیرساخت مجاز pin شود. اولویت پس از benchmark تعیین شود.


## 6. Tunnel Manager

ایران مرکز تصمیم‌گیری است. هر تونل subnet مستقل و مسیر probe اختصاصی دارد؛ مسیر endpoint بیرونی به WAN pin می‌شود تا recursion رخ ندهد. تنها یک مسیر عادی فعال و تعداد محدودی standby بر اساس منابع. مسیرهای L2 نیز با IP روی interface مجازی به صورت routed استفاده می‌شوند.

Health check از ایران: وضعیت interface، دسترسی peer داخل تونل، مسیر واقعی اینترنت خارجی، latency/loss و DNS. probe هر تونل نباید از تونل دیگر یا WAN مستقیم پاسخ بگیرد. بررسی سمت خارج برای مسیر برگشت و HAProxy لازم است. ICMP سبک؛ تست کاربردی دوره‌ای محدود؛ عدم اتکا به Running یا یک مقصد probe. آستانه شکست، بازیابی، interval، hysteresis، hold-down و اولویت پس از اندازه‌گیری تعیین می‌شوند. تغییر مکرر مسیر ممنوع. Failback پس از پایداری، انتخاب دستی با حفظ Kill Switch، ثبت تغییر وضعیت و علت.

هماهنگی مسیر دوطرفه باید با روش Native کم‌مصرف و قابل آزمون انجام شود. خرابی کنترلر نباید به WAN ایران fallback ایجاد کند. روش هماهنگی جاری OSPF کنترل مجزا و Signal/ACK تراکنشی V4 با Live Proof است؛ race، split-brain، مسیر نامتقارن، قطع control plane و sessionهای موجود بررسی شوند. تغییر تونل لزوماً حفظ تمام TCP sessionها را تضمین نمی‌کند. MTU/MSS برای هر تونل جداگانه اندازه‌گیری شود؛ fragmentation و PMTUD بررسی شوند. خرابی WAN مشترک یا IP عمومی با تنوع پروتکل حل نمی‌شود.

## 7. Policy Routing و Kill Switch

ترتیب منطقی: شبکه‌های محلی و مسیر برگشت HAProxy؛ endpoint و کنترل تونل صرفاً برای ترافیک زیرساخت مجاز؛ استثناهای صریح؛ Force Tunnel؛ IP ایران معتبر؛ سایر IPها شامل ناشناس به تونل. تعارض استثنا و Force Tunnel قبل از اجرا با مالک حل شود؛ پیش‌فرض امن Tunnel Only است.

جدول اختصاصی خارجی با مسیرهای سالم و Blackhole نهایی؛ lookup بدون fallback به Main. Firewall مستقل مانع خروج مستقیم خارجی غیرمستثنی از WAN ایران است. هم Forward و هم Output (خود روتر، fetch، DNS، probe) پوشش داده شوند. FastTrack و connection marks، established connections، NAT state و rule ordering بررسی شوند. ترافیک برگشت HAProxy به subnet کانتینر باید پیش از policy عمومی مسیر درست داشته باشد. هیچ rule عمومی established نباید Kill Switch را دور بزند. IPv6 عمومی موجود نیست؛ مسیر خروج IPv6 کنترل‌نشده ممنوع، اما IPv6 داخلی لازم برای تونل ترکیبی نباید کورکورانه مسدود شود.

| شرایط | ایران معتبر | خارجی/ناشناس | استثنا |
|---|---|---|---|
| تونل سالم | WAN ایران | تونل | سیاست دستی |
| اصلی قطع | WAN ایران | standby سالم | سیاست دستی |
| همه قطع | WAN ایران | DROP | سیاست دستی |
| کنترلر متوقف | WAN ایران | مسیر سالم یا DROP | سیاست دستی |
| startup | پس از WAN | DROP تا سلامت | سیاست دستی |

NAT: خروج مستقیم در ایران، خروج خارجی در خارج، بدون NAT روی مسیر خصوصی HAProxy و LAN. مسیر برگشت Backend از gateway فعلی بررسی شود. سیاست ورودی CDN جدا از خروجی کاربران است.

## 8. HAProxy و CDN

انتقال کانفیگ فعلی بدون تغییر غیرمرتبط Backend، SNI، TLS و دامنه. CDN Origin به IPv4 عمومی خارج فقط پس از تست مستقیم خارج تغییر کند. Backendها با آدرس خصوصی واقعی و route دوطرفه. HAProxy از انتخاب تونل بی‌اطلاع است. بررسی TLS mode، certificate/SNI، health check، timeout، اتصال طولانی، IP واقعی کاربر (فقط اگر نیاز و پشتیبانی Backend تأیید شد)، محدودسازی ورودی CDN، پورت‌ها، mount و startup خودکار. در صورت TLS passthrough امکان افزودن HTTP header وجود ندارد؛ PROXY protocol فقط با پشتیبانی دوطرفه. HAProxy ایران تا پایان تست و تأیید rollback حفظ شود؛ حذف نهایی جداگانه تأیید شود. قطع تمام تونل‌ها باید Backend را unavailable کند، نه انتشار مستقیم ناخواسته.

## 9. IP Intelligence Manager

همه دریافت، اعتبارسنجی، پردازش و انتشار از خود MikroTik ایران؛ بدون پردازش خارجی. منابع کاندید: RIPE NCC delegated statistics، RIPEstat country resources، RIRهای دیگر، RIPE RIS/BGP، MaxMind GeoLite2، IPinfo، IP2Location؛ GitHub: ipverse/country-ip-blocks، ipverse/geo-ip-blocks، farshidmousavii/iran-ip-ranges، ravenscourt/xylem-ip-db، bootmortis/iran-hosted-domains، Chocolate4U/Iran-v2ray-rules. نام‌ها کاندید تاریخی هستند؛ وجود، تازگی، مجوز، فرمت، استقلال و کیفیت هر منبع پیش از انتخاب بررسی شود. هیچ URL دانلود حدسی ساخته نشود.

تخصیص RIR معادل مکان واقعی نیست؛ منابع مشتق از یک داده مستقل محسوب نمی‌شوند. فرمت سبک CIDR/TXT یا JSON کوچک؛ MMDB حجیم مناسب Native RouterOS نیست. دریافت HTTPS با certificate validation، timeout و محدودیت حجم؛ پردازش ترتیبی، جلوگیری از اجرای هم‌زمان، حذف موقت‌ها پس از پایان. بررسی syntax، prefix bounds، special/private/reserved ranges، overlap، تکرار، تغییرات غیرعادی و provenance. تجمیع فقط وقتی پوشش دقیق حفظ شود. اجرای RSC خارجی ممنوع. افزودن prefix جدید فقط با شواهد کافی؛ اختلاف یا ناشناس به تونل. حذف prefix معتبر فقط با شواهد معتبر، نه غیبت ناشی از قطعی منبع.

آخرین نسخه معتبر محلی پایدار است. قطع یک یا تمام منابع، GitHub، خطای TLS، فایل خالی یا ناقص باعث حذف لیست یا توقف شبکه نمی‌شود. قدیمی‌شدن فقط هشدار؛ حذف خودکار زمانی ممنوع. ریسک تغییر مالکیت/مکان prefix قدیمی پذیرفته نشده به عنوان تضمین صفر نشت؛ هشدار و بررسی اصلاحی لازم است. به‌روزرسانی با staging و تغییر امن reference؛ در صورت عدم امکان atomic switch روی نسخه واقعی، روش بدون بازشدن مسیر ناخواسته طراحی و تست شود. نگهداری دو نسخه ممکن است RAM مصرف کند؛ سقف حافظه و روش جایگزین بررسی شود. در هر حال Kill Switch فعال بماند.

دوره پیشنهادی بررسی منابع هر شش ساعت، retry محدود با backoff، بدون loop پرمصرف. مقادیر نهایی پس از تست. ثبت نسخه، زمان آخرین موفقیت، تعداد prefix، اختلاف و خطا؛ SHA256 در صورت قابلیت واقعی Native، در غیر این صورت روش معتبر جایگزین با تأیید مالک. هیچ ادعای hash ساختگی.

## 10. GitHub

**تصمیم نهایی مالک:** انتشار runtime دیتابیس از روتر به GitHub از محدوده حذف شد. Repo اکنون مرجع مستندات، کانفیگ‌های پاک‌سازی‌شده، کد و Release است. توضیحات زیر سابقه طرح اولیه‌اند، نه دستور فعال‌سازی انتشار runtime.

مالک repository را معرفی و اتصال را مجاز می‌کند. فقط یک فایل نهایی داده در branch/path مورد تأیید تغییر می‌کند؛ هیچ README، workflow، فایل کمکی یا تغییر repository settings بدون اجازه. سند حاضر یک تحویل مستندات جداگانه است و محل آن باید مشخص شود تا با محدودیت تک فایل دیتابیس تعارض نداشته باشد.

انتشار از MikroTik ایران با GitHub REST API و Token حداقل دسترسی؛ بررسی قابلیت encoding، محدودیت fetch/file/JSON و حجم روی نسخه واقعی. Commit فقط هنگام تغییر محتوای واقعی؛ timestamp نباید commit بی‌دلیل بسازد. بررسی SHA نسخه جاری و جلوگیری از overwrite هم‌زمان؛ خطای conflict/rate limit با retry محدود. Token در گزارش و repository ذخیره نشود. GitHub مقصد انتشار است نه پیش‌شرط فعال‌سازی دیتابیس محلی. فرمت نهایی یک فایل شامل IP و در صورت نیاز دامنه با بخش‌های قابل parse، پس از تست ظرفیت انتخاب شود. نام فایل و schema هنوز تعیین نشده‌اند.

## 11. Split DNS و DNS Hijacking

DNS ایرانی برای دامنه ایرانی شناخته‌شده جهت دریافت پاسخ متناسب با مبدأ ایران؛ DNS داخلی سازمان برای zone داخلی؛ DNS خارجی/ناشناس فقط از تونل. پسوند دامنه به تنهایی معیار قابل اعتماد نیست؛ فهرست دامنه معتبر و استثناهای دستی با precedence مشخص. دامنه ایرانی با پسوند غیرایرانی نیز پوشش داده شود. پاسخ CNAME و IP نهایی بررسی شود؛ ایرانی بودن دامنه مجوز مستقیم به IP خارجی نیست مگر استثنای صریح.

DNS عمومی خارجی مستقیم از WAN ایران ممنوع حتی با IP resolver شناخته‌شده؛ hijack مشاهده‌شده در محیط مبنای طراحی است. Resolver ایرانی مورد اعتماد و در صورت امکان transport رمزنگاری‌شده با اعتبارسنجی TLS؛ DNS خارجی نیز ترجیحاً رمزنگاری‌شده خصوصاً روی تونل خام. عدم fallback خارجی به ایرانی. Endpoint تونل با IP ثابت؛ bootstrap DNS و زمان معتبر برای TLS بدون حلقه وابستگی. DNS cache با TTL معتبر، کنترل recursion فقط برای شبکه‌های مجاز، جلوگیری از open resolver روی WAN.

کنترل DNS روتر و کلاینت‌ها، UDP/TCP 53، DoT و DoH؛ DoH روی HTTPS اشتراکی را نمی‌توان صرفاً با پورت تشخیص داد، بنابراین ادعای کنترل کامل بدون سیاست endpoint/client ممنوع. مسیر WAN فقط برای resolverهای ایرانی تأییدشده و queryهای مجاز. در قطع همه تونل‌ها DNS ایرانی و داخلی ادامه دارد، خارجی/ناشناس فقط cache معتبر و بدون query مستقیم؛ پس از TTL پاسخ جدید خارجی مسدود. عدم دسترسی DNS ایرانی نیز با resolver ایرانی جایگزین تأییدشده مدیریت شود، نه fallback ناخواسته.

قابلیت Conditional Forwarding، match-subdomain، CNAME، cache و DoH در نسخه واقعی RouterOS بررسی شود. اگر قابلیت لازم موجود نیست، blocker ثبت و گزینه ارتقای تأییدشده یا کاهش محدوده مطرح شود؛ Container اضافی بدون تغییر صریح محدوده مجاز نیست. فهرست دامنه حجیم ممکن است RAM را اشباع کند؛ انتخاب داده سبک و تست واقعی الزامی است.

## 12. استثناها و امنیت

گروه‌های منطقی مستقل: local networks، tunnel endpoints، Iran IP، direct IP، direct domain، force tunnel، protected networks، trusted DNS. نام نهایی پس از بررسی تداخل تعیین شود. استثناهای دستی توسط updater بازنویسی نشوند. Domain exception مبتنی بر IP مشترک CDN می‌تواند سرویس دیگر را مستثنی کند؛ TTL، CNAME، overlap و ریسک بررسی شود؛ استثنای مبهم پیش‌فرض Tunnel Only. محدودسازی دسترسی مدیریتی و API، least privilege، عدم انتشار DNS/management، peer allowlist، بررسی spoofing و anti-replay در پروتکل‌های دارای آن. زمان سیستم معتبر، certificate chain و rotation token. هیچ secret در سند یا GitHub.

## 13. مصرف منابع و عملیات

Native RouterOS script/scheduler/fetch/netwatch/routing/firewall/DNS؛ بدون Worker یا Container اضافی. عدم نگهداری چند دیتابیس حجیم، عدم route جداگانه برای هر prefix، عدم packet logging، عدم benchmark دائمی، عدم ECMP پیچیده. اندازه‌گیری CPU/RAM/storage قبل، حین update، هنگام peak traffic و failover. محدودیت زمان/حجم پردازش و توقف امن update در فشار منابع. فاصله probe و تعداد standby پس از baseline تعیین شود. logging فقط transition/error، rate limit و rotation؛ Zabbix در صورت وجود و تأیید، بدون وابستگی عملیاتی به آن.

## 14. Persistence و Startup

Firewall و Blackhole پایدار پیش از امکان خروج خارجی؛ WAN و مسیر endpoint؛ آخرین دیتابیس معتبر؛ تونل‌ها؛ probe؛ انتخاب route؛ DNS؛ HAProxy و health check؛ scheduler update. ترتیب واقعی boot RouterOS باید آزموده شود و صرفاً به ترتیب scheduler فرضی اتکا نشود. HAProxy Start On Boot، mount پایدار، image موجود و dependency check. هیچ پنجره نشت در reboot یا restart script. reboot هر دستگاه جداگانه و سپس سناریوی مشترک با هماهنگی مالک؛ بررسی دسترسی مدیریت، route، NAT، DNS، CDN، GitHub update و منابع پس از boot.

## 15. برنامه اجرایی و Gateها

| فاز | خروجی قابل تحویل | Gate |
|---|---|---|
| A | ممیزی read-only و inventory واقعی | تأیید مالک |
| B | backup/export امن، مسیر مدیریت اضطراری، IP Plan و طرح rollback | تأیید پیش از تغییر |
| C | بررسی قابلیت نسخه، انتخاب تونل‌های کاندید، تست مستقل MTU و عملکرد | شواهد واقعی |
| D | طراحی و اجرای route دوطرفه و failover هماهنگ | بدون NAT خصوصی |
| E | Policy Routing و Kill Switch قبل از فعال‌سازی خروج خارجی | تست عدم نشت |
| F | Database Manager محلی، منابع معتبر، GitHub تک فایل | تست قطعی منابع |
| G | Split DNS و کنترل hijack | تست query و مسیر |
| H | HAProxy خارج و تست مستقیم Backend | قبل از CDN |
| I | تغییر CDN Origin و تست سرویس | تأیید مالک |
| J | تست خرابی، منابع، session، reboot و rollback | معیارهای پذیرش |
| K | غیرفعال‌سازی HAProxy ایران و مستندات as-built | تأیید نهایی |

هر فاز شامل baseline، تغییر دقیق، دلیل، ریسک، پیش‌نیاز، روش اجرا، خروجی واقعی، معیار پذیرش و rollback است. در صورت FAIL توقف تغییرات وابسته؛ حفظ مسیر مدیریت و سرویس موجود. از تکرار ممیزی بدون دلیل یا تغییر معماری در میانه کار اجتناب شود.

## 16. ماتریس پذیرش

وضعیت واقعی هر ۳۳ معیار در [جدول پذیرش فارسی](docs/fa/ACCEPTANCE.md) و [English traceability](docs/acceptance-t01-t33.md) ثبت شد. Reboot جداگانه طبق آخرین محدوده کاربر PASS بازیابی است؛ no-leak کامل، Failover فیزیکی و سایر سناریوها بدون شاهد کافی PASS نیستند.

| ID | آزمون | انتظار |
|---|---|---|
| T01 | هر تونل منتخب مستقل | ارتباط واقعی دوطرفه |
| T02 | L2 به عنوان L3 | بدون loop/broadcast LAN |
| T03 | قطع تونل اصلی | standby سالم، بدون leak |
| T04 | بازیابی اصلی | failback پایدار |
| T05 | قطع همه تونل‌ها | خارجی و ناشناس DROP |
| T06 | توقف controller | بدون fallback WAN |
| T07 | خرابی یک‌طرفه مسیر | تشخیص و مسیر برگشت درست |
| T08 | مقصد ایرانی معتبر | خروج با IP ایران |
| T09 | مقصد خارجی/ناشناس | خروج با IP خارج |
| T10 | استثنا و تعارض | فقط مطابق سیاست تأییدشده |
| T11 | FastTrack/connection tracking | بدون bypass |
| T12 | ترافیک خود روتر | همان سیاست امنیتی |
| T13 | DNS ایرانی/خارجی/داخلی | پاسخ و مسیر صحیح |
| T14 | DNS hijack و leak | عدم fallback غیرمجاز |
| T15 | قطع DNS یا همه تونل‌ها | DNS ایرانی ادامه، خارجی fail-closed |
| T16 | قطع یک/همه منابع | حفظ دیتابیس و شبکه |
| T17 | فایل خراب، خالی، اختلاف | رد امن |
| T18 | GitHub قطع/conflict | شبکه مستقل، فقط فایل مجاز |
| T19 | update حین ترافیک | بدون leak یا وقفه غیرمجاز |
| T20 | HAProxy به Backend | route واقعی بدون NAT |
| T21 | CDN و TLS و دامنه‌ها | سرویس صحیح |
| T22 | تغییر تونل حین اتصال | رفتار ثبت‌شده، بدون leak |
| T23 | MTU/MSS و throughput | مطابق baseline/SLA تأییدشده |
| T24 | CPU/RAM/storage | در سقف مصوب |
| T25 | reboot ایران | بازیابی خودکار و بدون leak |
| T26 | reboot خارج | بازیابی تونل و HAProxy |
| T27 | reboot بدون منابع | آخرین دیتابیس معتبر |
| T28 | rollback عملی | بازگشت سرویس و مدیریت |
| T29 | IPv6 کنترل‌نشده | بدون leak؛ تونل ترکیبی سالم |
| T30 | WAN مشترک قطع | رفتار fail-closed و بازیابی |
| T31 | SSH native forwarding | TCP مجاز، احراز هویت و محدودسازی دسترسی |
| T32 | SSH inter-router L3 tunnel | انتقال IP/TCP/UDP/ICMP دوطرفه، HAProxy و خروج اینترنت بدون NAT خصوصی؛ در صورت عدم پشتیبانی Native: BLOCKED |
| T33 | SSH reconnect و reboot | بازیابی خودکار، بدون leak و در سقف منابع |

## 17. Rollback و مستندات

Backup و export قبل از تغییر، ذخیره امن خارج از دستگاه در صورت امکان و تأیید، بررسی امکان restore متناسب با نسخه/مدل. تغییرات مرحله‌ای با شناسه و diff؛ rollback فقط تغییرات همان فاز. Safe Mode در موارد مناسب پس از بررسی محدودیت آن. مسیر مدیریت اضطراری و زمان maintenance تأیید شود. rollback CDN به Origin قبلی و HAProxy ایران تا تأیید نهایی. rollback نباید Kill Switch را ناخواسته حذف کند؛ بازگشت به سیاست قبلی فقط با تأیید آگاهانه. هیچ reboot یا restore خودکار بدون مجوز.

تحویل نهایی: as-built diagram، inventory واقعی (در محل امن)، route/policy matrix، نسخه منابع و schema، وضعیت scheduler/startup، اسکریپت‌های واقعی تأییدشده، گزارش تست، known limitations، rollback و handoff. این سند طراحی جایگزین as-built نیست.

## 18. ریسک‌ها و تصمیمات باز

- RouterOS واقعی ممکن است Split DNS، parsing، encoding یا tunnel موردنظر را پشتیبانی نکند؛ ممیزی نسخه قبل از انتخاب.
- منابع کم و پردازش native ممکن است با حجم دیتابیس دامنه/IP تعارض داشته باشد؛ اندازه‌گیری و انتخاب subset معتبر، نه کاهش پنهانی امنیت.
- حفظ دیتابیس قدیمی ریسک تغییر جغرافیای prefix دارد؛ هشدار و بازبینی، بدون حذف خودکار.
- IPهای اشتراکی CDN و DNS hijack محدودیت طبقه‌بندی دامنه دارند.
- یک WAN/IP عمومی نقطه شکست مشترک است.
- پروتکل خام محرمانگی ندارد؛ انتخاب رمزنگاری بر اساس داده.
- failover لزوماً sessionهای موجود را حفظ نمی‌کند.
- دو URL دیتابیس و دریافت HTTPS در روتر تأیید شده‌اند؛ مجوز بازتوزیع دیتاست ثالث مستقل بررسی نشده است.
- هماهنگی route، سلامت و Renewal پیاده شده‌اند؛ DNS ثانویه/دامنه، سقف منابع و Recovery تراکنش ناقص هنوز پذیرش کامل ندارند.
- اقدامات اجرایی و Commitهای جدید در Changelog و وضعیت پذیرش ثبت شده‌اند.

## 19. پیشنهادهای تکمیلی (خارج از محدوده تا تأیید)

پایش سبک با زیرساخت مانیتورینگ موجود، هشدار عمر دیتابیس و تغییرات غیرعادی، آزمون دوره‌ای بازیابی، بازبینی دوره‌ای استثناها و Token، بررسی RPKI/BGP به عنوان شواهد تکمیلی نه اثبات جغرافیا، بررسی مسیر WAN مستقل در آینده در صورت نیاز به رفع نقطه شکست مشترک. هیچ‌یک مجوز اجرای خودکار یا توسعه خارج از محدوده نیست.

## 20. Handoff

در گفتگوی بعدی این سند مبنای ادامه است. ابتدا وضعیت واقعی و آخرین فاز تأییدشده بازیابی می‌شود. موارد انجام‌شده با شواهد حفظ و موارد نامعلوم ممیزی می‌شوند. تصمیم جدید فقط با ثبت دلیل و تأیید مالک جایگزین تصمیم قبلی خواهد شد. وضعیت فعلی V4.1 + Startup Gate روی IR و V4 روی UN؛ بازیابی Reboot دوطرفه Agent/MCP تأیید شد. آزمون‌های خارج از محدوده آخر طبق ماتریس پذیرش باقی‌اند.

</div>
