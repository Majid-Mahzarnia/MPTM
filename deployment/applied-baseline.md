> **Historical (2026-12-26):** describes the removed V4.1 design. Current design: [README](../README.md).

> **HISTORICAL / DO NOT EXECUTE.** The commands below describe a superseded static-only phase and can disable the current V4.1 controls and split routing. For active setup and recovery, use [current runbook](../docs/operations-runbook.md) and accepted release. Retained solely as engineering history.

# Applied baseline commands
Reconstructed from the applied deployment conversation. Not a complete fresh-install export. Existing named routes, lists and rules are prerequisites. Do not blindly import into another router.
## UN
```routeros
:if ([/system identity get name]="MPTM-UN") do={ /system scheduler disable [find where name="MPTM-Return-Manager"]; /system scheduler disable [find where name="MPTM-Watchdog"]; /ip route enable [find where comment~"^MPTM-RETURN-"]; /ip firewall nat enable [find where comment="MPTM-FOREIGN-EGRESS"]; } else={:error "WRONG ROUTER"}
```
## IR
```routeros
:if ([/system identity get name]="MPTM-IR") do={ /system scheduler disable [find where name="MPTM-DB-Updater"]; /system scheduler disable [find where name="MPTM-Master-Worker"]; /system scheduler disable [find where name="MPTM-Watchdog"]; /ip firewall filter remove [find where comment="MPTM-BASELINE-NO-WAN"]; /ip firewall filter add chain=forward src-address=192.168.176.0/24 out-interface=ether1 action=drop comment="MPTM-BASELINE-NO-WAN"; /ip firewall filter move [find where comment="MPTM-BASELINE-NO-WAN"] 0; /ip firewall mangle disable [find where comment~"^MPTM-SPLIT-"]; /ip firewall mangle disable [find where comment~"^MPTM-ROUTE-"]; /ip firewall mangle enable [find where comment="MPTM-SPLIT-LOCAL"]; /ip firewall mangle enable [find where comment="MPTM-SPLIT-LAN"]; /ip firewall mangle enable [find where comment="MPTM-SPLIT-HAPROXY"]; /ip firewall mangle enable [find where comment="MPTM-SPLIT-DEFAULT"]; /ip route enable [find where comment~"^MPTM-FOREIGN-"]; /ip route enable [find where comment~"^MPTM-HAPROXY-RETURN-"]; } else={:error "WRONG ROUTER"}
```
## IR DNS
```routeros
:if ([/system identity get name]="MPTM-IR") do={
 /ip firewall filter remove [find where comment~"^MPTM-DNS-LIVE-"];
 /ip firewall filter add chain=output out-interface=ether1 protocol=udp dst-port=53 dst-address-list=!MPTM-DNS-IR action=drop comment="MPTM-DNS-LIVE-OUTPUT-UDP";
 /ip firewall filter add chain=output out-interface=ether1 protocol=tcp dst-port=53 dst-address-list=!MPTM-DNS-IR action=drop comment="MPTM-DNS-LIVE-OUTPUT-TCP";
 /ip firewall filter add chain=output out-interface=ether1 protocol=tcp dst-port=853 action=drop comment="MPTM-DNS-LIVE-DOT";
 /ip firewall filter add chain=output out-interface=ether1 protocol=udp dst-port=853 action=drop comment="MPTM-DNS-LIVE-DOQ";
 /ip firewall filter add chain=input in-interface=!ether2 protocol=udp dst-port=53 action=drop comment="MPTM-DNS-LIVE-INPUT-UDP";
 /ip firewall filter add chain=input in-interface=!ether2 protocol=tcp dst-port=53 action=drop comment="MPTM-DNS-LIVE-INPUT-TCP";
 :foreach r in=[/ip firewall filter find where comment~"^MPTM-DNS-LIVE-"] do={ /ip firewall filter move $r 0 };
 /routing rule enable [find where comment~"^MPTM-DNS-DIRECT-"];
 /routing rule enable [find where comment~"^MPTM-DNS-TUNNEL-"];
 /ip firewall mangle enable [find where comment="MPTM-DNS-OUTPUT-ROUTE"];
 /ip firewall nat enable [find where comment="MPTM-DNS-TUNNEL-SOURCE"];
 /ip dns static enable [find where comment="MPTM-DNS-IR-ZONE"];
 /ip dns set servers=1.1.1.1,1.0.0.1 allow-remote-requests=yes use-doh-server="" cache-size=4096KiB query-server-timeout=2s query-total-timeout=8s;
 /ip dns cache flush;
} else={:error "WRONG ROUTER"}
```
Operator confirmed working Agent connectivity after deployment. Full outage/reboot and public publishing acceptance not established. No WAN addresses or credentials included.
