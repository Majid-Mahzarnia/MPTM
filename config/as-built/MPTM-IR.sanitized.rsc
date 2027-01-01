# MPTM-IR as-built reference, 2026-12-26. SANITIZED: do not import as-is.
# Public addresses are documentation ranges; ports and large address lists are omitted or replaced.
# omitted address list MPTM-DIRECT-ALLOWED: 1980 entries
# omitted address list MGMT-TRUSTED: 34 entries
# omitted address list MPTM-IR-DB-LKG: 1980 entries
/interface bridge add name=mptm-ipsec-loopback protocol-mode=none
/interface ethernet set [ find default-name=ether1 ] disable-running-check=no
/interface ethernet set [ find default-name=ether2 ] disable-running-check=no
/interface gre add keepalive=1s,3 local-address=192.0.2.10 mtu=1476 name=mptm-gre remote-address=198.51.100.20
/interface gre add allow-fast-path=no keepalive=1s,3 local-address=10.250.0.33 mtu=1420 name=mptm-ipsec-gre remote-address=10.250.0.34
/interface list add name=MPTM-MGMT-LAN
/interface wireless security-profiles set [ find default=yes ] supplicant-identity=MikroTik
/iot lora servers add address=eu.mikrotik.thethings.industries name=TTN-EU protocol=UDP
/iot lora servers add address=us.mikrotik.thethings.industries name=TTN-US protocol=UDP
/iot lora servers add address=eu1.cloud.thethings.industries name="TTS Cloud (eu1)" protocol=UDP
/iot lora servers add address=nam1.cloud.thethings.industries name="TTS Cloud (nam1)" protocol=UDP
/iot lora servers add address=au1.cloud.thethings.industries name="TTS Cloud (au1)" protocol=UDP
/iot lora servers add address=eu1.cloud.thethings.network name="TTN V3 (eu1)" protocol=UDP
/iot lora servers add address=nam1.cloud.thethings.network name="TTN V3 (nam1)" protocol=UDP
/iot lora servers add address=au1.cloud.thethings.network name="TTN V3 (au1)" protocol=UDP
/ip ipsec profile add dh-group=modp2048 dpd-interval=10s dpd-maximum-failures=3 enc-algorithm=aes-128 hash-algorithm=sha256 lifetime=8h name=mptm-ipsec
/ip ipsec peer add address=198.51.100.20/32 exchange-mode=ike2 local-address=192.0.2.10 name=mptm-ipsec passive=yes profile=mptm-ipsec
/ip ipsec proposal add auth-algorithms="" enc-algorithms=aes-128-gcm name=mptm-ipsec pfs-group=modp2048
/ppp profile add change-tcp-mss=yes local-address=10.250.0.21 name=mptm-l2tpv2 only-one=yes remote-address=10.250.0.22 use-compression=no use-encryption=no use-ipv6=no use-mpls=no
/ppp profile add change-tcp-mss=yes local-address=10.250.0.53 name=mptm-l2tpv3-ip only-one=yes remote-address=10.250.0.54 use-compression=no use-encryption=no use-ipv6=no use-mpls=no
/ppp profile add change-tcp-mss=yes local-address=10.250.0.45 name=mptm-sstp only-one=yes remote-address=10.250.0.46 use-compression=no use-encryption=no use-ipv6=no use-mpls=no
/routing table add fib name=FOREIGN
/routing table add fib name=MPTM-PROBE-GRE
/routing table add fib name=MPTM-PROBE-IPSEC
/routing table add fib name=MPTM-PROBE-L2TPV3-IP
/routing table add fib name=MPTM-PROBE-SSTP
/ipv6 settings set accept-redirects=no accept-router-advertisements=no disable-ipv6=yes forward=no
/interface l2tp-server server set authentication=mschap2 default-profile=mptm-l2tpv2 enabled=yes l2tpv3-circuit-id=MPTM-V3 max-sessions=3
/interface list member add interface=ether2 list=MPTM-MGMT-LAN
/interface ovpn-server server set auth=sha256 certificate=*74 cipher=aes128-cbc keepalive-timeout=30 max-mtu=1450 netmask=30 port=8443 tls-version=only-1.2
/interface sstp-server server set authentication=mschap2 certificate=mptm-sstp-server default-profile=mptm-sstp enabled=yes keepalive-timeout=5 max-mru=1450 max-mtu=1450 pfs=yes tls-version=only-1.2
/ip address add address=192.0.2.10/24 interface=ether1 network=192.0.2.0
/ip address add address=192.168.176.254/24 interface=ether2 network=192.168.176.0
/ip address add address=10.250.0.5/30 comment=MPTM-GRE interface=mptm-gre network=10.250.0.4
/ip address add address=10.250.0.33 comment=MPTM-IPSEC interface=mptm-ipsec-loopback network=10.250.0.33
/ip address add address=10.250.0.61/30 comment=MPTM-IPSEC-GRE interface=mptm-ipsec-gre network=10.250.0.60
/ip dns set allow-remote-requests=yes cache-size=4096KiB query-total-timeout=8s servers=1.1.1.1,1.0.0.1
/ip dns static add address-list=MPTM-MANUAL-DIRECT comment=MPTM-DNS-IR-ZONE forward-to=217.218.127.127 regexp="(^|\\.)ir\$" type=FWD
/ip firewall address-list add address=217.218.127.127 comment="MPTM DOMESTIC DNS" list=MPTM-DNS-IR
/ip firewall address-list add address=217.218.155.155 comment="MPTM DOMESTIC DNS" list=MPTM-DNS-IR
/ip firewall address-list add address=1.1.1.1 comment="MPTM FOREIGN DNS" list=MPTM-DNS-FOREIGN
/ip firewall address-list add address=1.0.0.1 comment="MPTM FOREIGN DNS" list=MPTM-DNS-FOREIGN
/ip firewall address-list add address=ipmyp.com list=MPTM-MANUAL-DIRECT
/ip firewall filter add action=accept chain=forward comment=MPTM-AGENT-SSH-DIRECT-ALLOW connection-nat-state=dstnat connection-state=established in-interface=ether2 out-interface=ether1 protocol=tcp src-address=192.168.176.108 src-port=22
/ip firewall filter add action=accept chain=forward comment=MPTM-AGENT-SSH-ALLOW connection-nat-state=dstnat dst-address=192.168.176.108 dst-port=22 in-interface=ether1 protocol=tcp
/ip firewall filter add action=accept chain=forward comment=MPTM-SERVER110-RDP-ALLOW connection-nat-state=dstnat dst-address=192.168.176.110 dst-port=3389 in-interface=ether1 protocol=tcp
/ip firewall filter add action=accept chain=forward comment=MPTM-SERVER110-RDP-RETURN-ALLOW connection-mark=MPTM-SERVER110-RDP connection-nat-state=dstnat connection-state=established in-interface=ether2 out-interface=ether1 protocol=tcp src-address=192.168.176.110 src-port=3389
/ip firewall filter add action=jump chain=forward comment=MPTM-GUARD-FORWARD jump-target=MPTM-SPLIT-GUARD out-interface=ether1 src-address=192.168.176.0/24
/ip firewall filter add action=accept chain=forward comment=MPTM-AGENT-SSH-RETURN-ALLOW connection-mark=MPTM-AGENT-SSH disabled=yes in-interface=ether2
/ip firewall filter add action=drop chain=forward comment=MPTM-BASELINE-NO-WAN disabled=yes out-interface=ether1 src-address=192.168.176.0/24
/ip firewall filter add action=drop chain=output comment=MPTM-DNS-LIVE-OUTPUT-UDP dst-address-list=!MPTM-DNS-IR dst-port=53 out-interface=ether1 protocol=udp
/ip firewall filter add action=drop chain=output comment=MPTM-DNS-LIVE-OUTPUT-TCP dst-address-list=!MPTM-DNS-IR dst-port=53 out-interface=ether1 protocol=tcp
/ip firewall filter add action=drop chain=output comment=MPTM-DNS-LIVE-DOT dst-port=853 out-interface=ether1 protocol=tcp
/ip firewall filter add action=drop chain=output comment=MPTM-DNS-LIVE-DOQ dst-port=853 out-interface=ether1 protocol=udp
/ip firewall filter add action=drop chain=input comment=MPTM-DNS-LIVE-INPUT-UDP dst-port=53 in-interface=!ether2 protocol=udp
/ip firewall filter add action=drop chain=input comment=MPTM-DNS-LIVE-INPUT-TCP dst-port=53 in-interface=!ether2 protocol=tcp
/ip firewall filter add action=drop chain=output comment=MPTM-IPSEC-GRE-NO-LEAK dst-address=10.250.0.34 ipsec-policy=out,none protocol=gre src-address=10.250.0.33
/ip firewall filter add action=drop chain=input comment=MPTM-IPSEC-GRE-IN-PROTECT dst-address=10.250.0.33 ipsec-policy=in,none protocol=gre src-address=10.250.0.34
/ip firewall filter add action=drop chain=output comment=MPTM-PROBE-NO-LEAK-GRE dst-address=8.8.8.8 out-interface=ether1 src-address=10.250.0.5
/ip firewall filter add action=drop chain=output comment=MPTM-PROBE-NO-LEAK-IPSEC dst-address=8.8.8.8 out-interface=ether1 src-address=10.250.0.61
/ip firewall filter add action=drop chain=output comment=MPTM-PROBE-NO-LEAK-L2TPV3-IP dst-address=8.8.8.8 out-interface=ether1 src-address=10.250.0.53
/ip firewall filter add action=drop chain=output comment=MPTM-PROBE-NO-LEAK-SSTP dst-address=8.8.8.8 out-interface=ether1 src-address=10.250.0.45
/ip firewall filter add action=drop chain=forward comment=MPTM-KILLSWITCH-FORCED disabled=yes dst-address-list=MPTM-FORCE-TUNNEL out-interface=ether1 src-address=192.168.176.0/24
/ip firewall filter add action=jump chain=forward comment=MPTM-KILLSWITCH-FORWARD disabled=yes dst-address-list="" jump-target=MPTM-WAN-GUARD out-interface=ether1 src-address=192.168.176.0/24
/ip firewall filter add action=drop chain=output comment=MPTM-KILLSWITCH-OUTPUT disabled=yes dst-address-list=!MPTM-DIRECT-ALLOWED out-interface=ether1 src-address=192.168.176.254
/ip firewall filter add action=drop chain=output comment=MPTM-DNS-OUTPUT-udp disabled=yes dst-address-list=!MPTM-DNS-IR dst-port=53 out-interface=ether1 protocol=udp
/ip firewall filter add action=drop chain=forward comment=MPTM-DNS-FORWARD-udp disabled=yes dst-address-list=!MPTM-DNS-IR dst-port=53 in-interface=ether2 out-interface=ether1 protocol=udp
/ip firewall filter add action=drop chain=output comment=MPTM-DNS-OUTPUT-tcp disabled=yes dst-address-list=!MPTM-DNS-IR dst-port=53 out-interface=ether1 protocol=tcp
/ip firewall filter add action=drop chain=forward comment=MPTM-DNS-FORWARD-tcp disabled=yes dst-address-list=!MPTM-DNS-IR dst-port=53 in-interface=ether2 out-interface=ether1 protocol=tcp
/ip firewall filter add action=drop chain=output comment=MPTM-DOT-OUTPUT disabled=yes dst-address-list=!MPTM-DNS-IR dst-port=853 out-interface=ether1 protocol=tcp
/ip firewall filter add action=drop chain=forward comment=MPTM-DOT-FORWARD disabled=yes dst-address-list=!MPTM-DNS-IR dst-port=853 in-interface=ether2 out-interface=ether1 protocol=tcp
/ip firewall filter add action=drop chain=output comment=MPTM-DOQ-OUTPUT disabled=yes dst-address-list=!MPTM-DNS-IR dst-port=853 out-interface=ether1 protocol=udp
/ip firewall filter add action=drop chain=forward comment=MPTM-DOQ-FORWARD disabled=yes dst-address-list=!MPTM-DNS-IR dst-port=853 in-interface=ether2 out-interface=ether1 protocol=udp
/ip firewall filter add action=drop chain=forward comment=MPTM-HAPROXY-NO-WAN dst-address=172.30.100.0/24 out-interface=ether1
/ip firewall filter add action=drop chain=MPTM-SPLIT-GUARD comment=MPTM-GUARD-PRIVATE dst-address=172.30.100.0/24
/ip firewall filter add action=drop chain=MPTM-SPLIT-GUARD comment=MPTM-GUARD-FORCED dst-address-list=MPTM-FORCE-TUNNEL
/ip firewall filter add action=drop chain=MPTM-SPLIT-GUARD comment=MPTM-GUARD-FOREIGN-DNS dst-address-list=MPTM-DNS-FOREIGN
/ip firewall filter add action=drop chain=MPTM-SPLIT-GUARD comment=MPTM-GUARD-DNS-tcp dst-address-list=!MPTM-DNS-IR dst-port=53 protocol=tcp
/ip firewall filter add action=drop chain=MPTM-SPLIT-GUARD comment=MPTM-GUARD-ENCRYPTED-DNS-tcp dst-port=853 protocol=tcp
/ip firewall filter add action=drop chain=output comment=MPTM-GUARD-OUTPUT-DNS-tcp disabled=yes dst-address-list=!MPTM-DNS-IR dst-port=53 out-interface=ether1 protocol=tcp
/ip firewall filter add action=drop chain=output comment=MPTM-GUARD-OUTPUT-853-tcp disabled=yes dst-port=853 out-interface=ether1 protocol=tcp
/ip firewall filter add action=drop chain=input comment=MPTM-GUARD-PUBLIC-DNS-tcp disabled=yes dst-port=53 in-interface=ether1 protocol=tcp
/ip firewall filter add action=drop chain=MPTM-SPLIT-GUARD comment=MPTM-GUARD-DNS-udp dst-address-list=!MPTM-DNS-IR dst-port=53 protocol=udp
/ip firewall filter add action=drop chain=MPTM-SPLIT-GUARD comment=MPTM-GUARD-ENCRYPTED-DNS-udp dst-port=853 protocol=udp
/ip firewall filter add action=drop chain=output comment=MPTM-GUARD-OUTPUT-DNS-udp disabled=yes dst-address-list=!MPTM-DNS-IR dst-port=53 out-interface=ether1 protocol=udp
/ip firewall filter add action=drop chain=output comment=MPTM-GUARD-OUTPUT-853-udp disabled=yes dst-port=853 out-interface=ether1 protocol=udp
/ip firewall filter add action=drop chain=input comment=MPTM-GUARD-PUBLIC-DNS-udp disabled=yes dst-port=53 in-interface=ether1 protocol=udp
/ip firewall filter add action=return chain=MPTM-SPLIT-GUARD comment=MPTM-GUARD-DOMESTIC-DNS dst-address-list=MPTM-DNS-IR
/ip firewall filter add action=return chain=MPTM-SPLIT-GUARD comment=MPTM-GUARD-MANUAL dst-address-list=MPTM-MANUAL-DIRECT
/ip firewall filter add action=return chain=MPTM-SPLIT-GUARD comment=MPTM-GUARD-DOMESTIC dst-address-list=MPTM-DIRECT-ALLOWED
/ip firewall filter add action=drop chain=MPTM-SPLIT-GUARD comment=MPTM-GUARD-DEFAULT-DROP
/ip firewall filter add action=drop chain=output comment=MPTM-GUARD-OUTPUT-FOREIGN-DNS disabled=yes dst-address-list=MPTM-DNS-FOREIGN out-interface=ether1
/ip firewall filter add action=drop chain=input comment=MGMT-ACL-DROP connection-state=new dst-port=22,WINBOX_PORT protocol=tcp src-address-list=!MGMT-TRUSTED
/ip firewall filter add action=drop chain=input comment=MPTM-TUN-ACL dst-address=192.0.2.10 dst-port=443,1723,8443 in-interface=ether1 protocol=tcp src-address=!198.51.100.20
/ip firewall filter add action=drop chain=input comment=MPTM-TUN-ACL dst-address=192.0.2.10 dst-port=500,1701,4500,4789 in-interface=ether1 protocol=udp src-address=!198.51.100.20
/ip firewall filter add action=drop chain=input comment=MPTM-TUN-ACL dst-address=192.0.2.10 in-interface=ether1 protocol=gre src-address=!198.51.100.20
/ip firewall filter add action=drop chain=input comment=MPTM-TUN-ACL dst-address=192.0.2.10 in-interface=ether1 protocol=ipsec-esp src-address=!198.51.100.20
/ip firewall filter add action=drop chain=input comment=MPTM-TUN-ACL dst-address=192.0.2.10 in-interface=ether1 protocol=l2tp src-address=!198.51.100.20
/ip firewall mangle add action=mark-connection chain=prerouting comment=MPTM-SERVER110-RDP-IN connection-state=new dst-address=192.0.2.10 dst-port=FWD_PORT_C in-interface=ether1 new-connection-mark=MPTM-SERVER110-RDP passthrough=yes protocol=tcp
/ip firewall mangle add action=mark-routing chain=prerouting comment=MPTM-SERVER110-RDP-RETURN connection-mark=MPTM-SERVER110-RDP in-interface=ether2 new-routing-mark=main passthrough=no
/ip firewall mangle add action=mark-connection chain=prerouting comment=MPTM-AGENT-SSH-IN connection-nat-state="" connection-state=new dst-address=192.0.2.10 dst-port=FWD_PORT_A in-interface=ether1 new-connection-mark=MPTM-AGENT-SSH passthrough=yes protocol=tcp
/ip firewall mangle add action=mark-routing chain=prerouting comment=MPTM-AGENT-SSH-RETURN connection-mark=MPTM-AGENT-SSH in-interface=ether2 new-routing-mark=main passthrough=no
/ip firewall mangle add action=mark-routing chain=prerouting comment=MPTM-AGENT-SSH-DIRECT-RETURN connection-nat-state=dstnat in-interface=ether2 new-routing-mark=main passthrough=no protocol=tcp src-address=192.168.176.108 src-port=22
/ip firewall mangle add action=mark-routing chain=output comment=MPTM-DNS-OUTPUT-ROUTE dst-address-list=MPTM-DNS-FOREIGN new-routing-mark=FOREIGN passthrough=no
/ip firewall mangle add action=accept chain=prerouting comment=MPTM-SPLIT-LOCAL dst-address-type=local in-interface=ether2 src-address=192.168.176.0/24
/ip firewall mangle add action=accept chain=prerouting comment=MPTM-SPLIT-LAN dst-address=192.168.176.0/24 in-interface=ether2 src-address=192.168.176.0/24
/ip firewall mangle add action=accept chain=prerouting comment=MPTM-SPLIT-HAPROXY dst-address=172.30.100.0/24 in-interface=ether2 src-address=192.168.176.0/24
/ip firewall mangle add action=mark-routing chain=prerouting comment=MPTM-SPLIT-FORCED dst-address-list=MPTM-FORCE-TUNNEL in-interface=ether2 new-routing-mark=FOREIGN passthrough=no src-address=192.168.176.0/24
/ip firewall mangle add action=mark-routing chain=prerouting comment=MPTM-SPLIT-DNS-FOREIGN dst-address-list=MPTM-DNS-FOREIGN in-interface=ether2 new-routing-mark=FOREIGN passthrough=no src-address=192.168.176.0/24
/ip firewall mangle add action=accept chain=prerouting comment=MPTM-SPLIT-DNS-IR dst-address-list=MPTM-DNS-IR in-interface=ether2 src-address=192.168.176.0/24
/ip firewall mangle add action=accept chain=prerouting comment=MPTM-SPLIT-MANUAL dst-address-list=MPTM-MANUAL-DIRECT in-interface=ether2 src-address=192.168.176.0/24
/ip firewall mangle add action=accept chain=prerouting comment=MPTM-SPLIT-DOMESTIC dst-address-list=MPTM-DIRECT-ALLOWED in-interface=ether2 src-address=192.168.176.0/24
/ip firewall mangle add action=mark-routing chain=prerouting comment=MPTM-SPLIT-DEFAULT in-interface=ether2 new-routing-mark=FOREIGN passthrough=no src-address=192.168.176.0/24
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-DNS-TUNNEL-SOURCE dst-address-list=MPTM-DNS-FOREIGN routing-mark=FOREIGN src-address-type=local to-addresses=192.168.176.254
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-SPLIT-NAT-DNS dst-address-list=MPTM-DNS-IR out-interface=ether1 src-address=192.168.176.0/24 to-addresses=192.0.2.10
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-SPLIT-NAT-MANUAL dst-address-list=MPTM-MANUAL-DIRECT out-interface=ether1 src-address=192.168.176.0/24 to-addresses=192.0.2.10
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-SPLIT-NAT-DOMESTIC dst-address-list=MPTM-DIRECT-ALLOWED out-interface=ether1 src-address=192.168.176.0/24 to-addresses=192.0.2.10
/ip firewall nat add action=dst-nat chain=dstnat comment=MPTM-AGENT-SSH dst-address=192.0.2.10 dst-port=FWD_PORT_A in-interface=ether1 protocol=tcp to-addresses=192.168.176.108 to-ports=22
/ip firewall nat add action=dst-nat chain=dstnat comment=MPTM-SERVER110-RDP dst-address=192.0.2.10 dst-port=FWD_PORT_C in-interface=ether1 protocol=tcp to-addresses=192.168.176.110 to-ports=3389
/ip firewall nat add action=accept chain=srcnat comment=MPTM-NO-INTERSITE-NAT routing-mark=FOREIGN src-address=192.168.176.0/24
/ip firewall nat add action=accept chain=srcnat comment=MPTM-IPSEC-GRE-NO-NAT dst-address=10.250.0.34 protocol=gre src-address=10.250.0.33
/ip firewall nat add action=masquerade chain=srcnat
/ip ipsec identity add peer=mptm-ipsec
/ip ipsec policy add dst-address=10.250.0.34/32 peer=mptm-ipsec proposal=mptm-ipsec src-address=10.250.0.33/32 tunnel=yes
/ip route add disabled=no dst-address=0.0.0.0/0 gateway=192.0.2.1 routing-table=main suppress-hw-offload=no
/ip route add blackhole comment=MPTM-FOREIGN-KILLSWITCH disabled=no distance=254 dst-address=0.0.0.0/0 routing-table=FOREIGN
/ip route add check-gateway=ping comment=MPTM-FOREIGN-SSTP disabled=no distance=10 dst-address=0.0.0.0/0 gateway=10.250.0.46@main routing-table=FOREIGN
/ip route add check-gateway=ping comment=MPTM-FOREIGN-L2TPV3-IP disabled=no distance=40 dst-address=0.0.0.0/0 gateway=10.250.0.54@main routing-table=FOREIGN
/ip route add check-gateway=ping comment=MPTM-FOREIGN-GRE disabled=no distance=30 dst-address=0.0.0.0/0 gateway=10.250.0.6@main routing-table=FOREIGN
/ip route add check-gateway=ping comment=MPTM-FOREIGN-IPSEC disabled=no distance=5 dst-address=0.0.0.0/0 gateway=10.250.0.62@main routing-table=FOREIGN
/ip route add blackhole comment=MPTM-TUNNEL-NET-KILLSWITCH distance=254 dst-address=10.250.0.0/24 routing-table=main
/ip route add blackhole comment=MPTM-PROBE-KILLSWITCH-GRE distance=254 dst-address=0.0.0.0/0 routing-table=MPTM-PROBE-GRE
/ip route add comment=MPTM-PROBE-DEFAULT-GRE distance=1 dst-address=0.0.0.0/0 gateway=10.250.0.6@main routing-table=MPTM-PROBE-GRE scope=30 target-scope=10
/ip route add blackhole comment=MPTM-PROBE-KILLSWITCH-IPSEC distance=254 dst-address=0.0.0.0/0 routing-table=MPTM-PROBE-IPSEC
/ip route add comment=MPTM-PROBE-DEFAULT-IPSEC distance=1 dst-address=0.0.0.0/0 gateway=10.250.0.62@main routing-table=MPTM-PROBE-IPSEC scope=30 target-scope=10
/ip route add blackhole comment=MPTM-PROBE-KILLSWITCH-L2TPV3-IP distance=254 dst-address=0.0.0.0/0 routing-table=MPTM-PROBE-L2TPV3-IP
/ip route add comment=MPTM-PROBE-DEFAULT-L2TPV3-IP distance=1 dst-address=0.0.0.0/0 gateway=10.250.0.54@main routing-table=MPTM-PROBE-L2TPV3-IP scope=30 target-scope=10
/ip route add blackhole comment=MPTM-PROBE-KILLSWITCH-SSTP distance=254 dst-address=0.0.0.0/0 routing-table=MPTM-PROBE-SSTP
/ip route add comment=MPTM-PROBE-DEFAULT-SSTP distance=1 dst-address=0.0.0.0/0 gateway=10.250.0.46@main routing-table=MPTM-PROBE-SSTP scope=30 target-scope=10
/ip route add blackhole comment=MPTM-HAPROXY-KILLSWITCH disabled=no distance=254 dst-address=172.30.100.0/24
/ip route add check-gateway=ping comment=MPTM-HAPROXY-RETURN-SSTP disabled=no distance=10 dst-address=172.30.100.0/24 gateway=10.250.0.46
/ip route add check-gateway=ping comment=MPTM-HAPROXY-RETURN-IPSEC disabled=no distance=5 dst-address=172.30.100.0/24 gateway=10.250.0.62
/ip route add check-gateway=ping comment=MPTM-HAPROXY-RETURN-L2TPV3-IP disabled=no distance=40 dst-address=172.30.100.0/24 gateway=10.250.0.54
/ip route add check-gateway=ping comment=MPTM-HAPROXY-RETURN-GRE disabled=no distance=30 dst-address=172.30.100.0/24 gateway=10.250.0.6
/ip route add comment=MPTM-IPSEC-ENDPOINT-ROUTE distance=1 dst-address=10.250.0.34/32 gateway=192.0.2.1 routing-table=main
/ip service set telnet disabled=yes
/ip service set ftp disabled=yes
/ip service set www disabled=yes
/ip service set api disabled=yes
/ip service set winbox port=WINBOX_PORT
/ip service set api-ssl disabled=yes
/ipv6 nd set [ find default=yes ] disabled=yes
/ppp secret add caller-id=198.51.100.20 name=mptm-un-v3-ip profile=mptm-l2tpv3-ip service=l2tp
/ppp secret add caller-id=198.51.100.20 name=mptm-un-sstp profile=mptm-sstp service=sstp
/routing rule add action=lookup-only-in-table comment=MPTM-PROBE-RULE-GRE dst-address=8.8.8.8/32 src-address=10.250.0.5/32 table=MPTM-PROBE-GRE
/routing rule add action=lookup-only-in-table comment=MPTM-PROBE-RULE-IPSEC dst-address=8.8.8.8/32 src-address=10.250.0.61/32 table=MPTM-PROBE-IPSEC
/routing rule add action=lookup-only-in-table comment=MPTM-PROBE-RULE-L2TPV3-IP dst-address=8.8.8.8/32 src-address=10.250.0.53/32 table=MPTM-PROBE-L2TPV3-IP
/routing rule add action=lookup-only-in-table comment=MPTM-PROBE-RULE-SSTP dst-address=8.8.8.8/32 src-address=10.250.0.45/32 table=MPTM-PROBE-SSTP
/routing rule add action=lookup-only-in-table comment=MPTM-DNS-DIRECT-217.218.127.127 disabled=no dst-address=217.218.127.127/32 table=main
/routing rule add action=lookup-only-in-table comment=MPTM-DNS-DIRECT-217.218.155.155 disabled=no dst-address=217.218.155.155/32 table=main
/routing rule add action=lookup-only-in-table comment=MPTM-DNS-TUNNEL-1.1.1.1 disabled=no dst-address=1.1.1.1/32 table=FOREIGN
/routing rule add action=lookup-only-in-table comment=MPTM-DNS-TUNNEL-1.0.0.1 disabled=no dst-address=1.0.0.1/32 table=FOREIGN
/system clock set time-zone-autodetect=no time-zone-name=Asia/Tehran
/system hardware set allow-x86-64=yes
/system identity set name=MPTM-IR
/system note set show-at-login=no
/system ntp client set enabled=yes
/system ntp client servers add address=ir.pool.ntp.org
/system scheduler add interval=6h name=MPTM-DB-Updater on-event=":if ([:len [/system script job find where script=\"MPTM-DB-Updater-V2\"]]=0) do={/system script run MPTM-DB-Updater-V2}" policy=ftp,read,write,test start-time=startup
/system scheduler add interval=10s name=MPTM-IPsec-Guard on-event="/system script run MPTM-IPsec-Guard" policy=read,write,test start-date=2026-12-26 start-time=00:05:24
/system scheduler add interval=6h name=MPTM-DB-Publisher on-event="/system script run MPTM-DB-Publisher" policy=ftp,read,write,test start-date=2026-12-26 start-time=01:20:00
/system script add dont-require-permissions=no name=MPTM-DB-Updater-V2 owner=ADMIN policy=ftp,read,write,test source=":if ([/system identity get name]!=\"MPTM-IR\") do={:error \"WRONG ROUTER\"}; :if ([:len [/system script job find where script=\"MPTM-DB-Updater-V2\"]]>1) do={:error \"BUSY\"}; :local target \"MPTM-DIRECT-ALLOWED\"; :local stage \"MPTM-IR-DB-STAGE\"; :local lkg \"MPTM-IR-DB-LKG\"; :local nextLkg \"MPTM-IR-DB-LKG-NEXT\"; \
    \n:if (([:len [/ip firewall address-list find where list=\$stage]]>0)||([:len [/ip firewall address-list find where list=\$nextLkg]]>0)) do={\
    \n  :log warning \"MPTM DB: recovering unfinished transaction\"\
    \n  :if ([:len [/ip firewall address-list find where list=\$stage]]>0) do={\
    \n    :foreach rid in=[/ip firewall address-list find where list=\$lkg] do={\
    \n      :local ad [/ip firewall address-list get \$rid address]\
    \n      :if ([:len [/ip firewall address-list find where list=\$target and address=\$ad]]=0) do={ /ip firewall address-list add list=\$target address=\$ad comment=MPTM-IR-DB-MANAGED }\
    \n    }\
    \n  }\
    \n  :if ([:len [/ip firewall address-list find where list=\$nextLkg]]>0) do={ /ip firewall address-list remove [find where list=\$lkg] }\
    \n  /ip firewall address-list remove [find where list=\$stage]\
    \n  /ip firewall address-list remove [find where list=\$nextLkg]\
    \n}\
    \n\
    \n:local oldids [/ip firewall address-list find where list=\$target]; :if ([:len \$oldids]<1000) do={:error \"ACTIVE DB INVALID\"}; :local parse do={ :local data \$1; :local arr [:toarray \"\"]; :local total 0; :local prev -1; :local pos 0; :while (\$pos<[:len \$data]) do={ :local e [:find \$data \"\\n\" \$pos]; :if ([:typeof \$e]=\"nil\") do={:set e [:len \$data]}; :local ln [:pick \$data \$pos \$e]; :set pos (\$e+1); :if (([:len \$ln]>0) && ([:pick \$ln ([:len \$ln]-1) [:len \$ln]]=\"\\r\")) do={:set ln [:pick \$ln 0 ([:len \$ln]-1)]}; :if (([:len \$ln]>0) && ([:pick \$ln 0 1]!=\"#\")) do={ :if ([:typeof [:find \$ln \"/\"]]=\"nil\") do={:error \"INVALID CIDR\"}; :local sl [:find \$ln \"/\"]; :local addr [:pick \$ln 0 \$sl]; :local pr [:tonum [:pick \$ln (\$sl+1) [:len \$ln]]]; :if ((\$pr<8)||(\$pr>32)) do={:error \"INVALID PREFIX\"}; :local num 0; :local k 0; :for j from=1 to=4 do={ :local q [:find \$addr \".\" \$k]; :if (\$j=4) do={:set q [:len \$addr]}; :if ([:typeof \$q]=\"nil\") do={:error \"INVALID IP\"}; :local oct [:tonum [:pick \$addr \$k \$q]]; :if (([:typeof \$oct]!=\"num\")||(\$oct<0)||(\$oct>255)) do={:error \"INVALID OCTET\"}; :set num (\$num*256+\$oct); :set k (\$q+1) }; :local bs 1; :if (\$pr<32) do={:for j from=(\$pr+1) to=32 do={:set bs (\$bs*2)}}; :local hi (\$num+\$bs-1); :if (((\$num % \$bs)!=0)||(\$num<=\$prev)) do={:error \"UNSORTED OR OVERLAP\"}; :local ipval [:toip \$addr]; :if (([:typeof \$ipval]!=\"ip\")||([:tostr \$ipval]!=\$addr)||([:tostr \$pr]!=[:pick \$ln (\$sl+1) [:len \$ln]])) do={:error \"INVALID CIDR\"}; :if ((\$ipval in 0.0.0.0/8)||(\$ipval in 10.0.0.0/8)||(\$ipval in 100.64.0.0/10)||(\$ipval in 127.0.0.0/8)||(\$ipval in 169.254.0.0/16)||(\$ipval in 172.16.0.0/12)||(\$ipval in 192.168.0.0/16)||(\$ipval in 224.0.0.0/3)) do={:error \"NONPUBLIC IP\"}; :set prev \$hi; :set total (\$total+\$bs); :set arr (\$arr,(\$num . \"|\" . \$hi . \"|\" . \$ln)) } }; :if ((\$total<9000000)||(\$total>13000000)) do={:error \"INVALID COVERAGE\"}; :return (\$total,\$arr) }; :local fa [/tool fetch url=\"https://raw.githubusercontent.com/ipverse/country-ip-blocks/master/country/ir/ipv4-aggregated.txt\" check-certificate=yes output=user as-value]; :local fb [/tool fetch url=\"https://raw.githubusercontent.com/aminvakil/ir-ip-list/refs/heads/main/ipv4.txt\" check-certificate=yes output=user as-value]; :if (((\$fa->\"status\")!=\"finished\")||((\$fb->\"status\")!=\"finished\")) do={:error \"FETCH FAILED\"}; :local a [\$parse (\$fa->\"data\")]; :local b [\$parse (\$fb->\"data\")]; :local ai 1; :local bi 1; :local result [:toarray \"\"]; :local cover 0; :while ((\$ai<[:len \$a])&&(\$bi<[:len \$b])) do={ :local x (\$a->\$ai); :local y (\$b->\$bi); :local x1 [:find \$x \"|\"]; :local x2 [:find \$x \"|\" (\$x1+1)]; :local y1 [:find \$y \"|\"]; :local y2 [:find \$y \"|\" (\$y1+1)]; :local loA [:tonum [:pick \$x 0 \$x1]]; :local hiA [:tonum [:pick \$x (\$x1+1) \$x2]]; :local loB [:tonum [:pick \$y 0 \$y1]]; :local hiB [:tonum [:pick \$y (\$y1+1) \$y2]]; :if ((\$loA<=\$hiB)&&(\$loB<=\$hiA)) do={ :if ((\$loA>=\$loB)&&(\$hiA<=\$hiB)) do={:set result (\$result,[:pick \$x (\$x2+1) [:len \$x]]); :set cover (\$cover+\$hiA-\$loA+1)} else={ :if ((\$loB>=\$loA)&&(\$hiB<=\$hiA)) do={:set result (\$result,[:pick \$y (\$y2+1) [:len \$y]]); :set cover (\$cover+\$hiB-\$loB+1)} else={:error \"INVALID INTERSECTION\"} } }; :if (\$hiA<=\$hiB) do={:set ai (\$ai+1)}; :if (\$hiB<=\$hiA) do={:set bi (\$bi+1)} }; :if ((\$cover*100<(\$a->0)*98)||(\$cover*100<(\$b->0)*98)) do={:error \"SOURCES DIVERGE\"}; :put (\"VALIDATED CIDRs=\" . [:len \$result] . \" IPv4=\" . \$cover); :local oldMap [:toarray \"\"]; :local newMap [:toarray \"\"]; :local oldTotal 0; :local norm do={ :local s [:tostr \$1]; :if ([:typeof [:find \$s \"/\"]]=\"nil\") do={:set s (\$s . \"/32\")}; :return \$s }; :foreach rid in=\$oldids do={ :local tag [/ip firewall address-list get \$rid comment]; :if ((\$tag!=\"MPTM-IR-BASE-20261224\")&&(\$tag!=\"MPTM-IR-DB-MANAGED\")) do={:error \"UNMANAGED ACTIVE ENTRY\"}; :local addr [\$norm [/ip firewall address-list get \$rid address]]; :set (\$oldMap->\$addr) true; :local sl [:find \$addr \"/\"]; :local pr [:tonum [:pick \$addr (\$sl+1) [:len \$addr]]]; :local bs 1; :if (\$pr<32) do={:for j from=(\$pr+1) to=32 do={:set bs (\$bs*2)}}; :set oldTotal (\$oldTotal+\$bs) }; :if ((\$cover*100<\$oldTotal*95)||(\$cover*100>\$oldTotal*105)) do={:error \"ABNORMAL COVERAGE CHANGE\"}; :local changed false; :if ([:len \$oldids]!=[:len \$result]) do={:set changed true}; :foreach net in=\$result do={ :set (\$newMap->\$net) true; :if ((\$oldMap->\$net)!=true) do={:set changed true} }; :if ((\$changed=true)||([:len [/ip firewall address-list find where list=\$lkg]]=0)) do={ :foreach rid in=\$oldids do={ /ip firewall address-list add list=\$nextLkg address=[/ip firewall address-list get \$rid address] comment=MPTM-IR-LKG }; :if ([:len [/ip firewall address-list find where list=\$nextLkg]]!=[:len \$oldids]) do={:error \"LKG COPY FAILED\"}; /ip firewall address-list remove [find where list=\$lkg]; /ip firewall address-list set [find where list=\$nextLkg] list=\$lkg; :if ([:len [/ip firewall address-list find where list=\$lkg]]!=[:len \$oldids]) do={:error \"LKG VERIFY FAILED\"} }; :if (\$changed=false) do={:log info \"MPTM DB: unchanged; LKG verified\"; :put \"DB UNCHANGED - PASS\"} else={ :foreach net in=\$result do={ /ip firewall address-list add list=\$stage address=\$net comment=MPTM-IR-DB-MANAGED }; :if ([:len [/ip firewall address-list find where list=\$stage]]!=[:len \$result]) do={:error \"STAGE FAILED\"}; :foreach rid in=\$oldids do={ :local addr [\$norm [/ip firewall address-list get \$rid address]]; :if ((\$newMap->\$addr)!=true) do={/ip firewall address-list remove \$rid} }; :foreach net in=\$result do={ :if ((\$oldMap->\$net)!=true) do={/ip firewall address-list add list=\$target address=\$net comment=MPTM-IR-DB-MANAGED} }; :local now [/ip firewall address-list find where list=\$target]; :if ([:len \$now]!=[:len \$result]) do={:error \"COMMIT COUNT FAILED\"}; :foreach rid in=\$now do={ :local addr [\$norm [/ip firewall address-list get \$rid address]]; :if ((\$newMap->\$addr)!=true) do={:error \"COMMIT CONTENT FAILED\"} }; /ip firewall address-list remove [find where list=\$stage]; :log info (\"MPTM DB updated: \" . [:len \$now] . \" CIDRs\"); :put (\"DB UPDATED - PASS: \" . [:len \$now]) }; :put (\"ACTIVE=\" . [:len [/ip firewall address-list find where list=\$target]] . \" LKG=\" . [:len [/ip firewall address-list find where list=\$lkg]])"
