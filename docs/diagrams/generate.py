"""Builds the 2026-12-26 diagrams (English and Persian). Run: python generate.py"""
from pathlib import Path
from xml.sax.saxutils import escape

FONT = "Vazirmatn, Tahoma, Arial, sans-serif"
OUT = Path(__file__).parent

def text(x, y, s, size=15, color="#142d40", bold=False, rtl=False):
    extra = ' direction="rtl" unicode-bidi="embed"' if rtl else ""
    weight = ' font-weight="bold"' if bold else ""
    return (f'<text x="{x}" y="{y}" text-anchor="middle" font-family="{FONT}" font-size="{size}" '
            f'fill="{color}"{weight}{extra}>{escape(s)}</text>')

def box(x, y, w, h, lines, fill, stroke, rtl):
    out = [f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="10" fill="{fill}" stroke="{stroke}" stroke-width="2"/>']
    top = y + h / 2 - (len(lines) - 1) * 11 + 5
    for i, s in enumerate(lines):
        out.append(text(x + w / 2, top + i * 22, s, 16 if i == 0 else 13, bold=i == 0, rtl=rtl))
    return "".join(out)

def line(d, color="#546b7a", dash=False, width=2.5):
    extra = ' stroke-dasharray="8 6"' if dash else ""
    return f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{width}"{extra} marker-end="url(#a)"/>'

def save(name, w, h, title, body, rtl):
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" role="img">'
           f'<title>{escape(title)}</title><defs><marker id="a" markerWidth="9" markerHeight="9" refX="7" refY="4" '
           'orient="auto-start-reverse" markerUnits="userSpaceOnUse"><path d="M0 0L8 4L0 8Z" fill="#546b7a"/></marker></defs>'
           f'<rect width="{w}" height="{h}" fill="#f8fafc"/>' + text(w / 2, 36, title, 22, bold=True, rtl=rtl)
           + "".join(body) + "</svg>\n")
    (OUT / name).write_text(svg, encoding="utf-8", newline="\n")

BLUE, GREEN, AMBER, GREY, RED = ("#e0f2fe", "#0369a1"), ("#dcfce7", "#15803d"), ("#fef3c7", "#b45309"), ("#e2e8f0", "#475569"), ("#fee2e2", "#b91c1c")

for lang in ("en", "fa"):
    rtl = lang == "fa"
    t = lambda en, fa: fa if rtl else en
    b = lambda x, y, w, h, lines, c: box(x, y, w, h, lines, c[0], c[1], rtl)

    # 1. topology
    body = [
        b(30, 210, 180, 90, [t("LAN", "شبکه داخلی"), "192.168.176.0/24"], GREY),
        b(290, 210, 190, 90, ["MPTM-IR", t("RouterOS + HAProxy, Iran", "RouterOS و HAProxy، ایران")], BLUE),
        b(290, 70, 190, 70, [t("Iranian sites", "سایت‌های ایرانی"), t("direct", "مسیر مستقیم")], GREEN),
        b(810, 210, 190, 90, ["MPTM-UN", t("RouterOS + HAProxy", "RouterOS و HAProxy")], BLUE),
        b(810, 70, 190, 70, [t("Internet", "اینترنت خارج")], GREEN),
        line("M210 255H286"), line("M385 210V144"), line("M905 210V144"),
    ]
    lanes = [(175, t("1  IPsec + GRE (encrypted, active)", "۱  IPsec + GRE (رمزشده، فعال)"), "#15803d", False),
             (232, t("2  SSTP (encrypted)", "۲  SSTP (رمزشده)"), "#0369a1", False),
             (289, t("3  GRE (NOT encrypted)", "۳  GRE (بدون رمز)"), "#b45309", True),
             (346, t("4  L2TPv3-IP (NOT encrypted)", "۴  L2TPv3-IP (بدون رمز)"), "#b45309", True)]
    for y, label, color, dash in lanes:
        body.append(line(f"M482 255C540 255 520 {y} 580 {y}H710C770 {y} 750 255 806 255", color, dash, 3.5 if y == 175 else 2))
        body.append(text(645, y - 11, label, 13, color, True, rtl))
    body.append(text(515, 410, t("A lower lane is used only while every lane above it fails its ping check.",
                                 "هر مسیر فقط وقتی استفاده می‌شود که همه‌ی مسیرهای بالاترش به ping جواب ندهند."), 14, rtl=rtl))
    save(f"topology-{lang}-2026-12.svg", 1030, 440, t("MPTM topology", "معماری MPTM"), body, rtl)

    # 4. web ingress
    body = [
        b(40, 180, 170, 80, [t("Visitors", "بازدیدکنندگان")], GREY),
        b(270, 180, 170, 80, ["CDN", t("chooses the router", "روتر را انتخاب می‌کند")], GREY),
        b(520, 70, 250, 90, ["MPTM-IR", t("HAProxy, ports 443 and 80", "HAProxy، پورت‌های 443 و 80")], BLUE),
        b(520, 290, 250, 90, ["MPTM-UN", t("HAProxy, ports 443 and 80", "HAProxy، پورت‌های 443 و 80")], BLUE),
        b(860, 180, 190, 80, [t("Web server", "سرور وب"), t("on the Iran LAN", "در شبکه داخلی ایران")], GREEN),
        line("M210 220H266"), line("M440 205C480 205 480 115 516 115"), line("M440 235C480 235 480 335 516 335", dash=True),
        line("M770 115C820 115 820 205 856 205"), line("M770 335C820 335 820 235 856 235", dash=True),
        text(645, 188, t("in use: direct, no tunnel", "فعال: مستقیم، بدون تونل"), 13, "#15803d", True, rtl),
        text(645, 272, t("alternative: through the tunnel", "جایگزین: از داخل تونل"), 13, "#475569", True, rtl),
        text(540, 420, t("Both use the same haproxy.cfg: routing by name, unknown names refused.",
                         "هر دو یک haproxy.cfg دارند: تفکیک با نام دامنه، و نام ناشناخته رد می‌شود."), 14, rtl=rtl),
    ]
    save(f"web-{lang}-2026-12.svg", 1090, 450, t("Publishing web servers", "انتشار سرورهای وب"), body, rtl)

    # 2. traffic and DNS split
    body = [
        b(380, 60, 260, 64, [t("Packet from the LAN", "بسته از شبکه داخلی")], GREY),
        b(360, 165, 300, 80, [t("Destination in a direct list?", "مقصد در فهرست مستقیم است؟"), t("Iran IP list, .ir names, manual list", "فهرست IP ایران، دامنه‌های .ir، فهرست دستی")], AMBER),
        b(70, 300, 280, 74, [t("Out through Iran (NAT)", "خروج از ایران (NAT)")], GREEN),
        b(670, 300, 280, 74, [t("Routing table FOREIGN", "جدول مسیریابی FOREIGN"), t("best working lane", "بهترین مسیر سالم")], BLUE),
        b(670, 425, 280, 74, [t("No lane works: blackhole", "قطع همه مسیرها: blackhole"), t("nothing leaks to Iran", "چیزی از ایران نشت نمی‌کند")], RED),
        line("M510 124V161"), line("M360 205H210V296"), line("M660 205H810V296"), line("M810 374V421"),
        text(285, 195, t("yes", "بله"), 14, rtl=rtl), text(735, 195, t("no", "خیر"), 14, rtl=rtl),
        b(70, 425, 280, 90, ["DNS", t(".ir: Iranian resolver, direct", "دامنه‌های ir از resolver ایرانی، مستقیم"), t("others: 1.1.1.1 through the tunnel", "بقیه: 1.1.1.1 از داخل تونل")], GREY),
    ]
    save(f"traffic-{lang}-2026-12.svg", 1020, 540, t("Domestic / foreign split", "تفکیک ترافیک ایران و خارج"), body, rtl)

    # 3. failover and guard
    body = [
        b(40, 80, 210, 80, ["IPsec + GRE", "distance 5"], GREEN), b(300, 80, 210, 80, ["SSTP", "distance 10"], BLUE),
        b(560, 80, 210, 80, ["GRE", "distance 30"], AMBER), b(820, 80, 210, 80, ["L2TPv3-IP", "distance 40"], AMBER),
        line("M250 120H296"), line("M510 120H556"), line("M770 120H816"),
        text(535, 192, t("check-gateway=ping moves down, and back up again, automatically",
                         "check-gateway=ping خودکار به مسیر پایین‌تر می‌رود و دوباره برمی‌گردد"), 14, rtl=rtl),
        b(150, 230, 320, 100, ["MPTM-IPsec-Guard", t("after 2 min uptime: over 3 of 10 pings lost", "بعد از ۲ دقیقه: بیش از ۳ ping از ۱۰ گم شود"), t("sets IPsec distance to 15", "distance مسیر IPsec را ۱۵ می‌کند")], RED),
        b(600, 230, 320, 100, [t("Return to IPsec", "بازگشت به IPsec"), t("after 5 healthy minutes,", "بعد از ۵ دقیقه پایداری،"), t("automatically", "خودکار")], GREY),
        line("M145 160V280H146"), line("M470 280H596"),
    ]
    save(f"failover-{lang}-2026-12.svg", 1070, 360, t("Failover and IPsec guard", "پشتیبان‌گیری و نگهبان IPsec"), body, rtl)
