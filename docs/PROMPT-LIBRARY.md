<div dir="rtl" align="right">

# پرامپت‌های آماده

پیش از هر کدام، پرامپت پایه‌ی انتهای [پرامپت‌ها](prompts.md) را بدهید. رمز را در گفتگو ننویسید مگر ناچار باشید، و بعد از کار عوضش کنید.

</div>

### بررسی بعد از ریبوت / Post-reboot check
```text
Both routers were rebooted. Read-only: check lanes, route distances, guard log, inner GRE, users, scripts,
schedulers and services, and compare the export with the last saved one. Report differences. Change nothing.
```

### بررسی امنیتی / Security audit
```text
Read-only security check from inside both routers: unknown users, SSH keys, scripts, schedulers, netwatch,
containers, DNS, NAT, SOCKS/proxy/UPnP/SNMP/RoMON, sniffer and traffic-flow, log logins. Say what you could not verify.
```

### نشت DNS / DNS leak
```text
Check for DNS leaks from a LAN client and from the router configuration. Read-only.
```

### رفع اشکال مسیر / Lane troubleshooting
```text
Foreign traffic is failing. Keep the management path open. Find which lane is active and why the others are not,
using read-only commands first, then propose one change at a time and wait for approval.
```

### پاکسازی / Cleanup
```text
List items no longer needed, grouped as safe, optional and keep, with the dependency check for each. Delete nothing
until I approve a group. Export before deleting.
```

### انتقال مالکیت و کنار گذاشتن یوزر / Retire an account
```text
Help me retire the maintenance account following docs/en/ACCOUNTS.md. Verify scripts still run before removing it.
```

### انتشار / Publish
```text
Update docs, diagrams, sanitized as-built exports and the changelog, scan for public IPs, allowlist entries,
credentials and tokens, then commit, tag and release. env/ is never pushed.
```
