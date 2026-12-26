<div dir="rtl" align="right">

# نصب دستی (بدون AI)

روش نصب با دستیار هوش مصنوعی در [AI-INSTALL](../AI-INSTALL.md) است. هر دو روش همین فایل‌ها را اجرا می‌کنند.

> **وضعیت آزمایش:** طراحی روی دو روتر واقعی کار می‌کند، اما قالب‌های نصب **هنوز روی روتر خام اجرا نشده‌اند**. اول در آزمایشگاه (دو ماشین CHR) امتحان کنید. تصویرها ترسیمی‌اند و عکس واقعی صفحه نیستند.

## پیش‌نیازها

- دو روتر RouterOS 7 (**7.23.6 یا بالاتر**) بدون پیکربندی پیش‌فرض، هر کدام با IP عمومی. روتر ایران دو کارت شبکه دارد (اینترنت و داخلی).
- IP و مسیر پیش‌فرض هر روتر از قبل تنظیم شده و اینترنت دارد.
- دسترسی کنسول (VM یا فیزیکی). بدون آن اشتباه فایروال برگشت ندارد.
- کاربر گروه `full` روی هر دو روتر و پشتیبان: `/export file=before-mptm`

## آماده‌سازی

1. مخزن را دانلود کنید (Code سپس Download ZIP).
2. فایل [00-settings.rsc](../../deployment/install/00-settings.rsc) را در `env/` کپی و **همه‌ی مقدارها** را عوض کنید. IPsec secret و رمزها طولانی و تصادفی باشند.
3. فایل‌ها را به روترها بفرستید.

## اتصال و ارسال فایل

**روش UI (WinBox)**

![01-connect](../ui/01-connect.svg)

![02-safe-mode](../ui/02-safe-mode.svg)

![03-upload](../ui/03-upload.svg)

![04-import](../ui/04-import.svg)

**روش SSH**

```bash
scp deployment/install/[1-9]*.rsc USER@ROUTER_IP:/
scp env/00-settings.rsc USER@ROUTER_IP:/
ssh USER@ROUTER_IP
```
```routeros
/import 00-settings.rsc
```

(فقط نسخه‌ی ویرایش‌شده‌ی `env/00-settings.rsc` را بفرستید، نه قالب را.)

## مراحل

روی **هر روتر** اول `/import 00-settings.rsc` و بعد فایل مرحله. ترتیب را عوض نکنید. با اولین خطا بایستید.

### 1. محدود کردن دسترسی مدیریتی به IP خودتان (IR و UN)

[10-both-management.rsc](../../deployment/install/10-both-management.rsc)

```routeros
/import 10-both-management.rsc
```

**بررسی:** یک اتصال **دوم** با WinBox یا SSH باز کنید (با پورت جدید). اگر نشد، 10 دقیقه صبر کنید تا قانون خودش غیرفعال شود.

![05-firewall-mgmt](../ui/05-firewall-mgmt.svg)

![06-scheduler](../ui/06-scheduler.svg)

### 2. ساخت چهار تونل (سمت سرور) (IR)

[20-ir-tunnels.rsc](../../deployment/install/20-ir-tunnels.rsc)

```routeros
/import 20-ir-tunnels.rsc
```

**بررسی:** `/certificate print` گواهی `mptm-sstp-server` را نشان می‌دهد و فایل `mptm-sstp-ca.crt` ساخته شده است. آن را دانلود و روی UN آپلود کنید.

![07-certificate](../ui/07-certificate.svg)

### 3. سمت خارج: تونل‌ها، مسیر برگشت و NAT (UN)

[30-un-tunnels-routes.rsc](../../deployment/install/30-un-tunnels-routes.rsc)

```routeros
/import 30-un-tunnels-routes.rsc
```

**بررسی:** هر چهار تونل روشن‌اند، IPsec در حالت `established` است و `/ping 10.250.0.61` جواب می‌دهد.

![08-interfaces](../ui/08-interfaces.svg)