/system script add dont-require-permissions=no name=MPTM-IPsec-Guard owner=ADMIN policy=read,write,test source="# Falls back to SSTP on loss; returns to IPsec after 5 minutes without trouble.\
    \n# State is kept in timed address-list entries: globals do not survive between scheduler runs.\
    \n:if ([/system resource get uptime] > 2m) do={\
    \n  :local d [/ip route get [find where comment=\"MPTM-FOREIGN-IPSEC\"] distance]\
    \n  :if ((\$d = 5) || (\$d = 15)) do={\
    \n    :local a [/ping 10.250.0.62 count=10 interval=500ms]\
    \n    :local b [/ping 8.8.8.8 src-address=10.250.0.61 count=10 interval=500ms]\
    \n    :local healthy ((\$a >= 9) && (\$b >= 9))\
    \n    :if ((\$d = 5) || (!\$healthy)) do={\
    \n      /ip firewall address-list remove [find where list=\"MPTM-GUARD-ARMED\" or list=\"MPTM-GUARD-WAIT\"]\
    \n    }\
    \n    :if ((\$d = 5) && ((\$a < 7) || (\$b < 7))) do={\
    \n      /ip route set [find where comment=\"MPTM-FOREIGN-IPSEC\" or comment=\"MPTM-HAPROXY-RETURN-IPSEC\"] distance=15\
    \n      :log error (\"MPTM-IPSEC-GUARD reverted to SSTP peer=\" . \$a . \"/10 internet=\" . \$b . \"/10\")\
    \n    }\
    \n    :if ((\$d = 15) && \$healthy) do={\
    \n      :if ([:len [/ip firewall address-list find where list=\"MPTM-GUARD-ARMED\"]] = 0) do={\
    \n        /ip firewall address-list add list=MPTM-GUARD-ARMED address=127.0.0.2 timeout=30m\
    \n        /ip firewall address-list add list=MPTM-GUARD-WAIT address=127.0.0.2 timeout=5m\
    \n      } else={\
    \n        :if ([:len [/ip firewall address-list find where list=\"MPTM-GUARD-WAIT\"]] = 0) do={\
    \n          /ip route set [find where comment=\"MPTM-FOREIGN-IPSEC\" or comment=\"MPTM-HAPROXY-RETURN-IPSEC\"] distance=5\
    \n          /ip firewall address-list remove [find where list=\"MPTM-GUARD-ARMED\"]\
    \n          :log warning \"MPTM-IPSEC-GUARD returned to IPsec after 5m healthy\"\
    \n        }\
    \n      }\
    \n    }\
    \n  }\
    \n}\
    \n"
