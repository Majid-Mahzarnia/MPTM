<div dir="rtl" align="right">

# وضعیت زنده — ۲۵ دسامبر ۲۰۲۶ / Live state

</div>

This records what the routers actually ran. It overrides older as-built statements.

| Item | State |
| --- | --- |
| V4.1 workers and watchdogs | **Disabled on both routers** since 12-24 about 16:05. No automatic failover. |
| Protected route | **Since 12-26: static, IPsec active** (distance 5), SSTP standby (10). One-way guard returns to SSTP. |
| Tunnel health | Intermittent. Loss reached 100% for a short period on 12-25 while the plain public path between the routers was also losing 95%. |
| 15-min ping test, 12-25 | IPsec 0% loss, 244 ms avg. SSTP 2%, 502 ms. UDP lanes (VXLAN, L2TPv2, L2TPv3-UDP) about 20% loss. Underlay 4%, 244 ms. |
| MAC-Telnet and MAC-WinBox | Since 12-26: LAN only on IR, disabled on UN. |
| IR database updater | Scheduler enabled, 6 h. |
| OpenVPN, PPTP | Not in use. |

## Sanitized as-built configuration

- [MPTM-IR](../config/as-built/MPTM-IR.sanitized.rsc)
- [MPTM-UN](../config/as-built/MPTM-UN.sanitized.rsc)

They contain baseline parts that were missing from this repository (tunnels, routes, Safe-Static, probes, OSPF). **Reference only, do not import.** Public addresses are documentation ranges, keys are `REDACTED`, ports are placeholders, large and private address lists are omitted, and passwords and certificates are not included.

## Next steps

1. ~~Measure the lanes and choose the active one.~~ Done 12-26. A LAN host saw median latency drop from 464 to 206 ms with no lost pings. Throughput is not measured.
   Guard: [IR](../config/as-built/MPTM-IR.ipsec-guard.rsc), [UN](../config/as-built/MPTM-UN.ipsec-guard.rsc). After an automatic return, set the IPsec route distance back to 5 by hand. The sanitized exports predate this change.
2. Add a hold-down before automatic failback, then re-enable V4.1.
3. Fix the database updater's interrupted-transaction lock.
4. Repeat the security check.
