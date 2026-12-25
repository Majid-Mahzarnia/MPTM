> **Historical (2026-12-26):** describes the removed V4.1 design. Current design: [README](../../README.md).

<div dir="rtl" align="right">

# وضعیت واقعی، معماری و تنظیمات MPTM
[English — deployment](../deployment-2026-12-24.md) · [English — inventory](../implementation-inventory.md) · [English — topology](../current-topology.md)

**وضعیت ۲۴ دسامبر ۲۰۲۶:** IR نسخه 7.13.3 x86 با V4.1 + Startup Gate؛ UN نسخه 7.13.4 x86 با V4. ریبوت جداگانه هر دو روتر و بازیابی Agent/MCP موفق بود. این نسخه روی baseline موجود نصب است، نه نصب خودکار روتر خام. IPv6 در baseline غیرفعال است، NTP همگام، مدیریت مستقیم دو روتر مستقل است. ارتقا یا تغییر Production بدون مجوز ممنوع.

![معماری فارسی](../diagrams/topology-fa.svg)

## شبکه، تونل‌ها و اولویت
ایران در پروتکل دارای نقش سرور/Responder و خارج Client/Initiator است. GRE و VXLAN متقارن‌اند. شبکه خصوصی LAN برابر <code dir="ltr">192.168.176.0/24</code>، Gateway و DNS برابر <code dir="ltr">.254</code>، Agent <code dir="ltr">.108</code>، Atlas <code dir="ltr">.109</code> و میزبان دیگر <code dir="ltr">.110</code>. UN دارای Bridge خصوصی HAProxy در شبکه <code dir="ltr">172.30.100.0/24</code>، VETH برابر <code dir="ltr">.2</code> و Listener پورت 8443 است. WAN هر دو ether1، LAN ایران ether2. اطلاعات عمومی WAN و Gateway و رمزها باید خصوصی تنظیم شوند.

| تونل | IR | UN | Distance | مجاز برای داده محافظت‌شده |
|---|---|---|---:|---|
| SSTP | <span dir="ltr">10.250.0.45</span> | <span dir="ltr">10.250.0.46</span> | 10 | بله |
| GRE over IPsec | <span dir="ltr">10.250.0.61</span> | <span dir="ltr">10.250.0.62</span> | 15 | بله؛ آخرین Probe قبلی Down |
| L2TPv3 IP | <span dir="ltr">10.250.0.53</span> | <span dir="ltr">10.250.0.54</span> | 20 | خیر |
| GRE | <span dir="ltr">10.250.0.5</span> | <span dir="ltr">10.250.0.6</span> | 30 | خیر |
| L2TPv2 | <span dir="ltr">10.250.0.21</span> | <span dir="ltr">10.250.0.22</span> | 40 | خیر |
| L2TPv3 UDP | <span dir="ltr">10.250.0.25</span> | <span dir="ltr">10.250.0.26</span> | 50 | خیر |
| VXLAN | <span dir="ltr">10.250.0.13</span> | <span dir="ltr">10.250.0.14</span> | 60 | خیر |

تنظیمات شناخته‌شده: SSTP TLS1.2 با CA خصوصی، بررسی گواهی و آدرس سرور، MSCHAP2، Keepalive 5، MTU/MRU1450، بدون Default Route. IPsec IKEv2، IR passive، UN initiator، DPD 10s/3، NAT traversal، profile lifetime 8h، ESP AES128-GCM و PFS MODP2048 و lifetime30m. GRE داخلی IPsec از دو Loopback <code dir="ltr">10.250.0.33/32</code> و <code dir="ltr">10.250.0.34/32</code> با MTU1420، FastPath خاموش و Policy require استفاده می‌کند. مسیر /32 سمت مقابل از Gateway WAN لازم است؛ خروج GRE بدون IPsec و ورود آن با Drop محدود مسدود شوند. GRE معمولی MTU1476 و keepalive1s,3؛ VXLAN VNI104 و UDP4789 و MTU1450؛ L2TP نسخه‌های 2/v3-IP/v3-UDP با MTU/MRU1450 بدون Default Route و بدون رمزنگاری.