/system script add dont-require-permissions=no name=MPTM-DB-Updater-V2-PreRecovery owner=ADMIN policy=ftp,read,write,test source=":if ([/system identity get name]!=\"MPTM-IR\") do={:error \"WRONG ROUTER\"}; :if ([:len [/system script job find where script=\"MPTM-DB-Updater-V2\"]]>1) do={:error \"BUSY\"}; :local target \"MPTM-DIRECT-ALLOWED\"; :local stage \"MPTM-IR-DB-STAGE\"; :local lkg \"MPTM-IR-DB-LKG\"; :local nextLkg \"MPTM-IR-DB-LKG-NEXT\"; :if (([:len [/ip firewall address-list find where list=\$stage]]>0)||([:len [/ip firewall address-list find where list=\$nextLkg]]>0)) do={:error \"UNFINISHED TRANSACTION\"}; :local oldids [/ip firewall address-list find where list=\$target]; :if ([:len \$oldids]<1000) do={:error \"ACTIVE DB INVALID\"}; :local parse do={ :local data \$1; :local arr [:toarray \"\"]; :local total 0; :local prev -1; :local pos 0; :while (\$pos<[:len \$data]) do={ :local e [:find \$data \"\\n\" \$pos]; :if ([:typeof \$e]=\"nil\") do={:set e [:len \$data]}; :local ln [:pick \$data \$pos \$e]; :set pos (\$e+1); :if (([:len \$ln]>0) && ([:pick \$ln ([:len \$ln]-1) [:len \$ln]]=\"\\r\")) do={:set ln [:pick \$ln 0 ([:len \$ln]-1)]}; :if (([:len \$ln]>0) && ([:pick \$ln 0 1]!=\"#\")) do={ :if ([:typeof [:find \$ln \"/\"]]=\"nil\") do={:error \"INVALID CIDR\"}; :local sl [:find \$ln \"/\"]; :local addr [:pick \$ln 0 \$sl]; :local pr [:tonum [:pick \$ln (\$sl+1) [:len \$ln]]]; :if ((\$pr<8)||(\$pr>32)) do={:error \"INVALID PREFIX\"}; :local num 0; :local k 0; :for j from=1 to=4 do={ :local q [:find \$addr \".\" \$k]; :if (\$j=4) do={:set q [:len \$addr]}; :if ([:typeof \$q]=\"nil\") do={:error \"INVALID IP\"}; :local oct [:tonum [:pick \$addr \$k \$q]]; :if (([:typeof \$oct]!=\"num\")||(\$oct<0)||(\$oct>255)) do={:error \"INVALID OCTET\"}; :set num (\$num*256+\$oct); :set k (\$q+1) }; :local bs 1; :if (\$pr<32) do={:for j from=(\$pr+1) to=32 do={:set bs (\$bs*2)}}; :local hi (\$num+\$bs-1); :if (((\$num % \$bs)!=0)||(\$num<=\$prev)) do={:error \"UNSORTED OR OVERLAP\"}; :local ipval [:toip \$addr]; :if (([:typeof \$ipval]!=\"ip\")||([:tostr \$ipval]!=\$addr)||([:tostr \$pr]!=[:pick \$ln (\$sl+1) [:len \$ln]])) do={:error \"INVALID CIDR\"}; :if ((\$ipval in 0.0.0.0/8)||(\$ipval in 10.0.0.0/8)||(\$ipval in 100.64.0.0/10)||(\$ipval in 127.0.0.0/8)||(\$ipval in 169.254.0.0/16)||(\$ipval in 172.16.0.0/12)||(\$ipval in 192.168.0.0/16)||(\$ipval in 224.0.0.0/3)) do={:error \"NONPUBLIC IP\"}; :set prev \$hi; :set total (\$total+\$bs); :set arr (\$arr,(\$num . \"|\" . \$hi . \"|\" . \$ln)) } }; :if ((\$total<9000000)||(\$total>13000000)) do={:error \"INVALID COVERAGE\"}; :return (\$total,\$arr) }; :local fa [/tool fetch url=\"https://raw.githubusercontent.com/ipverse/country-ip-blocks/master/country/ir/ipv4-aggregated.txt\" check-certificate=yes output=user as-value]; :local fb [/tool fetch url=\"https://raw.githubusercontent.com/aminvakil/ir-ip-list/refs/heads/main/ipv4.txt\" check-certificate=yes output=user as-value]; :if (((\$fa->\"status\")!=\"finished\")||((\$fb->\"status\")!=\"finished\")) do={:error \"FETCH FAILED\"}; :local a [\$parse (\$fa->\"data\")]; :local b [\$parse (\$fb->\"data\")]; :local ai 1; :local bi 1; :local result [:toarray \"\"]; :local cover 0; :while ((\$ai<[:len \$a])&&(\$bi<[:len \$b])) do={ :local x (\$a->\$ai); :local y (\$b->\$bi); :local x1 [:find \$x \"|\"]; :local x2 [:find \$x \"|\" (\$x1+1)]; :local y1 [:find \$y \"|\"]; :local y2 [:find \$y \"|\" (\$y1+1)]; :local loA [:tonum [:pick \$x 0 \$x1]]; :local hiA [:tonum [:pick \$x (\$x1+1) \$x2]]; :local loB [:tonum [:pick \$y 0 \$y1]]; :local hiB [:tonum [:pick \$y (\$y1+1) \$y2]]; :if ((\$loA<=\$hiB)&&(\$loB<=\$hiA)) do={ :if ((\$loA>=\$loB)&&(\$hiA<=\$hiB)) do={:set result (\$result,[:pick \$x (\$x2+1) [:len \$x]]); :set cover (\$cover+\$hiA-\$loA+1)} else={ :if ((\$loB>=\$loA)&&(\$hiB<=\$hiA)) do={:set result (\$result,[:pick \$y (\$y2+1) [:len \$y]]); :set cover (\$cover+\$hiB-\$loB+1)} else={:error \"INVALID INTERSECTION\"} } }; :if (\$hiA<=\$hiB) do={:set ai (\$ai+1)}; :if (\$hiB<=\$hiA) do={:set bi (\$bi+1)} }; :if ((\$cover*100<(\$a->0)*98)||(\$cover*100<(\$b->0)*98)) do={:error \"SOURCES DIVERGE\"}; :put (\"VALIDATED CIDRs=\" . [:len \$result] . \" IPv4=\" . \$cover); :local oldMap [:toarray \"\"]; :local newMap [:toarray \"\"]; :local oldTotal 0; :local norm do={ :local s [:tostr \$1]; :if ([:typeof [:find \$s \"/\"]]=\"nil\") do={:set s (\$s . \"/32\")}; :return \$s }; :foreach rid in=\$oldids do={ :local tag [/ip firewall address-list get \$rid comment]; :if ((\$tag!=\"MPTM-IR-BASE-20261224\")&&(\$tag!=\"MPTM-IR-DB-MANAGED\")) do={:error \"UNMANAGED ACTIVE ENTRY\"}; :local addr [\$norm [/ip firewall address-list get \$rid address]]; :set (\$oldMap->\$addr) true; :local sl [:find \$addr \"/\"]; :local pr [:tonum [:pick \$addr (\$sl+1) [:len \$addr]]]; :local bs 1; :if (\$pr<32) do={:for j from=(\$pr+1) to=32 do={:set bs (\$bs*2)}}; :set oldTotal (\$oldTotal+\$bs) }; :if ((\$cover*100<\$oldTotal*95)||(\$cover*100>\$oldTotal*105)) do={:error \"ABNORMAL COVERAGE CHANGE\"}; :local changed false; :if ([:len \$oldids]!=[:len \$result]) do={:set changed true}; :foreach net in=\$result do={ :set (\$newMap->\$net) true; :if ((\$oldMap->\$net)!=true) do={:set changed true} }; :if ((\$changed=true)||([:len [/ip firewall address-list find where list=\$lkg]]=0)) do={ :foreach rid in=\$oldids do={ /ip firewall address-list add list=\$nextLkg address=[/ip firewall address-list get \$rid address] comment=MPTM-IR-LKG }; :if ([:len [/ip firewall address-list find where list=\$nextLkg]]!=[:len \$oldids]) do={:error \"LKG COPY FAILED\"}; /ip firewall address-list remove [find where list=\$lkg]; /ip firewall address-list set [find where list=\$nextLkg] list=\$lkg; :if ([:len [/ip firewall address-list find where list=\$lkg]]!=[:len \$oldids]) do={:error \"LKG VERIFY FAILED\"} }; :if (\$changed=false) do={:log info \"MPTM DB: unchanged; LKG verified\"; :put \"DB UNCHANGED - PASS\"} else={ :foreach net in=\$result do={ /ip firewall address-list add list=\$stage address=\$net comment=MPTM-IR-DB-MANAGED }; :if ([:len [/ip firewall address-list find where list=\$stage]]!=[:len \$result]) do={:error \"STAGE FAILED\"}; :foreach rid in=\$oldids do={ :local addr [\$norm [/ip firewall address-list get \$rid address]]; :if ((\$newMap->\$addr)!=true) do={/ip firewall address-list remove \$rid} }; :foreach net in=\$result do={ :if ((\$oldMap->\$net)!=true) do={/ip firewall address-list add list=\$target address=\$net comment=MPTM-IR-DB-MANAGED} }; :local now [/ip firewall address-list find where list=\$target]; :if ([:len \$now]!=[:len \$result]) do={:error \"COMMIT COUNT FAILED\"}; :foreach rid in=\$now do={ :local addr [\$norm [/ip firewall address-list get \$rid address]]; :if ((\$newMap->\$addr)!=true) do={:error \"COMMIT CONTENT FAILED\"} }; /ip firewall address-list remove [find where list=\$stage]; :log info (\"MPTM DB updated: \" . [:len \$now] . \" CIDRs\"); :put (\"DB UPDATED - PASS: \" . [:len \$now]) }; :put (\"ACTIVE=\" . [:len [/ip firewall address-list find where list=\$target]] . \" LKG=\" . [:len [/ip firewall address-list find where list=\$lkg]])"
/system script add dont-require-permissions=no name=MPTM-DB-Publisher owner=ADMIN policy=ftp,read,write,test source="\
    \n:if ([/system identity get name]!=\"MPTM-IR\") do={:error \"WRONG ROUTER\"}\
    \n:local api \"https://api.github.com/repos/Majid-Mahzarnia/MPTM-Database\"\
    \n:local ids [/ip firewall address-list find where list=\"MPTM-DIRECT-ALLOWED\"]\
    \n:if ([:len \$ids]<1000) do={:error \"ACTIVE DB INVALID\"}\
    \n:local m [:toarray \"\"]\
    \n:foreach i in=\$ids do={\
    \n  :local s [:tostr [/ip firewall address-list get \$i address]]\
    \n  :if ([:typeof [:find \$s \"/\"]]=\"nil\") do={:set s (\$s . \"/32\")}\
    \n  :local ip [:pick \$s 0 [:find \$s \"/\"]]\
    \n  :local num 0\
    \n  :local k 0\
    \n  :for j from=1 to=4 do={\
    \n    :local q [:find \$ip \".\" (\$k-1)]\
    \n    :if (\$j=4) do={:set q [:len \$ip]}\
    \n    :set num (\$num*256+[:tonum [:pick \$ip \$k \$q]])\
    \n    :set k (\$q+1)\
    \n  }\
    \n  :set (\$m->(\"k\" . (10000000000+\$num))) \$s\
    \n}\
    \n:local body \"\"\
    \n:foreach v in=\$m do={:set body (\$body . \$v . \"\\n\")}\
    \n:local remote ([/tool fetch url=\"https://raw.githubusercontent.com/Majid-Mahzarnia/MPTM-Database/main/iran-db.txt\" check-certificate=yes output=user as-value]->\"data\")\
    \n:if (\$remote=\$body) do={\
    \n  :put \"PUBLISH: unchanged\"\
    \n} else={\
    \n  :local hdr (\"Authorization: Bearer \" . [\$tk] . \",User-Agent: MPTM-router,Content-Type: application/json\")\
    \n  :local tree ([/tool fetch url=(\$api . \"/git/trees/main\") http-header-field=\$hdr check-certificate=yes output=user as-value]->\"data\")\
    \n  :local p [:find \$tree \"\\\"iran-db.txt\\\"\"]\
    \n  :if ([:typeof \$p]!=\"num\") do={:error \"FILE NOT FOUND\"}\
    \n  :local h [:find \$tree \"\\\"sha\\\":\" \$p]\
    \n  :local b (\$h+7)\
    \n  :local sha [:pick \$tree \$b (\$b+40)]\
    \n  :local json (\"{\\\"message\\\":\\\"data: update from MPTM-IR\\\",\\\"branch\\\":\\\"main\\\",\\\"sha\\\":\\\"\" . \$sha . \"\\\",\\\"content\\\":\\\"\" . [:convert \$body to=base64] . \"\\\"}\")\
    \n  /tool fetch url=(\$api . \"/contents/iran-db.txt\") http-method=put http-header-field=\$hdr http-data=\$json check-certificate=yes output=none\
    \n  :log info \"MPTM DB published to GitHub\"\
    \n  :put \"PUBLISH: updated\"\
    \n}\
    \n"
