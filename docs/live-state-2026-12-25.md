<div dir="rtl" align="right">

# وضعیت زنده — ۲۵ دسامبر ۲۰۲۶ / Live state

</div>

This records what the routers actually ran. It overrides older as-built statements.

| Item | State |
| --- | --- |
| V4.1 workers and watchdogs | **Disabled on both routers** since 12-24 about 16:05. No automatic failover. |
| Protected route | Static, SSTP active. IPsec route present. |
| Tunnel health | Intermittent. Loss reached 100% for a short period on 12-25 while the plain public path between the routers was also losing 95%. |
| Latency at last test | IPsec about 250 ms, SSTP about 540 ms. |
| IR database updater | Scheduler enabled, 6 h. |
| OpenVPN, PPTP | Not in use. |

## Sanitized as-built configuration

- [MPTM-IR](../config/as-built/MPTM-IR.sanitized.rsc)
- [MPTM-UN](../config/as-built/MPTM-UN.sanitized.rsc)

They contain baseline parts that were missing from this repository (tunnels, routes, Safe-Static, probes, OSPF). **Reference only, do not import.** Public addresses are documentation ranges, keys are `REDACTED`, ports are placeholders, large and private address lists are omitted, and passwords and certificates are not included.

## Next steps

1. Measure both encrypted lanes, then choose the active one with a timed rollback.
2. Add a hold-down before automatic failback, then re-enable V4.1.
3. Fix the database updater's interrupted-transaction lock.
4. Repeat the security check.
