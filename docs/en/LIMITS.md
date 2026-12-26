# Known limits

- **DPI:** IPsec, GRE and L2TPv3-IP are easy to identify; SSTP looks like TLS but can be fingerprinted.
  All lanes use the same two addresses, so blocking the foreign IP stops all of them. An obfuscated lane
  (for example Xray REALITY or wstunnel on a Linux host) was discussed and deliberately **not** built.
- **Throttling:** failover reacts to ping loss only, not to low speed.
- Lanes 3 and 4 are not encrypted.
- RouterOS must be 7.23.6 or later; upgrade only with console access.
- Installation from scratch is untested.
- A total international shutdown cannot be bypassed by any tunnel.

## فارسی

<div dir="rtl" align="right">

- **DPI:** تونل‌های IPsec، GRE و L2TPv3-IP راحت شناسایی می‌شوند و SSTP هم قابل تشخیص است. همه بین دو نشانی ثابت‌اند. مسیر پنهان‌کار بررسی شد و عمداً ساخته **نشد**.
- **کند کردن:** تعویض مسیر فقط با loss کار می‌کند، نه با افت سرعت.
- دو مسیر آخر رمز ندارند.
- RouterOS باید 7.23.6 یا بالاتر باشد؛ ارتقا فقط با دسترسی کنسول.
- نصب از صفر آزمایش نشده است.
- در قطع کامل اینترنت بین‌الملل هیچ تونلی کمک نمی‌کند.

</div>