## Routing / NAT / DNS
- IR جدول FOREIGN و مسیرهای <code dir="ltr">MPTM-FOREIGN-*</code>؛ مسیر برگشت HAProxy در main به شبکه خصوصی کانتینر؛ UN مسیر <code dir="ltr">MPTM-RETURN-*</code> به LAN ایران. کامنت‌ها یکتا، gateway همسایه و check-gateway=ping. سه Blackhole با Distance254 همیشه فعالند.
- Ruleهای برگشت اتصال‌های ورودی مدیریت بالاتر از Split قرار می‌گیرند. ترتیبِ محلی، LAN، HAProxy، Force Tunnel، DNS خارجی، DNS داخلی، استثنای دستی، ایران معتبر و پیش‌فرض FOREIGN رعایت شود. FastTrack/established نباید Guard را دور بزند. پنج تونل خام برای داده محافظت‌شده ممنوع.
- خطای اصلی TCP با استثنای <code dir="ltr">MPTM-NO-INTERSITE-NAT</code> حل شد: srcnat، مبدأ LAN، routing-mark FOREIGN، action accept قبل از masquerade عمومی. در UN، <code dir="ltr">MPTM-FOREIGN-EGRESS</code> فقط خروج WAN را NAT می‌کند. در IR، Direct NAT فقط برای مقصد مجاز داخلی/استثنا است.
- DNS مدیریت روتر؛ خارجی فقط از تونل، DNS ایرانی/داخلی تأییدشده مستقیم. DoT/DoQ و DNS مستقیم غیرمجاز تحت Guard. تقسیم کامل domain و DNS ثانویه داخلی هنوز تأیید نشده؛ DoH اشتراکی را با پورت 443 به‌تنهایی نمی‌توان کاملاً طبقه‌بندی کرد.

## کنترل‌پلین و زمان‌بندی
Netwatch HEALTH هر 5s، INTERNET هر 15s در جداول مستقل MPTM-PROBE؛ سه تست تازه خوب برای پذیرش، دو بد برای رد، loss≤20%، RTT تونل≤250ms و اینترنت≤300ms؛ تازگی 15s/45s. OSPF احراز هویت SHA256 با کلید خصوصی، جدول MPTM-CONTROL؛ Loopback Signal ایران <code dir="ltr">10.250.1.0/25</code> و ACK خارج <code dir="ltr">10.250.2.0/25</code>. 128 توکن در هر سمت؛ V4 فقط توکن‌های 16–31 (SSTP) و 32–47 (IPsec) را برای داده محافظت‌شده می‌پذیرد. Master quiet25s، Return quiet18s؛ renewal12s، pending22s، lease رفت40s و برگشت55s؛ Live Proof هر4s و Fail-Closed بعد از 12s فقدان اثبات. توکن جدید پیش از حذف قبلی فقط در همان تونل منتشر می‌شود. در صورت تغییر سلامت/تضاد، مسیر داده بسته می‌شود. V4.1 State سلامت را در متغیرهای Local Worker نگه می‌دارد. Startup Gate: حداقل uptime60s و حداقل یک جفت Probe رمزنگاری‌شده معتبر، Up و دارای done-tests. Watchdog نشانه Heartbeat با TTL15s و یک Job را کنترل می‌کند.

![چرخه راه‌اندازی فارسی](../diagrams/boot-fa.svg)

## IP Intelligence و HAProxy
دو منبع HTTPS دارای اعتبارسنجی گواهی: ipverse/country-ip-blocks و aminvakil/ir-ip-list. اشتراک ریاضی بازه‌ها، نه صرفاً متن CIDR. 1980 CIDR مشترک با 10,840,576 آدرس. لیست فعال MPTM-DIRECT-ALLOWED، STAGE، LKG و LKG-NEXT. V2 اجرای بدون تغییر و تعداد LKG را PASS کرد؛ Scheduler هر6h فعال است. توقف امن در Transaction ناقص وجود دارد ولی بازیابی خودکار نسخه تغییر یافته هنوز NOT TESTED. فایل تاریخی فقط مرجع است؛ نه اجرای خودکار.
HAProxy نسخه تاریخی 3.2-alpine، TCP SNI passthrough روی 8443، DNAT عمومی 443 به VETH کانتینر فعال مشاهده شد. Backendها HTTPS خصوصی‌اند. Template [HAProxy](../../deployment/haproxy.cfg) و [Netplan](../../deployment/agent-netplan.yaml) با FQDN نمونه، مقادیر خصوصی و اعتبارسنجی. TLS خارجی واقعی و Backup path بعد از V4.1 مستقلاً آزمایش نشده.

[English release control plane](https://github.com/Majid-Mahzarnia/MPTM/blob/v4.1.0/releases/v4.1.0/README.md) · [گزارش پذیرش فارسی](ACCEPTANCE.md) · [بازیابی فارسی](RUNBOOK.md)

</div>
