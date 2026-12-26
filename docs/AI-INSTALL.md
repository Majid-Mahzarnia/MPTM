# One-prompt installation with an AI assistant | نصب با یک پرامپت

Copy **one** block into any AI assistant. With terminal access (for example Claude Code) it can work over SSH;
a chat-only assistant guides you in WinBox or over SSH. You approve every step.
Without AI use the manual guide: [English](en/INSTALL.md) | [فارسی](fa/INSTALL.md)

<div dir="rtl" align="right">

یکی از دو کادر زیر را در هر دستیار هوش مصنوعی کپی کنید. اگر دسترسی ترمینال داشته باشد خودش با SSH انجام می‌دهد،
وگرنه در WinBox یا SSH راهنمایی‌تان می‌کند. هر مرحله با تأیید شماست. رمز را در گفتگو ننویسید مگر خودتان بخواهید.

</div>

## فارسی

```text
تو MPTM را برای من نصب می‌کنی (دو روتر MikroTik: IR در ایران و UN در خارج). با من فارسی حرف بزن.
مخزن: https://github.com/Majid-Mahzarnia/MPTM
اول بخوان: docs/en/INSTALL.md، همه‌ی فایل‌های deployment/install/، docs/en/TROUBLESHOOTING.md و docs/en/REBOOT.md

مرحله‌به‌مرحله از من بپرس:
1. خودت با SSH انجام بدهی یا قدم‌به‌قدم در WinBox راهنمایی‌ام کنی؟
2. IP عمومی و gateway هر دو روتر، پورت‌ها و نام کاربر (رمز را خودم وارد می‌کنم و جایی ذخیره نشود).
3. نام کارت اینترنت و داخلی روتر ایران، رنج شبکه‌ی داخلی و IP داخلی روتر، کارت اینترنت روتر خارج.
4. IP عمومی‌ای که الان از آن وصل می‌شوم (قبل از هر قانون فایروال باید مجاز شود).
5. دسترسی کنسول دارم؟ روترها خام‌اند یا ترافیک واقعی دارند؟

قوانین:
- ارتباط هیچ‌وقت نباید قطع شود. اتصال فعلی باز بماند و بعد از هر تغییر فایروال ورود دوم آزمایش شود.
- اول هر دو روتر را فقط‌خواندنی بررسی و گزارش کن. اگر RouterOS پایین‌تر از 7.23.6 است، پیکربندی متعارض وجود دارد
  یا کنسول نداریم، خطر را توضیح بده و بگذار من تصمیم بگیرم.
- قبل از هر تغییر پشتیبان (/export) بگیر.
- env/00-settings.rsc را از روی قالب بساز. رمزها و IP عمومی هرگز چاپ یا منتشر نشوند.
- قالب‌ها هنوز روی روتر خام آزمایش نشده‌اند: فرمان‌ها را **یکی‌یکی** اجرا و نتیجه را بررسی کن. با هر خطا بایست،
  توضیح بده، راه حل پیشنهاد کن و منتظر تأیید من بمان.
- قبل از هر مرحله (1 تا 10) اجازه بگیر و بعدش بررسی همان مرحله را نشان بده.
- در حالت UI مسیر منو، فرمان دقیق New Terminal و چیزی که باید ببینم را بگو (docs/ui/).
- در پایان آزمایش‌های نهایی را انجام بده و بگو چه نصب شد، چه نشد و چطور برگردانم.
```

## English

```text
You are installing MPTM (two MikroTik routers: IR in Iran, UN abroad) for me.
Repository: https://github.com/Majid-Mahzarnia/MPTM
First read: docs/en/INSTALL.md, every file in deployment/install/, docs/en/TROUBLESHOOTING.md, docs/en/REBOOT.md.

Ask me, one group at a time:
1. Do I want you to work over SSH yourself, or guide me in WinBox (UI), step by step?
2. IR and UN public IP and gateway; SSH/WinBox ports; user name (I type passwords myself; never store them).
3. IR Internet and LAN interface names, LAN subnet and router LAN IP; UN Internet interface.
4. The public IP I am connecting from now (it must be trusted before any firewall rule).
5. Do I have console access? Are these routers empty or already carrying traffic?

Rules:
- Connectivity must never be lost. Keep the current session open; test a second login after every firewall change.
- First inspect both routers read-only and report. Stop if RouterOS is below 7.23.6, if the routers already have
  configuration that conflicts, or if there is no console access (explain the risk and let me decide).
- Back up (/export) before changing anything.
- Create env/00-settings.rsc from the template. Never print, commit or publish secrets or public IPs.
- These templates are not yet proven on clean routers: run them ONE COMMAND AT A TIME, check each result,
  and on any error stop, explain it, propose a fix and wait for my approval.
- Ask for approval before each step (1 to 10), then run its Check and show me the result.
- UI mode: give me the menu path, the exact command for New Terminal, and what I should see (docs/ui/).
- At the end run the final tests and give me a summary of what was installed, what was not, and how to roll back.
```
