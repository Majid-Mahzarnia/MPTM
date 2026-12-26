# IR router: routes, probe table and DNS rules. LAN traffic is NOT moved yet (that is step 50).
:global MptmLanIp
:global MptmLanIf
:global MptmDnsIr1
:global MptmDnsIr2
:if ([:typeof $MptmLanIp]="nothing") do={:error "Import 00-settings.rsc first"}
/routing table add name=FOREIGN fib
/routing table add name=MPTM-PROBE-IPSEC fib
/ip route add routing-table=FOREIGN dst-address=0.0.0.0/0 gateway=10.250.0.62@main distance=5 check-gateway=ping comment=MPTM-FOREIGN-IPSEC
/ip route add routing-table=FOREIGN dst-address=0.0.0.0/0 gateway=10.250.0.46@main distance=10 check-gateway=ping comment=MPTM-FOREIGN-SSTP
/ip route add routing-table=FOREIGN dst-address=0.0.0.0/0 gateway=10.250.0.6@main distance=30 check-gateway=ping comment=MPTM-FOREIGN-GRE
/ip route add routing-table=FOREIGN dst-address=0.0.0.0/0 gateway=10.250.0.54@main distance=40 check-gateway=ping comment=MPTM-FOREIGN-L2TPV3-IP
/ip route add routing-table=FOREIGN dst-address=0.0.0.0/0 blackhole distance=254 comment=MPTM-FOREIGN-KILLSWITCH
/ip route add dst-address=10.250.0.0/24 blackhole distance=254 comment=MPTM-TUNNEL-NET-KILLSWITCH
/ip route add routing-table=MPTM-PROBE-IPSEC dst-address=0.0.0.0/0 gateway=10.250.0.62@main distance=1 comment=MPTM-PROBE-DEFAULT-IPSEC
/ip route add routing-table=MPTM-PROBE-IPSEC dst-address=0.0.0.0/0 blackhole distance=254 comment=MPTM-PROBE-KILLSWITCH-IPSEC
/routing rule add src-address=10.250.0.61/32 dst-address=8.8.8.8/32 action=lookup-only-in-table table=MPTM-PROBE-IPSEC comment=MPTM-PROBE-RULE-IPSEC
/routing rule add dst-address=($MptmDnsIr1 . "/32") action=lookup-only-in-table table=main comment=MPTM-DNS-DIRECT-1
/routing rule add dst-address=($MptmDnsIr2 . "/32") action=lookup-only-in-table table=main comment=MPTM-DNS-DIRECT-2
/routing rule add dst-address=1.1.1.1/32 action=lookup-only-in-table table=FOREIGN comment=MPTM-DNS-TUNNEL-1.1.1.1
/routing rule add dst-address=1.0.0.1/32 action=lookup-only-in-table table=FOREIGN comment=MPTM-DNS-TUNNEL-1.0.0.1
/interface list add name=MPTM-MGMT-LAN
/interface list member add list=MPTM-MGMT-LAN interface=$MptmLanIf
/ip firewall address-list add list=MPTM-DNS-IR address=$MptmDnsIr1
/ip firewall address-list add list=MPTM-DNS-IR address=$MptmDnsIr2
/ip firewall address-list add list=MPTM-DNS-FOREIGN address=1.1.1.1
/ip firewall address-list add list=MPTM-DNS-FOREIGN address=1.0.0.1
# the router's own DNS goes through the tunnel (needed by the next step)
/ip dns set servers=1.1.1.1,1.0.0.1 query-total-timeout=8s
/ip firewall nat add chain=srcnat action=src-nat dst-address-list=MPTM-DNS-FOREIGN routing-mark=FOREIGN src-address-type=local to-addresses=$MptmLanIp comment=MPTM-DNS-TUNNEL-SOURCE
/ip firewall mangle add chain=output action=mark-routing new-routing-mark=FOREIGN passthrough=no dst-address-list=MPTM-DNS-FOREIGN comment=MPTM-DNS-OUTPUT-ROUTE
