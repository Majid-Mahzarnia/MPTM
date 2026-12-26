# Foreign (UN) router: client side of the four lanes, return routes and NAT.
# Upload mptm-sstp-ca.crt (created on IR) to this router BEFORE importing.
:global MptmIrPub
:global MptmUnPub
:global MptmUnGw
:global MptmUnWanIf
:global MptmLanNet
:global MptmIpsecSecret
:global MptmSstpPass
:global MptmL2tpPass
:if ([:typeof $MptmIrPub]="nothing") do={:error "Import 00-settings.rsc first"}
:if ([:len [/file find where name="mptm-sstp-ca.crt"]]=0) do={:error "Upload mptm-sstp-ca.crt first"}
/system identity set name=MPTM-UN
/certificate import file-name=mptm-sstp-ca.crt passphrase=""
# lane 1
/interface bridge add name=mptm-ipsec-loopback protocol-mode=none
/ip address add address=10.250.0.34/32 interface=mptm-ipsec-loopback comment=MPTM-IPSEC
/ip ipsec profile add name=mptm-ipsec hash-algorithm=sha256 enc-algorithm=aes-128 dh-group=modp2048 lifetime=8h dpd-interval=10s dpd-maximum-failures=3
/ip ipsec proposal add name=mptm-ipsec enc-algorithms=aes-128-gcm auth-algorithms="" pfs-group=modp2048
/ip ipsec peer add name=mptm-ipsec address=($MptmIrPub . "/32") local-address=$MptmUnPub exchange-mode=ike2 profile=mptm-ipsec
/ip ipsec identity add peer=mptm-ipsec secret=$MptmIpsecSecret
/ip ipsec policy add peer=mptm-ipsec tunnel=yes src-address=10.250.0.34/32 dst-address=10.250.0.33/32 proposal=mptm-ipsec
/ip route add dst-address=10.250.0.33/32 gateway=$MptmUnGw comment=MPTM-IPSEC-ENDPOINT-ROUTE
/interface gre add name=mptm-ipsec-gre local-address=10.250.0.34 remote-address=10.250.0.33 mtu=1420 keepalive=1s,3 allow-fast-path=no
/ip address add address=10.250.0.62/30 interface=mptm-ipsec-gre comment=MPTM-IPSEC-GRE
/ip firewall filter add chain=output action=drop protocol=gre src-address=10.250.0.34 dst-address=10.250.0.33 ipsec-policy=out,none comment=MPTM-IPSEC-GRE-NO-LEAK
/ip firewall filter add chain=input action=drop protocol=gre src-address=10.250.0.33 dst-address=10.250.0.34 ipsec-policy=in,none comment=MPTM-IPSEC-GRE-IN-PROTECT
# lanes 2-4
/interface sstp-client add name=mptm-sstp connect-to=$MptmIrPub user=mptm-un-sstp password=$MptmSstpPass authentication=mschap2 tls-version=only-1.2 pfs=yes verify-server-certificate=yes keepalive-timeout=5 max-mtu=1450 max-mru=1450 disabled=no
/interface gre add name=mptm-gre local-address=$MptmUnPub remote-address=$MptmIrPub mtu=1476 keepalive=1s,3
/ip address add address=10.250.0.6/30 interface=mptm-gre comment=MPTM-GRE
/interface l2tp-client add name=mptm-l2tpv3-ip connect-to=$MptmIrPub user=mptm-un-v3-ip password=$MptmL2tpPass allow=mschap2 l2tp-proto-version=l2tpv3-ip l2tpv3-circuit-id=MPTM-V3 disabled=no
# return routes to the Iranian LAN, with a blackhole when every lane is down
/ip route add dst-address=$MptmLanNet gateway=10.250.0.61 distance=5 check-gateway=ping comment=MPTM-RETURN-IPSEC
/ip route add dst-address=$MptmLanNet gateway=10.250.0.45 distance=10 check-gateway=ping comment=MPTM-RETURN-SSTP
/ip route add dst-address=$MptmLanNet gateway=10.250.0.5 distance=30 check-gateway=ping comment=MPTM-RETURN-GRE
/ip route add dst-address=$MptmLanNet gateway=10.250.0.53 distance=40 check-gateway=ping comment=MPTM-RETURN-L2TPV3-IP
/ip route add dst-address=$MptmLanNet blackhole distance=254 comment=MPTM-RETURN-KILLSWITCH
/ip route add dst-address=10.250.0.0/24 blackhole distance=254 comment=MPTM-TUNNEL-NET-KILLSWITCH
/ip firewall nat add chain=srcnat action=src-nat src-address=$MptmLanNet out-interface=$MptmUnWanIf to-addresses=$MptmUnPub comment=MPTM-FOREIGN-EGRESS
/ip firewall nat add chain=srcnat action=src-nat src-address=10.250.0.61 dst-address=8.8.8.8 protocol=icmp out-interface=$MptmUnWanIf to-addresses=$MptmUnPub comment=MPTM-PROBE-NAT-IPSEC
/ip dns set servers=1.1.1.1 allow-remote-requests=no
