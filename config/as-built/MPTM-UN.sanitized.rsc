# MPTM-UN as-built reference, 2026-12-26. SANITIZED: do not import as-is.
# Public addresses are documentation ranges; ports and large address lists are omitted or replaced.
# omitted address list MGMT-TRUSTED: 34 entries
/container mounts add dst=/usr/local/etc/haproxy name=MPTM-HAPROXY-CONFIG src=/haproxy-config
/disk set sata1 type=hardware
/disk set sata2 type=hardware
/disk set slot1 type=hardware
/interface bridge add name=mptm-haproxy-bridge protocol-mode=none
/interface bridge add name=mptm-ipsec-loopback protocol-mode=none
/interface ethernet set [ find default-name=ether1 ] disable-running-check=no
/interface ovpn-client add auth=sha256 cipher=aes128-cbc connect-to=192.0.2.10 disabled=yes mac-address=00:00:00:00:00:00 max-mtu=1450 name=mptm-ovpn-tcp password=REDACTED port=8443 route-nopull=yes tls-version=only-1.2 use-peer-dns=no user=mptm-un-ovpn-tcp verify-server-certificate=yes
/interface ovpn-client add auth=sha256 cipher=aes128-cbc connect-to=192.0.2.10 disabled=yes mac-address=00:00:00:00:00:00 max-mtu=1450 name=mptm-ovpn-udp password=REDACTED port=443 protocol=udp tls-version=only-1.2 user=mptm-un-ovpn-udp verify-server-certificate=yes
/interface sstp-client add authentication=mschap2 connect-to=192.0.2.10 disabled=no keepalive-timeout=5 max-mru=1450 max-mtu=1450 name=mptm-sstp password=REDACTED pfs=yes tls-version=only-1.2 user=mptm-un-sstp verify-server-certificate=yes
/interface gre add keepalive=1s,3 local-address=198.51.100.20 mtu=1476 name=mptm-gre remote-address=192.0.2.10
/interface gre add allow-fast-path=no keepalive=1s,3 local-address=10.250.0.34 mtu=1420 name=mptm-ipsec-gre remote-address=10.250.0.33
/interface veth add address=172.30.100.2/24 gateway=172.30.100.1 gateway6="" name=mptm-haproxy-veth
/ip ipsec profile add dh-group=modp2048 dpd-interval=10s dpd-maximum-failures=3 enc-algorithm=aes-128 hash-algorithm=sha256 lifetime=8h name=mptm-ipsec
/ip ipsec peer add address=192.0.2.10/32 exchange-mode=ike2 local-address=198.51.100.20 name=mptm-ipsec profile=mptm-ipsec
/ip ipsec proposal add auth-algorithms="" enc-algorithms=aes-128-gcm name=mptm-ipsec pfs-group=modp2048
/interface vxlan add disabled=yes local-address=198.51.100.20 mac-address=00:00:00:00:00:00 mtu=1450 name=mptm-vxlan port=4789 vni=104 vrf=main vteps-ip-version=ipv4
/port set 0 name=serial0
/port set 1 name=serial1
/interface l2tp-client add allow=mschap2 connect-to=192.0.2.10 keepalive-timeout=30 name=mptm-l2tpv2 password=REDACTED profile=default user=mptm-un
/interface l2tp-client add allow=mschap2 connect-to=192.0.2.10 keepalive-timeout=30 l2tp-proto-version=l2tpv3-udp l2tpv3-circuit-id=MPTM-V3 name=mptm-l2tpv3 password=REDACTED profile=default user=mptm-un-v3
/interface l2tp-client add allow=mschap2 connect-to=192.0.2.10 disabled=no keepalive-timeout=30 l2tp-proto-version=l2tpv3-ip l2tpv3-circuit-id=MPTM-V3 name=mptm-l2tpv3-ip password=REDACTED profile=default user=mptm-un-v3-ip
/container add hostname=haproxy interface=mptm-haproxy-veth logging=yes mounts=MPTM-HAPROXY-CONFIG root-dir=containers/haproxy start-on-boot=yes workdir=/var/lib/haproxy
/container config set registry-url=https://registry-1.docker.io tmpdir=mptm-container-tmp
/interface bridge port add bridge=mptm-haproxy-bridge interface=mptm-haproxy-veth
/ip neighbor discovery-settings set discover-interface-list=none
/ipv6 settings set accept-redirects=no accept-router-advertisements=no disable-ipv6=yes forward=no
/interface vxlan vteps add interface=mptm-vxlan port=4789 remote-ip=192.0.2.10
/ip address add address=192.168.88.5/24 comment="default configuration" interface=*1 network=192.168.88.0
/ip address add address=198.51.100.20/27 interface=ether1 network=198.51.100.0
/ip address add address=10.250.0.6/30 comment=MPTM-GRE interface=mptm-gre network=10.250.0.4
/ip address add address=10.250.0.14/30 comment=MPTM-VXLAN interface=mptm-vxlan network=10.250.0.12
/ip address add address=10.250.0.34 comment=MPTM-IPSEC interface=mptm-ipsec-loopback network=10.250.0.34
/ip address add address=10.250.0.62/30 comment=MPTM-IPSEC-GRE interface=mptm-ipsec-gre network=10.250.0.60
/ip address add address=172.30.100.1/24 comment=MPTM-HAPROXY-GATEWAY interface=mptm-haproxy-bridge network=172.30.100.0
/ip dns set servers=1.1.1.1
/ip firewall address-list add address=10.250.0.45 comment=MPTM-INITIAL-SSTP disabled=yes list=MPTM-SELECTED-PEER
/ip firewall filter add action=drop chain=output comment=MPTM-IPSEC-GRE-NO-LEAK dst-address=10.250.0.33 ipsec-policy=out,none protocol=gre src-address=10.250.0.34
/ip firewall filter add action=drop chain=input comment=MPTM-IPSEC-GRE-IN-PROTECT dst-address=10.250.0.34 ipsec-policy=in,none protocol=gre src-address=10.250.0.33
/ip firewall filter add action=drop chain=input comment=MGMT-ACL-DROP connection-state=new dst-port=22,WINBOX_PORT protocol=tcp src-address-list=!MGMT-TRUSTED
/ip firewall filter add action=drop chain=output comment=C2-BLOCK dst-address=2.26.145.136 log=yes log-prefix=C2-BLOCK
/ip firewall filter add action=drop chain=forward comment=C2-BLOCK dst-address=2.26.145.136 log=yes log-prefix=C2-BLOCK
/ip firewall filter add action=drop chain=input comment=C2-BLOCK log=yes log-prefix=C2-BLOCK src-address=2.26.145.136
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-FOREIGN-EGRESS out-interface=ether1 src-address=192.168.176.0/24 to-addresses=198.51.100.20
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-PROBE-NAT-GRE dst-address=8.8.8.8 out-interface=ether1 protocol=icmp src-address=10.250.0.5 to-addresses=198.51.100.20
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-PROBE-NAT-IPSEC dst-address=8.8.8.8 out-interface=ether1 protocol=icmp src-address=10.250.0.61 to-addresses=198.51.100.20
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-PROBE-NAT-L2TPV2 dst-address=8.8.8.8 out-interface=ether1 protocol=icmp src-address=10.250.0.21 to-addresses=198.51.100.20
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-PROBE-NAT-L2TPV3-IP dst-address=8.8.8.8 out-interface=ether1 protocol=icmp src-address=10.250.0.53 to-addresses=198.51.100.20
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-PROBE-NAT-L2TPV3-UDP dst-address=8.8.8.8 out-interface=ether1 protocol=icmp src-address=10.250.0.25 to-addresses=198.51.100.20
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-PROBE-NAT-SSTP dst-address=8.8.8.8 out-interface=ether1 protocol=icmp src-address=10.250.0.45 to-addresses=198.51.100.20
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-PROBE-NAT-VXLAN dst-address=8.8.8.8 out-interface=ether1 protocol=icmp src-address=10.250.0.13 to-addresses=198.51.100.20
/ip firewall nat add action=dst-nat chain=dstnat comment=MPTM-HAPROXY-HTTPS dst-address=198.51.100.20 dst-port=443 in-interface=ether1 protocol=tcp to-addresses=172.30.100.2 to-ports=8443
/ip ipsec identity add peer=mptm-ipsec secret=REDACTED
/ip ipsec policy add dst-address=10.250.0.33/32 peer=mptm-ipsec proposal=mptm-ipsec src-address=10.250.0.34/32 tunnel=yes
/ip route add gateway=198.51.100.1
/ip route add check-gateway=ping comment=MPTM-RETURN-SSTP disabled=no distance=10 dst-address=192.168.176.0/24 gateway=10.250.0.45
/ip route add blackhole comment=MPTM-RETURN-KILLSWITCH disabled=no distance=254 dst-address=192.168.176.0/24
/ip route add check-gateway=ping comment=MPTM-RETURN-L2TPV3-IP disabled=no distance=40 dst-address=192.168.176.0/24 gateway=10.250.0.53
/ip route add check-gateway=ping comment=MPTM-RETURN-GRE disabled=no distance=30 dst-address=192.168.176.0/24 gateway=10.250.0.5
/ip route add check-gateway=ping comment=MPTM-RETURN-L2TPV2 disabled=yes distance=40 dst-address=192.168.176.0/24 gateway=10.250.0.21
/ip route add check-gateway=ping comment=MPTM-RETURN-L2TPV3-UDP disabled=yes distance=50 dst-address=192.168.176.0/24 gateway=10.250.0.25
/ip route add check-gateway=ping comment=MPTM-RETURN-VXLAN disabled=yes distance=60 dst-address=192.168.176.0/24 gateway=10.250.0.13
/ip route add check-gateway=ping comment=MPTM-RETURN-IPSEC disabled=no distance=5 dst-address=192.168.176.0/24 gateway=10.250.0.61
/ip route add blackhole comment=MPTM-TUNNEL-NET-KILLSWITCH distance=254 dst-address=10.250.0.0/24 routing-table=main
/ip route add comment=MPTM-IPSEC-ENDPOINT-ROUTE distance=1 dst-address=10.250.0.33/32 gateway=198.51.100.1 routing-table=main
/ip service set telnet disabled=yes
/ip service set ftp disabled=yes
/ip service set www disabled=yes
/ip service set api disabled=yes
/ip service set winbox port=WINBOX_PORT
/ip service set api-ssl disabled=yes
/ipv6 nd set [ find default=yes ] disabled=yes
/system clock set time-zone-autodetect=no time-zone-name=Asia/Tehran
/system hardware set allow-x86-64=yes
/system identity set name=MPTM-UN
/system note set show-at-login=no
/system ntp client set enabled=yes
/system ntp client servers add address=pool.ntp.org
/system scheduler add interval=10s name=MPTM-IPsec-Guard on-event="/system script run MPTM-IPsec-Guard" policy=read,write,test start-date=2026-12-26 start-time=00:05:38
/system script add dont-require-permissions=no name=MPTM-IPsec-Guard owner=ADMIN policy=read,write,test source="\
    \n:if ([/ip route get [find where comment=\"MPTM-RETURN-IPSEC\"] distance] = 5) do={\
    \n  :local a [/ping 10.250.0.61 count=10 interval=500ms]\
    \n  :if (\$a < 7) do={\
    \n    /ip route set [find where comment=\"MPTM-RETURN-IPSEC\"] distance=15\
    \n    :log error (\"MPTM-IPSEC-GUARD reverted to SSTP peer=\" . \$a . \"/10\")\
    \n  }\
    \n}\
    \n"
/tool bandwidth-server set enabled=no
/tool mac-server set allowed-interface-list=none
/tool mac-server mac-winbox set allowed-interface-list=none
