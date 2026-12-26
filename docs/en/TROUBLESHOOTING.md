# Troubleshooting

Look before changing anything. Keep one management session open.

| Symptom | Check | Fix |
| --- | --- | --- |
| Cannot reach the router | your public IP against `MGMT-TRUSTED` | add it from the console or an allowed address |
| Foreign sites down, Iranian sites fine | `/ip route print where routing-table=FOREIGN`; only blackhole active means every lane is down | ping the peer public IP; check `/ip ipsec active-peers`, `/interface print` |
| Route stays on SSTP, IPsec is healthy | `/log print where message~"IPSEC-GUARD"`; distance is 15. It returns by itself after 5 healthy minutes | `/ip route set [find where comment="MPTM-FOREIGN-IPSEC"] distance=5` on IR, and `MPTM-RETURN-IPSEC` on UN |
| IPsec+GRE down after a reboot, IKE established | IR `/ip firewall connection print where protocol=gre` shows a source-NATed inner GRE entry | see [REBOOT](REBOOT.md) |
| All lanes lossy at once | ping the peer **public** IP; if it loses too, the path between providers is at fault | wait or contact the provider |
| One side up, other side down | compare the route distances on both routers | set both to the same lane |
| UDP tunnels lose 10-35% | seen with VXLAN, L2TPv2, L2TPv3-UDP | do not use them on this path |
| DNS fails | `/ip dns print`, routing rules `MPTM-DNS-*` | check the FOREIGN route first |
| An Iranian site goes through the tunnel | is its IP in `MPTM-DIRECT-ALLOWED`? | add it to `MPTM-MANUAL-DIRECT` |
| IP list is old | `/log print where message~"MPTM DB"`, scheduler `MPTM-DB-Updater` | run `/system script run MPTM-DB-Updater-V2` |
| `UNFINISHED TRANSACTION` | stage lists left behind | use the [recovery block](../../config/as-built/MPTM-IR.db-recovery.rsc) |
| List not published to GitHub | log message `no token`, or HTTP 401/403 | recreate the token with Contents read and write |
| `/import` prints `interrupted` | the script stopped part-way | check which lines took effect, then run the rest one by one |
| `/ping routing-table=` is rejected | not supported | ping with `src-address=` and a routing rule |
| Suspect compromise | unknown users, schedulers, scripts, netwatch, DNS servers, containers | see the [incident report](../security/INCIDENT-2026-12-25.md) |

## During installation

| Symptom | Fix |
| --- | --- |
| `Import 00-settings.rsc first` | import the settings file on this router, in the same user session |
| `Settings still hold example values` | edit your copy of the settings file |
| `/import` stops with `line N column M` | open that line; run the remaining commands one by one. Do not import the whole file again |
| `already have such entry` | that line already ran; skip it |
| Locked out after step 1 | wait 10 minutes (rollback disables the rule), then check `MptmAdminIp` |
| `Upload mptm-sstp-ca.crt first` | copy the CA file from IR to UN |
| SSTP does not connect | certificate name must equal the IR public IP; clocks correct on both routers |
| `ssl: no trusted CA certificate` | import `cacert.pem` |
| `Lane 1 is not active yet` | `/ip ipsec active-peers print`; same secret on both; UDP 500/4500 open |
| Start over | restore the backup taken before installation, or `/system reset-configuration` (console required) |
