"""Draws illustrated WinBox screens for the installation guide. Run: python generate.py
These are drawings, not screenshots. Addresses are documentation examples."""
from pathlib import Path
from xml.sax.saxutils import escape

OUT = Path(__file__).parent
MENU = ["Interfaces", "Bridge", "PPP", "IP", "Routing", "System", "Files", "Log", "New Terminal"]

def t(x, y, s, size=13, color="#1b2a36", bold=False, mono=False):
    font = "Consolas, monospace" if mono else "Segoe UI, Tahoma, Arial, sans-serif"
    w = ' font-weight="bold"' if bold else ""
    return f'<text x="{x}" y="{y}" font-family="{font}" font-size="{size}" fill="{color}"{w} xml:space="preserve">{escape(s)}</text>'

def r(x, y, w, h, fill, stroke="none", rx=0, sw=1):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"/>'

def mark(x, y, n):
    return f'<circle cx="{x}" cy="{y}" r="11" fill="#d9480f"/>' + t(x - 4, y + 5, str(n), 13, "#fff", True)

def frame(title, menu, body, notes):
    h = 430 + 22 * len(notes)
    o = [r(0, 0, 900, h, "#eef2f5"), r(10, 10, 880, 390, "#ffffff", "#8a9aa8", 6),
         r(10, 10, 880, 28, "#2f5d7c", rx=6), t(20, 29, "WinBox - " + title, 13, "#fff", True),
         r(11, 38, 130, 361, "#dfe6ec")]
    for i, m in enumerate(MENU):
        on = m == menu
        if on:
            o.append(r(14, 46 + i * 30, 124, 24, "#2f5d7c", rx=4))
        o.append(t(24, 63 + i * 30, m, 13, "#fff" if on else "#1b2a36", on))
    o += body
    for i, s in enumerate(notes):
        o += [mark(30, 422 + i * 22, i + 1), t(50, 427 + i * 22, s, 13)]
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="900" height="{h}" viewBox="0 0 900 {h}">'
            + "".join(o) + "</svg>\n")

def table(head, rows, widths, y=90, x=155, ok=()):
    o = [r(x, y, sum(widths), 24, "#cfd9e1")]
    cx = x
    for c, w in zip(head, widths):
        o.append(t(cx + 6, y + 17, c, 12, bold=True)); cx += w
    for i, row in enumerate(rows):
        yy = y + 24 + i * 24
        o.append(r(x, yy, sum(widths), 24, "#e6f4ea" if i in ok else ("#fff" if i % 2 else "#f7f9fb")))
        cx = x
        for c, w in zip(row, widths):
            o.append(t(cx + 6, yy + 17, c, 12, mono=True)); cx += w
    return o

def terminal(lines, y=90):
    o = [r(155, y, 720, 290, "#101820", rx=4)]
    for i, s in enumerate(lines):
        o.append(t(168, y + 24 + i * 22, s, 13, "#8be9a0" if s.startswith("[") else "#e6edf3", mono=True))
    return o

def tabs(names, active, y=50):
    o, x = [], 155
    for n in names:
        w = 12 + 8 * len(n)
        o += [r(x, y, w, 26, "#fff" if n == active else "#dfe6ec", "#8a9aa8", 3), t(x + 6, y + 18, n, 12, bold=n == active)]
        x += w + 4
    return o

def field(x, y, label, value, w=300):
    return [t(x, y + 17, label, 13), r(x + 130, y, w, 24, "#fff", "#8a9aa8", 3), t(x + 138, y + 17, value, 13, mono=True)]

S = {}
S["01-connect"] = ("Login", None, field(250, 90, "Connect To", "192.0.2.10:8291") + field(250, 130, "Login", "admin")
    + field(250, 170, "Password", "********") + [r(380, 215, 120, 30, "#2f5d7c", rx=4), t(415, 235, "Connect", 13, "#fff", True), mark(690, 102, 1), mark(520, 230, 2)],
    ["Type the router's public IP and WinBox port.", "Connect. Keep this window open during the whole installation."])
S["02-safe-mode"] = ("admin@router", None, [r(155, 50, 110, 28, "#f4c430", "#8a6d00", 4), t(170, 69, "Safe Mode", 13, bold=True), mark(285, 64, 1),
    t(155, 120, "Button pressed (highlighted) = changes are undone if the connection drops.", 14)],
    ["Press Safe Mode (or Ctrl+X in Terminal) before firewall and route changes; press again to keep them."])
S["03-upload"] = ("Files", "Files", tabs(["File", "Cloud Backup"], "File") + table(["File Name", "Type", "Size"],
    [["00-settings.rsc", "script", "1 KiB"], ["10-both-management.rsc", "script", "1 KiB"], ["20-ir-tunnels.rsc", "script", "4.5 KiB"], ["cacert.pem", ".pem file", "185 KiB"]], [330, 150, 120])
    + [r(300, 260, 420, 70, "#fff7e6", "#d9480f", 6), t(330, 300, "drag the files from your computer and drop here", 13), mark(300, 260, 1)],
    ["Open Files and drag the .rsc files from your computer into the list."])
S["04-import"] = ("Terminal", "New Terminal", terminal(["[admin@MikroTik] > /import 00-settings.rsc", "Script file loaded and executed successfully", "",
    "[admin@MikroTik] > /import 10-both-management.rsc", "Script file loaded and executed successfully"]) + [mark(140, 303, 1), mark(560, 114, 2)],
    ["Open New Terminal.", "Import one file at a time. Stop at the first error and read the line number."])