/tool bandwidth-server set enabled=no
/tool mac-server set allowed-interface-list=MPTM-MGMT-LAN
/tool mac-server mac-winbox set allowed-interface-list=MPTM-MGMT-LAN
/tool netwatch add disabled=no host=10.250.0.46 interval=5s name=MPTM-HEALTH-SSTP packet-count=5 packet-interval=200ms src-address=10.250.0.45 start-delay=0ms startup-delay=10s thr-avg=250ms thr-jitter=500ms thr-loss-percent=20% thr-max=1s thr-stdev=500ms timeout=2s type=icmp
/tool netwatch add disabled=no host=10.250.0.54 interval=5s name=MPTM-HEALTH-L2TPV3-IP packet-count=5 packet-interval=200ms src-address=10.250.0.53 start-delay=0ms startup-delay=10s thr-avg=250ms thr-jitter=500ms thr-loss-percent=20% thr-max=1s thr-stdev=500ms timeout=2s type=icmp
/tool netwatch add disabled=no host=10.250.0.6 interval=5s name=MPTM-HEALTH-GRE packet-count=5 packet-interval=200ms src-address=10.250.0.5 start-delay=0ms startup-delay=10s thr-avg=250ms thr-jitter=500ms thr-loss-percent=20% thr-max=1s thr-stdev=500ms timeout=2s type=icmp
/tool netwatch add disabled=no host=8.8.8.8 interval=5s name=MPTM-INTERNET-ACTIVE packet-count=5 packet-interval=200ms src-address=192.168.176.254 start-delay=0ms startup-delay=10s thr-avg=300ms thr-jitter=500ms thr-loss-percent=20% thr-max=1s thr-stdev=500ms timeout=2s type=icmp
/tool netwatch add disabled=no host=10.250.0.62 interval=5s name=MPTM-HEALTH-IPSEC packet-count=5 packet-interval=200ms src-address=10.250.0.61 start-delay=0ms startup-delay=10s thr-avg=250ms thr-jitter=500ms thr-loss-percent=20% thr-max=1s thr-stdev=500ms timeout=2s type=icmp
/tool netwatch add disabled=no host=8.8.8.8 interval=15s name=MPTM-INTERNET-GRE packet-count=3 packet-interval=200ms src-address=10.250.0.5 start-delay=0ms startup-delay=15s thr-avg=300ms thr-jitter=500ms thr-loss-percent=34% thr-max=1s thr-stdev=500ms timeout=2s type=icmp
/tool netwatch add disabled=no host=8.8.8.8 interval=15s name=MPTM-INTERNET-IPSEC packet-count=3 packet-interval=200ms src-address=10.250.0.61 start-delay=0ms startup-delay=15s thr-avg=300ms thr-jitter=500ms thr-loss-percent=34% thr-max=1s thr-stdev=500ms timeout=2s type=icmp
/tool netwatch add disabled=no host=8.8.8.8 interval=15s name=MPTM-INTERNET-L2TPV3-IP packet-count=3 packet-interval=200ms src-address=10.250.0.53 start-delay=0ms startup-delay=15s thr-avg=300ms thr-jitter=500ms thr-loss-percent=34% thr-max=1s thr-stdev=500ms timeout=2s type=icmp
/tool netwatch add disabled=no host=8.8.8.8 interval=15s name=MPTM-INTERNET-SSTP packet-count=3 packet-interval=200ms src-address=10.250.0.45 start-delay=0ms startup-delay=15s thr-avg=300ms thr-jitter=500ms thr-loss-percent=34% thr-max=1s thr-stdev=500ms timeout=2s type=icmp
# 2027-01-01: OpenVPN for users (documentation addresses)
/certificate add name=ovpn-ca common-name=OVPN-CA key-size=2048 days-valid=3650 key-usage=key-cert-sign,crl-sign
/certificate sign ovpn-ca
/certificate add name=ovpn-server common-name=192.0.2.10 subject-alt-name="IP:192.0.2.10" key-size=2048 days-valid=3650 key-usage=digital-signature,key-encipherment,tls-server
/certificate sign ovpn-server ca=ovpn-ca
:delay 3s
/ip pool add name=ovpn-pool ranges=10.251.0.10-10.251.0.250
/ppp profile add name=ovpn-users local-address=10.251.0.1 remote-address=ovpn-pool dns-server=10.251.0.1 rate-limit=1M/1M only-one=yes change-tcp-mss=yes use-ipv6=no comment=OVPN
# Users may ask the router for names, and nothing else; no access to private networks.
/ip firewall filter add chain=input action=accept protocol=udp src-address=10.251.0.0/24 dst-port=53 comment=OVPN-DNS-UDP place-before=[find comment="MPTM-DNS-LIVE-INPUT-UDP"]
/ip firewall filter add chain=input action=accept protocol=tcp src-address=10.251.0.0/24 dst-port=53 comment=OVPN-DNS-TCP place-before=[find comment="MPTM-DNS-LIVE-INPUT-UDP"]
/ip firewall filter add chain=input action=drop protocol=!icmp src-address=10.251.0.0/24 comment=OVPN-NO-ROUTER place-before=[find comment="MPTM-DNS-LIVE-INPUT-UDP"]
/ip firewall address-list add list=OVPN-PRIVATE address=10.0.0.0/8 comment=OVPN
/ip firewall address-list add list=OVPN-PRIVATE address=172.16.0.0/12 comment=OVPN
/ip firewall address-list add list=OVPN-PRIVATE address=192.168.0.0/16 comment=OVPN
/ip firewall filter add chain=forward action=drop src-address=10.251.0.0/24 dst-address-list=OVPN-PRIVATE comment=OVPN-NO-LAN place-before=[:pick [find chain=forward dynamic=no] 0]
/ip firewall mangle add chain=prerouting action=accept src-address=10.251.0.0/24 dst-address-type=local comment=OVPN-SPLIT-LOCAL
/ip firewall mangle add chain=prerouting action=accept src-address=10.251.0.0/24 dst-address-list=OVPN-PRIVATE comment=OVPN-SPLIT-PRIVATE
/ip firewall mangle add chain=prerouting action=mark-routing new-routing-mark=FOREIGN passthrough=no src-address=10.251.0.0/24 dst-address-list=MPTM-FORCE-TUNNEL comment=OVPN-SPLIT-FORCED
/ip firewall mangle add chain=prerouting action=accept src-address=10.251.0.0/24 dst-address-list=MPTM-MANUAL-DIRECT comment=OVPN-SPLIT-MANUAL
/ip firewall mangle add chain=prerouting action=accept src-address=10.251.0.0/24 dst-address-list=MPTM-DIRECT-ALLOWED comment=OVPN-SPLIT-DOMESTIC
/ip firewall mangle add chain=prerouting action=mark-routing new-routing-mark=FOREIGN passthrough=no src-address=10.251.0.0/24 comment=OVPN-SPLIT-DEFAULT
# The foreign router only knows the LAN, so tunnel traffic leaves with the router's LAN address.
/ip firewall nat add chain=srcnat action=src-nat to-addresses=192.168.176.254 src-address=10.251.0.0/24 routing-mark=FOREIGN comment=OVPN-NAT-FOREIGN place-before=[:pick [find chain=srcnat action=masquerade] 0]
/interface ovpn-server server set enabled=yes protocol=udp port=1194 mode=ip netmask=24 certificate=ovpn-server auth=sha256 cipher=aes256-gcm tls-version=only-1.2 require-client-certificate=no default-profile=ovpn-users
/certificate export-certificate ovpn-ca file-name=ovpn-ca
