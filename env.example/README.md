# env.example

Copy this folder to `env/` and put your real values there. `env/` is listed in `.gitignore`,
so it is never pushed. To keep a local history of it, run `git init` inside `env/` (no remote).

این پوشه را با نام `env/` کپی کنید و مقادیر واقعی را در آن بنویسید. `env/` به GitHub نمی‌رود.
برای داشتن تاریخچه‌ی محلی، داخل `env/` دستور `git init` را اجرا کنید (بدون remote).

| File | Contents |
| --- | --- |
| `values.env` | addresses, ports, user names |
| `trusted-ips.rsc` | management allowlist, imported on both routers |

Passwords, the IPsec secret and the GitHub token do not belong in any file.