S["05-firewall-mgmt"] = ("Firewall", "IP", tabs(["Filter Rules", "NAT", "Mangle", "Address Lists"], "Filter Rules") + table(["#", "Action", "Chain", "Dst. Port", "Src. List", "Comment"],
    [["0", "drop", "input", "22,8291", "!MGMT-TRUSTED", "MGMT-ACL-DROP"]], [30, 80, 80, 100, 160, 260], ok=(0,)) + [mark(160, 114, 1)],
    ["Under IP > Firewall check the rule. Then open a SECOND WinBox window to prove you can still log in."])
S["06-scheduler"] = ("Scheduler", "System", table(["Name", "Interval", "On Event", "Next Run"],
    [["MPTM-ROLLBACK", "00:10:00", "disable MGMT-ACL-DROP", "10 min"]], [180, 100, 290, 130]) + [mark(160, 114, 1)],
    ["System > Scheduler: the safety timer. Remove it only after the second login works (90-finish does it)."])
S["07-certificate"] = ("Files", "Files", table(["File Name", "Type", "Size"], [["mptm-sstp-ca.crt", ".crt file", "1 KiB"]], [330, 150, 120], ok=(0,))
    + [mark(160, 114, 1), t(155, 180, "IR router > Files > download to your computer", 14), t(155, 205, "UN router > Files > drop it there", 14), mark(560, 200, 2)],
    ["After 20-ir-tunnels the CA certificate appears on the IR router.", "Copy it to the foreign router before importing 30-un-tunnels-routes."])
S["08-interfaces"] = ("Interface List", "Interfaces", tabs(["Interface", "GRE Tunnel", "Ethernet"], "Interface") + table(["Flags", "Name", "Type", "MTU"],
    [["R", "mptm-ipsec-gre", "GRE Tunnel", "1420"], ["R", "mptm-gre", "GRE Tunnel", "1476"], ["DR", "<sstp-mptm-un-sstp>", "SSTP Server Binding", "1450"], ["DR", "<l2tp-mptm-un-v3-ip>", "L2TP Server Binding", "1450"]],
    [60, 260, 220, 80], ok=(0, 1, 2, 3)) + [mark(160, 114, 1)], ["All four tunnel interfaces show R (running)."])
S["09-ipsec"] = ("IPsec", "IP", tabs(["Policies", "Peers", "Identities", "Active Peers", "Installed SAs"], "Active Peers") + table(["ID", "State", "Remote Address", "Uptime"],
    [["", "established", "198.51.100.20", "00:05:12"]], [100, 180, 260, 140], ok=(0,)) + [mark(160, 114, 1)], ["IP > IPsec > Active Peers: state must be established."])
S["10-routes"] = ("Route List", "IP", table(["Flags", "Dst. Address", "Gateway", "Distance", "Table", "Comment"],
    [["As", "0.0.0.0/0", "10.250.0.62", "5", "FOREIGN", "MPTM-FOREIGN-IPSEC"], ["s", "0.0.0.0/0", "10.250.0.46", "10", "FOREIGN", "MPTM-FOREIGN-SSTP"],
     ["s", "0.0.0.0/0", "10.250.0.6", "30", "FOREIGN", "MPTM-FOREIGN-GRE"], ["s", "0.0.0.0/0", "10.250.0.54", "40", "FOREIGN", "MPTM-FOREIGN-L2TPV3-IP"],
     ["s", "0.0.0.0/0", "blackhole", "254", "FOREIGN", "MPTM-FOREIGN-KILLSWITCH"]], [50, 100, 110, 70, 90, 290], ok=(0,)) + [mark(160, 114, 1)],
    ["IP > Routes: only the IPsec route is active (A). The others wait as backups."])
S["11-address-list"] = ("Firewall", "IP", tabs(["Filter Rules", "NAT", "Mangle", "Address Lists"], "Address Lists") + table(["Name", "Address", "Comment"],
    [["MPTM-DIRECT-ALLOWED", "2.144.0.0/14", "MPTM-IR-DB-MANAGED"], ["MPTM-DIRECT-ALLOWED", "5.22.0.0/17", "MPTM-IR-DB-MANAGED"], ["MGMT-TRUSTED", "203.0.113.5", "admin"]], [240, 200, 260])
    + [t(155, 220, "Bottom of the window: more than 1000 items", 14), mark(470, 215, 1)], ["The Iranian IP list must be loaded before step 50."])
S["12-nat"] = ("Firewall", "IP", tabs(["Filter Rules", "NAT", "Mangle", "Address Lists"], "NAT") + table(["#", "Action", "Chain", "Comment"],
    [["0", "accept", "srcnat", "MPTM-IPSEC-GRE-NO-NAT"], ["1", "src-nat", "srcnat", "MPTM-DNS-TUNNEL-SOURCE"], ["..", "src-nat", "srcnat", "MPTM-SPLIT-NAT-..."], ["..", "masquerade", "srcnat", "MPTM-WAN-MASQUERADE"]],
    [40, 120, 90, 440], ok=(0,)) + [mark(160, 114, 1)], ["MPTM-IPSEC-GRE-NO-NAT must stay above masquerade."])
S["13-log"] = ("Log", "Log", table(["Time", "Topics", "Message"], [["12:00:01", "script,error", "MPTM-IPSEC-GUARD reverted to SSTP peer=3/10"], ["12:06:10", "script,warning", "MPTM-IPSEC-GUARD returned to IPsec after 5m healthy"], ["12:10:00", "script,info", "MPTM DB: unchanged; LKG verified"]], [80, 120, 500]),
    ["Log shows what the guard and the list updater did."])

for name, (title, menu, body, notes) in S.items():
    (OUT / f"{name}.svg").write_text(frame(title, menu, body, notes), encoding="utf-8")
print(len(S), "drawings")
