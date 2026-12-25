> **Historical (2026-12-26):** describes the removed V4.1 design. Current design: [README](../../README.md).

<div dir="rtl" align="right">

# تاریخچه کامل شکست، شواهد، اصلاح و درس‌آموخته‌ها
[English fault history](../failure-history.md) · [English tunnel history](../tunnel-test-history.md)

## کاندیدهای تونل
| کاندید | نتیجه تاریخی/علت | تصمیم |
|---|---|---|
| IPIP | protocol4 TX بدون RX | حذف |
| EoIP | GRE TX بدون RX | حذف |
| WireGuard | UDP51820/443 بدون Handshake | حذف؛ موفق فرض نشود |
| GRE | 60/60 اولیه DF1476 حدود100ms؛ Reboot تاریخی PASS | حفظ فقط مسیر خام غیرمحافظت‌شده |
| L2TPv2 | 75/75 اولیه و میانگین87.779ms؛ سپس 30% Loss | نگهداری، نه protected |
| L2TPv3 UDP | 75/75 و 88.520ms؛ سپس 20–40% Loss | نگهداری، نه protected |
| L2TPv3 IP | 115/115 و 98.842ms اولیه | نگهداری، نه protected |
| VXLAN | VNI104، UDP4789، Loss متناوب تا50%؛ 8472 و تغییر FastPath حل نکرد | نگهداری، نه protected |
| 6to4/IPIPv6 | IPv6 outer برقرار، IPv4 داخلی ناموفق | حذف و IPv6 غیرفعال |
| PPTP | TCP وصل، PPP/GRE شکست | حذف |
| SSH Native L3 | TCP forwarding جایگزین L3 نیست، TUN/TAP تأیید نشد | BLOCKED |
| OpenVPN | TLS handshake timeout روی UDP/TCP | غیرفعال |
| IPsec | IKE/SA اولیه سالم؛ بعد GRE error22 | مسیر endpoint /32 از WAN، Ping5/5 میانگین90.58ms؛ آخرین Probe قبلی Down |
| SSTP | 60/60 DF1450، AES256، سپس افت ارتباط بعد reboot | حفظ به عنوان primary رمزنگاری‌شده |

تاریخچه GRE over IPsec شامل تست سیاست require و Drop برای cleartext در مرحله قبلی، گذارهای scoped ICMP و blackhole تاریخی است؛ این شواهد معادل Capture نشت کل LAN یا SLA واقعی نیست.

## سیر اصلاحات ۲۴ دسامبر
![مسیر شکست‌ها و اصلاح](../diagrams/failures-fa.svg)

۱. **TCP Timeout با DNS/Ping سالم:** IR روی ترافیک بین سایت masquerade کرده بود؛ UN بسته با IP خصوصی تونل را بدون NAT مناسب به WAN می‌فرستاد. Sniffer این مسیر را نشان داد. استثنای دقیق NO-INTERSITE-NAT قبل از masquerade، حفظ Source LAN تا UN و NAT خارجی درست → Google HTTP/2 200.
۲. **همه مقصدها از UN:** لیست ایران خالی و updater خاموش بود. دو منبع HTTPS اعتبارسنجی شدند، اشتراک بازه CIDR به‌جای متن دقیق → 1980 CIDR و 10,840,576 IP مشترک؛ Broker HTTP 200 و شمارنده Direct NAT افزایش یافت. 6h updater و LKG=1980 تأیید شد. مسیر تغییر واقعی و تراکنش ناقص هنوز آزمون نشده.
۳. **کنترل‌پلین مرحله اول:** Global Heartbeat در Scheduler دیده نمی‌شد و Watchdog هر 5s Worker را می‌کشت. از Address-list موقتی TTL15s استفاده شد. Probe مستقل و OSPF احراز هویت‌شده، Shadow test و ACK دستی موفق بودند.
۴. **V2/V3:** Apply مسیر HAProxy با فیلتر table نامعتبر، INVALID PAIR. V3 بر اساس کامنت یکتا موفق شد، اما Renewal/Signal مرتب Fail-Closed می‌شد، Agent DNS/MCP قطع می‌شد. Safe-Static سرویس را برگرداند.
۵. **V4:** دو توکن همان تونل در Renewal؛ ACK متناظر تازه و Live Proof، Watchdog و Kill Switch. آزمون تغییر کنترل‌شده Health SSTP به IPsec و ACK40–47 موفق، Timed Rollback و گردش 31→16 نیز موفق. فیزیکی و no-leak کامل آزمون نشده.
۶. **V4 بعد از Reboot:** UN به‌طور خودکار 61s به ACK رسید. IR Worker و Tunnel Manager خودکار آغاز شدند ولی HealthSelect در BLACKHOLE ماند در حالی که Netwatch سالم و شمارنده‌ها جلو می‌رفتند.
۷. **V4.1:** State محلی عددی در Master به‌جای Global مشترک. Stage در 13 مشاهده پیاپی SSTP موفق. با شروع زودهنگام پس از بوت هنوز مسیر بسته ماند. Restart فقط Worker پس از Probe آماده، HEALTH=SSTP در10s و ACK17 سپس18؛ علت دقیق داخلی RouterOS ایزوله نشده ولی وابستگی عملی به ترتیب Startup احراز شد.
۸. **Startup Gate:** شرط uptime≥60s و یک زوج Probe Up و دارای done-tests برای تونل رمزنگاری‌شده. در ریبوت نهایی Watchdog بسته نگه داشت؛ Master خودکار 13:09:42، Health 13:09:52، ACK17 در13:10:23، Agent HTTP200، MCP بعد از یک Timeout در13:12:21 OK. IR بازیابی107s. Release فایل‌ها و Gate را ثبت می‌کند؛ هیچ نصب مجدد روی Production لازم نیست.

درس: موفقیت transport به معنی کارکرد داده نیست؛ آمادگی Probe پیش از Startup مهم است؛ Safe-Static راه بازیابی میانی است، نه اثبات Dynamic؛ IPsec SA برقرار به‌تنهایی صحت GRE را ثابت نمی‌کند. شواهد واقعی جدا از مدل و از ادعای صفرنشت ثبت شوند.

</div>