![09-ipsec](../ui/09-ipsec.svg)

### 4. مسیرها و قوانین مسیریابی (هنوز شبکه‌ی داخلی منتقل نمی‌شود) (IR)

[40-ir-routing.rsc](../../deployment/install/40-ir-routing.rsc)

```routeros
/import 40-ir-routing.rsc
```

**بررسی:** در جدول FOREIGN فقط `MPTM-FOREIGN-IPSEC` فعال است و `/ping 8.8.8.8 src-address=10.250.0.61` جواب می‌دهد.

![10-routes](../ui/10-routes.svg)

### 5. بارگذاری فهرست IP ایران (IR)

[45-ir-iplist-bootstrap.rsc](../../deployment/install/45-ir-iplist-bootstrap.rsc)

```routeros
/import 45-ir-iplist-bootstrap.rsc
```

**بررسی:** پیام `Loaded N networks` با N بیشتر از 1000. پیش از آن `cacert.pem` را آپلود کنید و `/certificate import file-name=cacert.pem passphrase=""` را اجرا کنید.

![11-address-list](../ui/11-address-list.svg)

### 6. فعال کردن تفکیک ترافیک، DNS و NAT (IR)

[50-ir-split-dns.rsc](../../deployment/install/50-ir-split-dns.rsc)

```routeros
/import 50-ir-split-dns.rsc
```

**بررسی:** از یک رایانه‌ی داخل شبکه، سایت‌های خارجی IP روتر خارج و سایت‌های ایرانی IP ایران را می‌بینند.

![12-nat](../ui/12-nat.svg)

### 7. نگهبان IPsec روی ایران (IR)

[60-ir-guard.rsc](../../deployment/install/60-ir-guard.rsc)

```routeros
/import 60-ir-guard.rsc
```

**بررسی:** `/system scheduler print` مورد `MPTM-IPsec-Guard` را نشان می‌دهد.

![13-log](../ui/13-log.svg)

### 8. نگهبان IPsec روی خارج (UN)

[60-un-guard.rsc](../../deployment/install/60-un-guard.rsc)

```routeros
/import 60-un-guard.rsc
```

**بررسی:** همین زمان‌بندی روی UN هم هست.

### 9. به‌روزرسانی خودکار فهرست IP (IR)

[70-ir-updater.rsc](../../deployment/install/70-ir-updater.rsc)

```routeros
/import 70-ir-updater.rsc
```

**بررسی:** `/system script run MPTM-DB-Updater-V2` با `PASS` تمام می‌شود.

### 10. نگه داشتن محافظت، حذف رمزها و پشتیبان‌گیری (IR و UN)

[90-finish.rsc](../../deployment/install/90-finish.rsc)

```routeros
/import 90-finish.rsc
```

**بررسی:** زمان‌بندی `MPTM-ROLLBACK` و فایل تنظیمات باقی نمانده است.

## آزمایش نهایی

| آزمایش | نتیجه‌ی درست |
| --- | --- |
| غیرفعال کردن موقت `mptm-ipsec-gre` روی ایران | مسیر SSTP فعال می‌شود |
| خاموش کردن همه‌ی تونل‌ها (فقط با دسترسی کنسول) | ترافیک خارجی قطع می‌شود و از ایران بیرون نمی‌رود |
| ریبوت روترها، یکی‌یکی | [بعد از ریبوت](REBOOT.md) |

## اختیاری

- **ناشر فهرست IP:** [اسکریپت](../../config/as-built/MPTM-IR.db-publisher.rsc)؛ نام مخزن خودتان را در آن بگذارید.
- **HAProxy روی UN:** [haproxy.cfg](../../deployment/haproxy.cfg)، نیاز به بسته‌ی container.
- **انتشار پورت (RDP/SSH):** قانون `dst-nat` خودتان را اضافه کنید؛ جزو قالب نیست.

مشکل دارید؟ [رفع اشکال](TROUBLESHOOTING.md)

</div>
