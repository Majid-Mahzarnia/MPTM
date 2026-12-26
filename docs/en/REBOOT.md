# After a reboot

Verified on 2026-12-26 by rebooting both routers several times.

## Expected

1. Tunnels come up within about 30 seconds.
2. The guard does nothing for the first 2 minutes.
3. If one router saw the other disappear and fell back to SSTP, it returns to IPsec after 5 healthy
   minutes (about 8 minutes after a reboot). Internet keeps working during that time.

## Check (after 10 minutes)

| Check | Expected |
| --- | --- |
| IR `/ip route print where comment~"IPSEC"` | distance 5, active |
| UN `/ip route print where comment="MPTM-RETURN-IPSEC"` | distance 5, active |
| `/interface print where name=mptm-ipsec-gre` | running on both |
| `/log print where message~"IPSEC-GUARD"` | a fallback may be followed by "returned to IPsec" |

## Two faults found and fixed

| Fault | Cause | Fix |
| --- | --- | --- |
| IPsec+GRE dead after reboot | the catch-all `masquerade` NATed the first inner GRE packet, so it never matched the IPsec policy | `MPTM-IPSEC-GRE-NO-NAT` accept rule before masquerade |
| Stuck on SSTP after reboot | guard ran before tunnels were up, and was one-way | 2-minute boot delay and return after 5 healthy minutes |

Clearing an already stuck GRE connection entry needed the inner GRE interface disabled for 40 seconds
(longer than the 30-second entry timeout); removing the entry alone did not last.
