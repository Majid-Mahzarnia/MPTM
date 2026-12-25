# MPTM-UN as-built reference, 2026-12-25. SANITIZED: do not import as-is.
# Public addresses are documentation ranges; ports and large address lists are omitted or replaced.
# omitted address list MGMT-TRUSTED: 34 entries
/container mounts add dst=/usr/local/etc/haproxy name=MPTM-HAPROXY-CONFIG src=/haproxy-config
/disk set sata1 type=hardware
/disk set sata2 type=hardware
/disk set slot1 type=hardware
/interface bridge add comment=MPTM-Control-ACK name=mptm-ack-loopback protocol-mode=none
/interface bridge add name=mptm-haproxy-bridge protocol-mode=none
/interface bridge add name=mptm-ipsec-loopback protocol-mode=none
/interface ethernet set [ find default-name=ether1 ] disable-running-check=no
/interface ovpn-client add auth=sha256 cipher=aes128-cbc connect-to=192.0.2.10 disabled=yes mac-address=00:00:00:00:00:00 max-mtu=1450 name=mptm-ovpn-tcp port=8443 route-nopull=yes tls-version=only-1.2 use-peer-dns=no user=mptm-un-ovpn-tcp verify-server-certificate=yes
/interface ovpn-client add auth=sha256 cipher=aes128-cbc connect-to=192.0.2.10 disabled=yes mac-address=00:00:00:00:00:00 max-mtu=1450 name=mptm-ovpn-udp port=443 protocol=udp tls-version=only-1.2 user=mptm-un-ovpn-udp verify-server-certificate=yes
/interface sstp-client add authentication=mschap2 connect-to=192.0.2.10 disabled=no keepalive-timeout=5 max-mru=1450 max-mtu=1450 name=mptm-sstp pfs=yes tls-version=only-1.2 user=mptm-un-sstp verify-server-certificate=yes
/interface gre add keepalive=1s,3 local-address=198.51.100.20 mtu=1476 name=mptm-gre remote-address=192.0.2.10
/interface gre add allow-fast-path=no keepalive=1s,3 local-address=10.250.0.34 mtu=1420 name=mptm-ipsec-gre remote-address=10.250.0.33
/interface veth add address=172.30.100.2/24 gateway=172.30.100.1 gateway6="" name=mptm-haproxy-veth
/ip ipsec profile add dh-group=modp2048 dpd-interval=10s dpd-maximum-failures=3 enc-algorithm=aes-128 hash-algorithm=sha256 lifetime=8h name=mptm-ipsec
/ip ipsec peer add address=192.0.2.10/32 exchange-mode=ike2 local-address=198.51.100.20 name=mptm-ipsec profile=mptm-ipsec
/ip ipsec proposal add auth-algorithms="" enc-algorithms=aes-128-gcm name=mptm-ipsec pfs-group=modp2048
/interface vxlan add local-address=198.51.100.20 mac-address=00:00:00:00:00:00 mtu=1450 name=mptm-vxlan port=4789 vni=104 vrf=main vteps-ip-version=ipv4
/port set 0 name=serial0
/port set 1 name=serial1
/interface l2tp-client add allow=mschap2 connect-to=192.0.2.10 disabled=no keepalive-timeout=30 name=mptm-l2tpv2 profile=default user=mptm-un
/interface l2tp-client add allow=mschap2 connect-to=192.0.2.10 disabled=no keepalive-timeout=30 l2tp-proto-version=l2tpv3-udp l2tpv3-circuit-id=MPTM-V3 name=mptm-l2tpv3 profile=default user=mptm-un-v3
/interface l2tp-client add allow=mschap2 connect-to=192.0.2.10 disabled=no keepalive-timeout=30 l2tp-proto-version=l2tpv3-ip l2tpv3-circuit-id=MPTM-V3 name=mptm-l2tpv3-ip profile=default user=mptm-un-v3-ip
/routing ospf instance add disabled=no in-filter-chain=MPTM-OSPF-IN name=MPTM-OSPF originate-default=never out-filter-chain=MPTM-OSPF-OUT redistribute="" router-id=10.250.0.254 routing-table=MPTM-CONTROL
/routing ospf area add disabled=no instance=MPTM-OSPF name=MPTM-BACKBONE
/routing table add fib name=MPTM-CONTROL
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
/ip address add address=10.250.2.0 comment=MPTM-TXN-ACK-BLACKHOLE-0 disabled=yes interface=mptm-ack-loopback network=10.250.2.0
/ip address add address=10.250.2.1 comment=MPTM-TXN-ACK-BLACKHOLE-1 disabled=yes interface=mptm-ack-loopback network=10.250.2.1
/ip address add address=10.250.2.2 comment=MPTM-TXN-ACK-BLACKHOLE-2 disabled=yes interface=mptm-ack-loopback network=10.250.2.2
/ip address add address=10.250.2.3 comment=MPTM-TXN-ACK-BLACKHOLE-3 disabled=yes interface=mptm-ack-loopback network=10.250.2.3
/ip address add address=10.250.2.4 comment=MPTM-TXN-ACK-BLACKHOLE-4 disabled=yes interface=mptm-ack-loopback network=10.250.2.4
/ip address add address=10.250.2.5 comment=MPTM-TXN-ACK-BLACKHOLE-5 disabled=yes interface=mptm-ack-loopback network=10.250.2.5
/ip address add address=10.250.2.6 comment=MPTM-TXN-ACK-BLACKHOLE-6 disabled=yes interface=mptm-ack-loopback network=10.250.2.6
/ip address add address=10.250.2.7 comment=MPTM-TXN-ACK-BLACKHOLE-7 disabled=yes interface=mptm-ack-loopback network=10.250.2.7
/ip address add address=10.250.2.8 comment=MPTM-TXN-ACK-BLACKHOLE-8 disabled=yes interface=mptm-ack-loopback network=10.250.2.8
/ip address add address=10.250.2.9 comment=MPTM-TXN-ACK-BLACKHOLE-9 disabled=yes interface=mptm-ack-loopback network=10.250.2.9
/ip address add address=10.250.2.10 comment=MPTM-TXN-ACK-BLACKHOLE-10 disabled=yes interface=mptm-ack-loopback network=10.250.2.10
/ip address add address=10.250.2.11 comment=MPTM-TXN-ACK-BLACKHOLE-11 disabled=yes interface=mptm-ack-loopback network=10.250.2.11
/ip address add address=10.250.2.12 comment=MPTM-TXN-ACK-BLACKHOLE-12 disabled=yes interface=mptm-ack-loopback network=10.250.2.12
/ip address add address=10.250.2.13 comment=MPTM-TXN-ACK-BLACKHOLE-13 disabled=yes interface=mptm-ack-loopback network=10.250.2.13
/ip address add address=10.250.2.14 comment=MPTM-TXN-ACK-BLACKHOLE-14 disabled=yes interface=mptm-ack-loopback network=10.250.2.14
/ip address add address=10.250.2.15 comment=MPTM-TXN-ACK-BLACKHOLE-15 disabled=yes interface=mptm-ack-loopback network=10.250.2.15
/ip address add address=10.250.2.16 comment=MPTM-TXN-ACK-SSTP-0 disabled=yes interface=mptm-ack-loopback network=10.250.2.16
/ip address add address=10.250.2.17 comment=MPTM-TXN-ACK-SSTP-1 disabled=yes interface=mptm-ack-loopback network=10.250.2.17
/ip address add address=10.250.2.18 comment=MPTM-TXN-ACK-SSTP-2 disabled=yes interface=mptm-ack-loopback network=10.250.2.18
/ip address add address=10.250.2.19 comment=MPTM-TXN-ACK-SSTP-3 disabled=yes interface=mptm-ack-loopback network=10.250.2.19
/ip address add address=10.250.2.20 comment=MPTM-TXN-ACK-SSTP-4 disabled=yes interface=mptm-ack-loopback network=10.250.2.20
/ip address add address=10.250.2.21 comment=MPTM-TXN-ACK-SSTP-5 disabled=yes interface=mptm-ack-loopback network=10.250.2.21
/ip address add address=10.250.2.22 comment=MPTM-TXN-ACK-SSTP-6 disabled=yes interface=mptm-ack-loopback network=10.250.2.22
/ip address add address=10.250.2.23 comment=MPTM-TXN-ACK-SSTP-7 disabled=yes interface=mptm-ack-loopback network=10.250.2.23
/ip address add address=10.250.2.24 comment=MPTM-TXN-ACK-SSTP-8 disabled=yes interface=mptm-ack-loopback network=10.250.2.24
/ip address add address=10.250.2.25 comment=MPTM-TXN-ACK-SSTP-9 disabled=yes interface=mptm-ack-loopback network=10.250.2.25
/ip address add address=10.250.2.26 comment=MPTM-TXN-ACK-SSTP-10 disabled=yes interface=mptm-ack-loopback network=10.250.2.26
/ip address add address=10.250.2.27 comment=MPTM-TXN-ACK-SSTP-11 disabled=yes interface=mptm-ack-loopback network=10.250.2.27
/ip address add address=10.250.2.28 comment=MPTM-TXN-ACK-SSTP-12 disabled=yes interface=mptm-ack-loopback network=10.250.2.28
/ip address add address=10.250.2.29 comment=MPTM-TXN-ACK-SSTP-13 disabled=yes interface=mptm-ack-loopback network=10.250.2.29
/ip address add address=10.250.2.30 comment=MPTM-TXN-ACK-SSTP-14 disabled=yes interface=mptm-ack-loopback network=10.250.2.30
/ip address add address=10.250.2.31 comment=MPTM-TXN-ACK-SSTP-15 disabled=yes interface=mptm-ack-loopback network=10.250.2.31
/ip address add address=10.250.2.32 comment=MPTM-TXN-ACK-IPSEC-0 disabled=yes interface=mptm-ack-loopback network=10.250.2.32
/ip address add address=10.250.2.33 comment=MPTM-TXN-ACK-IPSEC-1 disabled=yes interface=mptm-ack-loopback network=10.250.2.33
/ip address add address=10.250.2.34 comment=MPTM-TXN-ACK-IPSEC-2 disabled=yes interface=mptm-ack-loopback network=10.250.2.34
/ip address add address=10.250.2.35 comment=MPTM-TXN-ACK-IPSEC-3 disabled=yes interface=mptm-ack-loopback network=10.250.2.35
/ip address add address=10.250.2.36 comment=MPTM-TXN-ACK-IPSEC-4 disabled=yes interface=mptm-ack-loopback network=10.250.2.36
/ip address add address=10.250.2.37 comment=MPTM-TXN-ACK-IPSEC-5 disabled=yes interface=mptm-ack-loopback network=10.250.2.37
/ip address add address=10.250.2.38 comment=MPTM-TXN-ACK-IPSEC-6 disabled=yes interface=mptm-ack-loopback network=10.250.2.38
/ip address add address=10.250.2.39 comment=MPTM-TXN-ACK-IPSEC-7 disabled=yes interface=mptm-ack-loopback network=10.250.2.39
/ip address add address=10.250.2.40 comment=MPTM-TXN-ACK-IPSEC-8 disabled=yes interface=mptm-ack-loopback network=10.250.2.40
/ip address add address=10.250.2.41 comment=MPTM-TXN-ACK-IPSEC-9 disabled=yes interface=mptm-ack-loopback network=10.250.2.41
/ip address add address=10.250.2.42 comment=MPTM-TXN-ACK-IPSEC-10 disabled=yes interface=mptm-ack-loopback network=10.250.2.42
/ip address add address=10.250.2.43 comment=MPTM-TXN-ACK-IPSEC-11 disabled=yes interface=mptm-ack-loopback network=10.250.2.43
/ip address add address=10.250.2.44 comment=MPTM-TXN-ACK-IPSEC-12 disabled=yes interface=mptm-ack-loopback network=10.250.2.44
/ip address add address=10.250.2.45 comment=MPTM-TXN-ACK-IPSEC-13 disabled=yes interface=mptm-ack-loopback network=10.250.2.45
/ip address add address=10.250.2.46 comment=MPTM-TXN-ACK-IPSEC-14 disabled=yes interface=mptm-ack-loopback network=10.250.2.46
/ip address add address=10.250.2.47 comment=MPTM-TXN-ACK-IPSEC-15 disabled=yes interface=mptm-ack-loopback network=10.250.2.47
/ip address add address=10.250.2.48 comment=MPTM-TXN-ACK-L2TPV3-IP-0 disabled=yes interface=mptm-ack-loopback network=10.250.2.48
/ip address add address=10.250.2.49 comment=MPTM-TXN-ACK-L2TPV3-IP-1 disabled=yes interface=mptm-ack-loopback network=10.250.2.49
/ip address add address=10.250.2.50 comment=MPTM-TXN-ACK-L2TPV3-IP-2 disabled=yes interface=mptm-ack-loopback network=10.250.2.50
/ip address add address=10.250.2.51 comment=MPTM-TXN-ACK-L2TPV3-IP-3 disabled=yes interface=mptm-ack-loopback network=10.250.2.51
/ip address add address=10.250.2.52 comment=MPTM-TXN-ACK-L2TPV3-IP-4 disabled=yes interface=mptm-ack-loopback network=10.250.2.52
/ip address add address=10.250.2.53 comment=MPTM-TXN-ACK-L2TPV3-IP-5 disabled=yes interface=mptm-ack-loopback network=10.250.2.53
/ip address add address=10.250.2.54 comment=MPTM-TXN-ACK-L2TPV3-IP-6 disabled=yes interface=mptm-ack-loopback network=10.250.2.54
/ip address add address=10.250.2.55 comment=MPTM-TXN-ACK-L2TPV3-IP-7 disabled=yes interface=mptm-ack-loopback network=10.250.2.55
/ip address add address=10.250.2.56 comment=MPTM-TXN-ACK-L2TPV3-IP-8 disabled=yes interface=mptm-ack-loopback network=10.250.2.56
/ip address add address=10.250.2.57 comment=MPTM-TXN-ACK-L2TPV3-IP-9 disabled=yes interface=mptm-ack-loopback network=10.250.2.57
/ip address add address=10.250.2.58 comment=MPTM-TXN-ACK-L2TPV3-IP-10 disabled=yes interface=mptm-ack-loopback network=10.250.2.58
/ip address add address=10.250.2.59 comment=MPTM-TXN-ACK-L2TPV3-IP-11 disabled=yes interface=mptm-ack-loopback network=10.250.2.59
/ip address add address=10.250.2.60 comment=MPTM-TXN-ACK-L2TPV3-IP-12 disabled=yes interface=mptm-ack-loopback network=10.250.2.60
/ip address add address=10.250.2.61 comment=MPTM-TXN-ACK-L2TPV3-IP-13 disabled=yes interface=mptm-ack-loopback network=10.250.2.61
/ip address add address=10.250.2.62 comment=MPTM-TXN-ACK-L2TPV3-IP-14 disabled=yes interface=mptm-ack-loopback network=10.250.2.62
/ip address add address=10.250.2.63 comment=MPTM-TXN-ACK-L2TPV3-IP-15 disabled=yes interface=mptm-ack-loopback network=10.250.2.63
/ip address add address=10.250.2.64 comment=MPTM-TXN-ACK-GRE-0 disabled=yes interface=mptm-ack-loopback network=10.250.2.64
/ip address add address=10.250.2.65 comment=MPTM-TXN-ACK-GRE-1 disabled=yes interface=mptm-ack-loopback network=10.250.2.65
/ip address add address=10.250.2.66 comment=MPTM-TXN-ACK-GRE-2 disabled=yes interface=mptm-ack-loopback network=10.250.2.66
/ip address add address=10.250.2.67 comment=MPTM-TXN-ACK-GRE-3 disabled=yes interface=mptm-ack-loopback network=10.250.2.67
/ip address add address=10.250.2.68 comment=MPTM-TXN-ACK-GRE-4 disabled=yes interface=mptm-ack-loopback network=10.250.2.68
/ip address add address=10.250.2.69 comment=MPTM-TXN-ACK-GRE-5 disabled=yes interface=mptm-ack-loopback network=10.250.2.69
/ip address add address=10.250.2.70 comment=MPTM-TXN-ACK-GRE-6 disabled=yes interface=mptm-ack-loopback network=10.250.2.70
/ip address add address=10.250.2.71 comment=MPTM-TXN-ACK-GRE-7 disabled=yes interface=mptm-ack-loopback network=10.250.2.71
/ip address add address=10.250.2.72 comment=MPTM-TXN-ACK-GRE-8 disabled=yes interface=mptm-ack-loopback network=10.250.2.72
/ip address add address=10.250.2.73 comment=MPTM-TXN-ACK-GRE-9 disabled=yes interface=mptm-ack-loopback network=10.250.2.73
/ip address add address=10.250.2.74 comment=MPTM-TXN-ACK-GRE-10 disabled=yes interface=mptm-ack-loopback network=10.250.2.74
/ip address add address=10.250.2.75 comment=MPTM-TXN-ACK-GRE-11 disabled=yes interface=mptm-ack-loopback network=10.250.2.75
/ip address add address=10.250.2.76 comment=MPTM-TXN-ACK-GRE-12 disabled=yes interface=mptm-ack-loopback network=10.250.2.76
/ip address add address=10.250.2.77 comment=MPTM-TXN-ACK-GRE-13 disabled=yes interface=mptm-ack-loopback network=10.250.2.77
/ip address add address=10.250.2.78 comment=MPTM-TXN-ACK-GRE-14 disabled=yes interface=mptm-ack-loopback network=10.250.2.78
/ip address add address=10.250.2.79 comment=MPTM-TXN-ACK-GRE-15 disabled=yes interface=mptm-ack-loopback network=10.250.2.79
/ip address add address=10.250.2.80 comment=MPTM-TXN-ACK-L2TPV2-0 disabled=yes interface=mptm-ack-loopback network=10.250.2.80
/ip address add address=10.250.2.81 comment=MPTM-TXN-ACK-L2TPV2-1 disabled=yes interface=mptm-ack-loopback network=10.250.2.81
/ip address add address=10.250.2.82 comment=MPTM-TXN-ACK-L2TPV2-2 disabled=yes interface=mptm-ack-loopback network=10.250.2.82
/ip address add address=10.250.2.83 comment=MPTM-TXN-ACK-L2TPV2-3 disabled=yes interface=mptm-ack-loopback network=10.250.2.83
/ip address add address=10.250.2.84 comment=MPTM-TXN-ACK-L2TPV2-4 disabled=yes interface=mptm-ack-loopback network=10.250.2.84
/ip address add address=10.250.2.85 comment=MPTM-TXN-ACK-L2TPV2-5 disabled=yes interface=mptm-ack-loopback network=10.250.2.85
/ip address add address=10.250.2.86 comment=MPTM-TXN-ACK-L2TPV2-6 disabled=yes interface=mptm-ack-loopback network=10.250.2.86
/ip address add address=10.250.2.87 comment=MPTM-TXN-ACK-L2TPV2-7 disabled=yes interface=mptm-ack-loopback network=10.250.2.87
/ip address add address=10.250.2.88 comment=MPTM-TXN-ACK-L2TPV2-8 disabled=yes interface=mptm-ack-loopback network=10.250.2.88
/ip address add address=10.250.2.89 comment=MPTM-TXN-ACK-L2TPV2-9 disabled=yes interface=mptm-ack-loopback network=10.250.2.89
/ip address add address=10.250.2.90 comment=MPTM-TXN-ACK-L2TPV2-10 disabled=yes interface=mptm-ack-loopback network=10.250.2.90
/ip address add address=10.250.2.91 comment=MPTM-TXN-ACK-L2TPV2-11 disabled=yes interface=mptm-ack-loopback network=10.250.2.91
/ip address add address=10.250.2.92 comment=MPTM-TXN-ACK-L2TPV2-12 disabled=yes interface=mptm-ack-loopback network=10.250.2.92
/ip address add address=10.250.2.93 comment=MPTM-TXN-ACK-L2TPV2-13 disabled=yes interface=mptm-ack-loopback network=10.250.2.93
/ip address add address=10.250.2.94 comment=MPTM-TXN-ACK-L2TPV2-14 disabled=yes interface=mptm-ack-loopback network=10.250.2.94
/ip address add address=10.250.2.95 comment=MPTM-TXN-ACK-L2TPV2-15 disabled=yes interface=mptm-ack-loopback network=10.250.2.95
/ip address add address=10.250.2.96 comment=MPTM-TXN-ACK-L2TPV3-UDP-0 disabled=yes interface=mptm-ack-loopback network=10.250.2.96
/ip address add address=10.250.2.97 comment=MPTM-TXN-ACK-L2TPV3-UDP-1 disabled=yes interface=mptm-ack-loopback network=10.250.2.97
/ip address add address=10.250.2.98 comment=MPTM-TXN-ACK-L2TPV3-UDP-2 disabled=yes interface=mptm-ack-loopback network=10.250.2.98
/ip address add address=10.250.2.99 comment=MPTM-TXN-ACK-L2TPV3-UDP-3 disabled=yes interface=mptm-ack-loopback network=10.250.2.99
/ip address add address=10.250.2.100 comment=MPTM-TXN-ACK-L2TPV3-UDP-4 disabled=yes interface=mptm-ack-loopback network=10.250.2.100
/ip address add address=10.250.2.101 comment=MPTM-TXN-ACK-L2TPV3-UDP-5 disabled=yes interface=mptm-ack-loopback network=10.250.2.101
/ip address add address=10.250.2.102 comment=MPTM-TXN-ACK-L2TPV3-UDP-6 disabled=yes interface=mptm-ack-loopback network=10.250.2.102
/ip address add address=10.250.2.103 comment=MPTM-TXN-ACK-L2TPV3-UDP-7 disabled=yes interface=mptm-ack-loopback network=10.250.2.103
/ip address add address=10.250.2.104 comment=MPTM-TXN-ACK-L2TPV3-UDP-8 disabled=yes interface=mptm-ack-loopback network=10.250.2.104
/ip address add address=10.250.2.105 comment=MPTM-TXN-ACK-L2TPV3-UDP-9 disabled=yes interface=mptm-ack-loopback network=10.250.2.105
/ip address add address=10.250.2.106 comment=MPTM-TXN-ACK-L2TPV3-UDP-10 disabled=yes interface=mptm-ack-loopback network=10.250.2.106
/ip address add address=10.250.2.107 comment=MPTM-TXN-ACK-L2TPV3-UDP-11 disabled=yes interface=mptm-ack-loopback network=10.250.2.107
/ip address add address=10.250.2.108 comment=MPTM-TXN-ACK-L2TPV3-UDP-12 disabled=yes interface=mptm-ack-loopback network=10.250.2.108
/ip address add address=10.250.2.109 comment=MPTM-TXN-ACK-L2TPV3-UDP-13 disabled=yes interface=mptm-ack-loopback network=10.250.2.109
/ip address add address=10.250.2.110 comment=MPTM-TXN-ACK-L2TPV3-UDP-14 disabled=yes interface=mptm-ack-loopback network=10.250.2.110
/ip address add address=10.250.2.111 comment=MPTM-TXN-ACK-L2TPV3-UDP-15 disabled=yes interface=mptm-ack-loopback network=10.250.2.111
/ip address add address=10.250.2.112 comment=MPTM-TXN-ACK-VXLAN-0 disabled=yes interface=mptm-ack-loopback network=10.250.2.112
/ip address add address=10.250.2.113 comment=MPTM-TXN-ACK-VXLAN-1 disabled=yes interface=mptm-ack-loopback network=10.250.2.113
/ip address add address=10.250.2.114 comment=MPTM-TXN-ACK-VXLAN-2 disabled=yes interface=mptm-ack-loopback network=10.250.2.114
/ip address add address=10.250.2.115 comment=MPTM-TXN-ACK-VXLAN-3 disabled=yes interface=mptm-ack-loopback network=10.250.2.115
/ip address add address=10.250.2.116 comment=MPTM-TXN-ACK-VXLAN-4 disabled=yes interface=mptm-ack-loopback network=10.250.2.116
/ip address add address=10.250.2.117 comment=MPTM-TXN-ACK-VXLAN-5 disabled=yes interface=mptm-ack-loopback network=10.250.2.117
/ip address add address=10.250.2.118 comment=MPTM-TXN-ACK-VXLAN-6 disabled=yes interface=mptm-ack-loopback network=10.250.2.118
/ip address add address=10.250.2.119 comment=MPTM-TXN-ACK-VXLAN-7 disabled=yes interface=mptm-ack-loopback network=10.250.2.119
/ip address add address=10.250.2.120 comment=MPTM-TXN-ACK-VXLAN-8 disabled=yes interface=mptm-ack-loopback network=10.250.2.120
/ip address add address=10.250.2.121 comment=MPTM-TXN-ACK-VXLAN-9 disabled=yes interface=mptm-ack-loopback network=10.250.2.121
/ip address add address=10.250.2.122 comment=MPTM-TXN-ACK-VXLAN-10 disabled=yes interface=mptm-ack-loopback network=10.250.2.122
/ip address add address=10.250.2.123 comment=MPTM-TXN-ACK-VXLAN-11 disabled=yes interface=mptm-ack-loopback network=10.250.2.123
/ip address add address=10.250.2.124 comment=MPTM-TXN-ACK-VXLAN-12 disabled=yes interface=mptm-ack-loopback network=10.250.2.124
/ip address add address=10.250.2.125 comment=MPTM-TXN-ACK-VXLAN-13 disabled=yes interface=mptm-ack-loopback network=10.250.2.125
/ip address add address=10.250.2.126 comment=MPTM-TXN-ACK-VXLAN-14 disabled=yes interface=mptm-ack-loopback network=10.250.2.126
/ip address add address=10.250.2.127 comment=MPTM-TXN-ACK-VXLAN-15 disabled=yes interface=mptm-ack-loopback network=10.250.2.127
/ip address add address=172.30.100.1/24 comment=MPTM-HAPROXY-GATEWAY interface=mptm-haproxy-bridge network=172.30.100.0
/ip dns set servers=1.1.1.1
/ip firewall address-list add address=10.250.0.45 comment=MPTM-INITIAL-SSTP disabled=yes list=MPTM-SELECTED-PEER
/ip firewall filter add action=drop chain=output comment=MPTM-IPSEC-GRE-NO-LEAK dst-address=10.250.0.33 ipsec-policy=out,none protocol=gre src-address=10.250.0.34
/ip firewall filter add action=drop chain=input comment=MPTM-IPSEC-GRE-IN-PROTECT dst-address=10.250.0.34 ipsec-policy=in,none protocol=gre src-address=10.250.0.33
/ip firewall filter add action=drop chain=output comment=MPTM-V4-PROOF-NO-WAN dst-address=10.250.1.0/25 out-interface=ether1 protocol=icmp src-address=10.250.2.0/25
/ip firewall filter add action=drop chain=input comment=MGMT-ACL-DROP connection-state=new dst-port=22,WINBOX_PORT protocol=tcp src-address-list=!MGMT-TRUSTED
/ip firewall filter add action=drop chain=output comment=C2-BLOCK dst-address=2.26.145.136 log=yes log-prefix=C2-BLOCK
/ip firewall filter add action=drop chain=forward comment=C2-BLOCK dst-address=2.26.145.136 log=yes log-prefix=C2-BLOCK
/ip firewall filter add action=drop chain=input comment=C2-BLOCK log=yes log-prefix=C2-BLOCK src-address=2.26.145.136
/ip firewall nat add action=accept chain=srcnat comment=MPTM-V4-CONTROL-NO-NAT dst-address=10.250.1.0/25 protocol=icmp src-address=10.250.2.0/25
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-FOREIGN-EGRESS out-interface=ether1 src-address=192.168.176.0/24 to-addresses=198.51.100.20
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-PROBE-NAT-GRE dst-address=8.8.8.8 out-interface=ether1 protocol=icmp src-address=10.250.0.5 to-addresses=198.51.100.20
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-PROBE-NAT-IPSEC dst-address=8.8.8.8 out-interface=ether1 protocol=icmp src-address=10.250.0.61 to-addresses=198.51.100.20
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-PROBE-NAT-L2TPV2 dst-address=8.8.8.8 out-interface=ether1 protocol=icmp src-address=10.250.0.21 to-addresses=198.51.100.20
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-PROBE-NAT-L2TPV3-IP dst-address=8.8.8.8 out-interface=ether1 protocol=icmp src-address=10.250.0.53 to-addresses=198.51.100.20
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-PROBE-NAT-L2TPV3-UDP dst-address=8.8.8.8 out-interface=ether1 protocol=icmp src-address=10.250.0.25 to-addresses=198.51.100.20
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-PROBE-NAT-SSTP dst-address=8.8.8.8 out-interface=ether1 protocol=icmp src-address=10.250.0.45 to-addresses=198.51.100.20
/ip firewall nat add action=src-nat chain=srcnat comment=MPTM-PROBE-NAT-VXLAN dst-address=8.8.8.8 out-interface=ether1 protocol=icmp src-address=10.250.0.13 to-addresses=198.51.100.20
/ip firewall nat add action=dst-nat chain=dstnat comment=MPTM-HAPROXY-HTTPS dst-address=198.51.100.20 dst-port=443 in-interface=ether1 protocol=tcp to-addresses=172.30.100.2 to-ports=8443
/ip ipsec identity add peer=mptm-ipsec
/ip ipsec policy add dst-address=10.250.0.33/32 peer=mptm-ipsec proposal=mptm-ipsec src-address=10.250.0.34/32 tunnel=yes
/ip route add gateway=198.51.100.1
/ip route add check-gateway=ping comment=MPTM-RETURN-SSTP disabled=no distance=10 dst-address=192.168.176.0/24 gateway=10.250.0.45
/ip route add blackhole comment=MPTM-RETURN-KILLSWITCH disabled=no distance=254 dst-address=192.168.176.0/24
/ip route add check-gateway=ping comment=MPTM-RETURN-L2TPV3-IP disabled=yes distance=20 dst-address=192.168.176.0/24 gateway=10.250.0.53
/ip route add check-gateway=ping comment=MPTM-RETURN-GRE disabled=yes distance=30 dst-address=192.168.176.0/24 gateway=10.250.0.5
/ip route add check-gateway=ping comment=MPTM-RETURN-L2TPV2 disabled=yes distance=40 dst-address=192.168.176.0/24 gateway=10.250.0.21
/ip route add check-gateway=ping comment=MPTM-RETURN-L2TPV3-UDP disabled=yes distance=50 dst-address=192.168.176.0/24 gateway=10.250.0.25
/ip route add check-gateway=ping comment=MPTM-RETURN-VXLAN disabled=yes distance=60 dst-address=192.168.176.0/24 gateway=10.250.0.13
/ip route add check-gateway=ping comment=MPTM-RETURN-IPSEC disabled=no distance=15 dst-address=192.168.176.0/24 gateway=10.250.0.61
/ip route add blackhole comment=MPTM-TUNNEL-NET-KILLSWITCH distance=254 dst-address=10.250.0.0/24 routing-table=main
/ip route add blackhole comment=MPTM-CONTROL-KILLSWITCH distance=254 dst-address=0.0.0.0/0 routing-table=MPTM-CONTROL
/ip route add comment=MPTM-CONTROL-10.250.0.45 distance=1 dst-address=10.250.0.45/32 gateway=10.250.0.45@main routing-table=MPTM-CONTROL scope=30 target-scope=10
/ip route add comment=MPTM-CONTROL-10.250.0.61 distance=1 dst-address=10.250.0.61/32 gateway=10.250.0.61@main routing-table=MPTM-CONTROL scope=30 target-scope=10
/ip route add comment=MPTM-CONTROL-10.250.0.53 distance=1 dst-address=10.250.0.53/32 gateway=10.250.0.53@main routing-table=MPTM-CONTROL scope=30 target-scope=10
/ip route add comment=MPTM-CONTROL-10.250.0.5 distance=1 dst-address=10.250.0.5/32 gateway=10.250.0.5@main routing-table=MPTM-CONTROL scope=30 target-scope=10
/ip route add comment=MPTM-CONTROL-10.250.0.21 distance=1 dst-address=10.250.0.21/32 gateway=10.250.0.21@main routing-table=MPTM-CONTROL scope=30 target-scope=10
/ip route add comment=MPTM-CONTROL-10.250.0.25 distance=1 dst-address=10.250.0.25/32 gateway=10.250.0.25@main routing-table=MPTM-CONTROL scope=30 target-scope=10
/ip route add comment=MPTM-CONTROL-10.250.0.13 distance=1 dst-address=10.250.0.13/32 gateway=10.250.0.13@main routing-table=MPTM-CONTROL scope=30 target-scope=10
/ip route add comment=MPTM-IPSEC-ENDPOINT-ROUTE distance=1 dst-address=10.250.0.33/32 gateway=198.51.100.1 routing-table=main
/ip service set telnet disabled=yes
/ip service set ftp disabled=yes
/ip service set www disabled=yes
/ip service set api disabled=yes
/ip service set winbox port=WINBOX_PORT
/ip service set api-ssl disabled=yes
/ipv6 nd set [ find default=yes ] disabled=yes
/routing filter rule add chain=MPTM-OSPF-IN rule="if (dst in 10.250.1.0/25 && dst-len == 32) { accept } else { reject }"
/routing filter rule add chain=MPTM-OSPF-OUT rule=reject
/routing ospf interface-template add area=MPTM-BACKBONE auth=sha256 auth-id=1 auth-key=REDACTED cost=10 dead-interval=20s disabled=no hello-interval=5s interfaces=mptm-sstp type=ptp
/routing ospf interface-template add area=MPTM-BACKBONE auth=sha256 auth-id=1 auth-key=REDACTED cost=15 dead-interval=20s disabled=no hello-interval=5s interfaces=mptm-ipsec-gre type=ptp
/routing ospf interface-template add area=MPTM-BACKBONE auth=sha256 auth-id=1 auth-key=REDACTED cost=20 dead-interval=20s disabled=no hello-interval=5s interfaces=mptm-l2tpv3-ip type=ptp
/routing ospf interface-template add area=MPTM-BACKBONE auth=sha256 auth-id=1 auth-key=REDACTED cost=30 dead-interval=20s disabled=no hello-interval=5s interfaces=mptm-gre type=ptp
/routing ospf interface-template add area=MPTM-BACKBONE auth=sha256 auth-id=1 auth-key=REDACTED cost=40 dead-interval=20s disabled=no hello-interval=5s interfaces=mptm-l2tpv2 type=ptp
/routing ospf interface-template add area=MPTM-BACKBONE auth=sha256 auth-id=1 auth-key=REDACTED cost=50 dead-interval=20s disabled=no hello-interval=5s interfaces=mptm-l2tpv3 type=ptp
/routing ospf interface-template add area=MPTM-BACKBONE auth=sha256 auth-id=1 auth-key=REDACTED cost=60 dead-interval=20s disabled=no hello-interval=5s interfaces=mptm-vxlan type=ptp
/routing ospf interface-template add area=MPTM-BACKBONE disabled=no interfaces=mptm-ack-loopback passive
/routing rule add action=lookup-only-in-table comment=MPTM-CONTROL-RULE disabled=yes dst-address=10.250.0.0/24 src-address=10.250.0.0/24 table=MPTM-CONTROL
/routing rule add action=lookup-only-in-table comment=MPTM-CONTROL-PAIR-10.250.0.14 dst-address=10.250.0.13/32 src-address=10.250.0.14/32 table=MPTM-CONTROL
/routing rule add action=lookup-only-in-table comment=MPTM-CONTROL-PAIR-10.250.0.22 dst-address=10.250.0.21/32 src-address=10.250.0.22/32 table=MPTM-CONTROL
/routing rule add action=lookup-only-in-table comment=MPTM-CONTROL-PAIR-10.250.0.26 dst-address=10.250.0.25/32 src-address=10.250.0.26/32 table=MPTM-CONTROL
/routing rule add action=lookup-only-in-table comment=MPTM-CONTROL-PAIR-10.250.0.46 dst-address=10.250.0.45/32 src-address=10.250.0.46/32 table=MPTM-CONTROL
/routing rule add action=lookup-only-in-table comment=MPTM-CONTROL-PAIR-10.250.0.54 dst-address=10.250.0.53/32 src-address=10.250.0.54/32 table=MPTM-CONTROL
/routing rule add action=lookup-only-in-table comment=MPTM-CONTROL-PAIR-10.250.0.6 dst-address=10.250.0.5/32 src-address=10.250.0.6/32 table=MPTM-CONTROL
/routing rule add action=lookup-only-in-table comment=MPTM-CONTROL-PAIR-10.250.0.62 dst-address=10.250.0.61/32 src-address=10.250.0.62/32 table=MPTM-CONTROL
/routing rule add action=lookup-only-in-table comment=MPTM-V4-CONTROL-PROOF dst-address=10.250.1.0/25 src-address=10.250.2.0/25 table=MPTM-CONTROL
/system clock set time-zone-autodetect=no time-zone-name=Asia/Tehran
/system hardware set allow-x86-64=yes
/system identity set name=MPTM-UN
/system note set show-at-login=no
/system ntp client set enabled=yes
/system ntp client servers add address=pool.ntp.org
/system scheduler add disabled=yes interval=5s name=MPTM-Control-Watchdog on-event="/system script run MPTM-Control-Watchdog" policy=read,write,test start-time=startup
/system scheduler add disabled=yes interval=5s name=MPTM-Return-Worker on-event="            :if ([:len [/system script job find where script=\"MPTM-Return-Worker\"]]=0) do={                :execute {/system script run MPTM-Return-Worker}            }        " policy=read,write,test start-time=startup
/system scheduler add disabled=yes interval=15s name=MPTM-Static-Watchdog on-event="/system script run MPTM-Static-Watchdog" policy=read,write,test start-time=startup
/system scheduler add disabled=yes name=MPTM-Activation-Rollback on-event="/system script run MPTM-Safe-Static" policy=read,write,test start-date=2026-12-24 start-time=13:05:31
/system script add dont-require-permissions=no name=MPTM-Return-Manager owner=ADMIN policy=read,test source="        :local tunnels {\"BLACKHOLE\";\"SSTP\";\"IPSEC\";\"L2TPV3-IP\";\"GRE\";\"L2TPV2\";\"L2TPV3-UDP\";\"VXLAN\"};        :local result \"INVALID\";        :local valid 0;        :foreach r in=[/routing route find where routing-table=\"MPTM-CONTROL\" and ospf=yes and active=yes] do={            :local prefix [:tostr [/routing route get \$r dst-address]];            :if ([:pick \$prefix 0 9]=\"10.250.1.\") do={                :local slash [:find \$prefix \"/\"];                :if ([:typeof \$slash]=\"num\") do={                    :local n [:tonum [:pick \$prefix 9 \$slash]];                    :if ([:typeof \$n]=\"num\") do={                        :if ((\$n>=0) && (\$n<128) && ([:pick \$prefix (\$slash+1) [:len \$prefix]]=\"32\")) do={                            :local t (\$n/16);                            :local s (\$n%16);                            :set result ((\$tunnels->\$t) . \":\" . \$s);                            :set valid (\$valid+1)                        }                    }                }            }        };        :if (\$valid!=1) do={:return \"INVALID\"};        :return \$result    "
/system script add dont-require-permissions=no name=MPTM-Return-Apply owner=ADMIN policy=read,write,test source=":local t \$1; :local f [:parse [/system script get [find where name=\"MPTM-Return-Apply-All\"] source]]; :if ((\$t=\"SSTP\")||(\$t=\"IPSEC\")) do={:return [\$f \$t]}; :return [\$f \"BLACKHOLE\"]"
/system script add dont-require-permissions=no name=MPTM-ACK-Publisher owner=ADMIN policy=read,write,test source="        :local selected \$1;        :local seq [:tonum \$2];        :if ([:typeof \$seq]!=\"num\") do={:error \"INVALID SEQUENCE\"};        :if ((\$seq<0) || (\$seq>15)) do={:error \"INVALID SEQUENCE\"};        :local tag (\"MPTM-TXN-ACK-\" . \$selected . \"-\" . \$seq);        :local target [/ip address find where interface=\"mptm-ack-loopback\" and comment=\$tag];        :if ([:len \$target]!=1) do={:error \"INVALID ACK TARGET\"};        :foreach i in=[/ip address find where interface=\"mptm-ack-loopback\" and disabled=no] do={            :if (\$i!=\$target) do={/ip address disable \$i}        };        :if ([/ip address get \$target disabled]=true) do={/ip address enable \$target};        :return true    "
/system script add dont-require-permissions=no name=MPTM-Control-Watchdog owner=ADMIN policy=read,write,test source=":local jobs [/system script job find where script=\"MPTM-Return-Worker\"]; :if (([:len \$jobs]!=1)||([:len [/ip firewall address-list find where list=\"MPTM-Control-HB\"]]=0)) do={:delay 3s; :set jobs [/system script job find where script=\"MPTM-Return-Worker\"]; :if (([:len \$jobs]!=1)||([:len [/ip firewall address-list find where list=\"MPTM-Control-HB\"]]=0)) do={:if ([:len \$jobs]>0) do={/system script job remove \$jobs}; :local reset [:parse [/system script get [find where name=\"MPTM-V4-Reset\"] source]]; :local dummy [\$reset]; :log warning \"MPTM V4 WATCHDOG FAIL-CLOSED\"}}"
/system script add dont-require-permissions=no name=MPTM-Return-Worker owner=ADMIN policy=read,write,test source=":local readset [:parse [/system script get [find where name=\"MPTM-V4-Read\"] source]];\
    \n:local pub [:parse [/system script get [find where name=\"MPTM-V4-Publish\"] source]];\
    \n:local has [:parse [/system script get [find where name=\"MPTM-V4-Has\"] source]];\
    \n:local nexttok [:parse [/system script get [find where name=\"MPTM-V4-Next\"] source]];\
    \n:local apply [:parse [/system script get [find where name=\"MPTM-V4-Apply\"] source]];\
    \n:local valid [:parse [/system script get [find where name=\"MPTM-V4-Validate\"] source]];\
    \n:local reset [:parse [/system script get [find where name=\"MPTM-V4-Reset\"] source]];\
    \n:local hb 0; :local chosen \"BLACKHOLE\"; :local committed -1; :local retired -1;\
    \n:local candidate -1; :local stable 0; :local quiet 0s; :local armed false; :local lastFresh 0s; :local lastGood 0s;\
    \n:local dummy [\$reset]; :log info \"MPTM V4 RETURN STARTED FAIL-CLOSED\";\
    \n:do {\
    \n :while (true) do={\
    \n  :local now [/system resource get uptime];\
    \n  :set hb ((\$hb+1)%64); :do {/ip firewall address-list add list=MPTM-Control-HB address=(\"127.0.0.\" . (\$hb+1)) timeout=15s} on-error={};\
    \n  :local signals [\$readset]; :local proposed -1; :local reason \"\";\
    \n  :if (\$committed<0) do={\
    \n   :if ([:len \$signals]=0) do={:if (\$quiet=0s) do={:set quiet \$now}; :if ((\$now-\$quiet)>=18s) do={:set armed true}} else={:set quiet 0s};\
    \n   :if ((\$armed=true)&&([:len \$signals]=1)) do={:local tok (\$signals->0); :if ((\$tok>=16)&&(\$tok<48)) do={:set proposed \$tok}}\
    \n  } else={\
    \n   :local compatible false;\
    \n   :if ([\$has \$signals \$committed]) do={\
    \n    :if ([:len \$signals]=1) do={\
    \n     :set compatible true;\
    \n     :if (\$retired>=0) do={:set dummy [\$pub \$committed -1]; :set retired -1}\
    \n    };\
    \n    :if ([:len \$signals]=2) do={\
    \n     :if ((\$retired>=0)&&([\$has \$signals \$retired])) do={:set compatible true};\
    \n     :local nxt [\$nexttok \$committed];\
    \n     :if ((\$retired<0)&&([\$has \$signals \$nxt])) do={:set compatible true; :set proposed \$nxt}\
    \n    }\
    \n   };\
    \n   :if (\$compatible=true) do={:set lastGood \$now};\
    \n   :if ((\$now-\$lastGood)>=12s) do={:set reason \"SIGNAL_LOST_OR_CONFLICT\"};\
    \n   :if ((\$now-\$lastFresh)>=55s) do={:set reason \"RETURN_LEASE_EXPIRED\"};\
    \n   :if ([\$valid \$chosen]=false) do={:set reason \"RETURN_ROUTE_INVALID\"};\
    \n  };\
    \n  :if ([:len \$reason]>0) do={\
    \n   :log warning (\"MPTM V4 RETURN FAIL-CLOSED \" . \$reason . \" token=\" . \$committed);\
    \n   :set dummy [\$reset]; :set chosen \"BLACKHOLE\"; :set committed -1; :set retired -1; :set armed false; :set quiet 0s; :set candidate -1; :set stable 0\
    \n  } else={\
    \n   :if (\$proposed>=0) do={\
    \n    :if (\$candidate=\$proposed) do={:set stable (\$stable+1)} else={:set candidate \$proposed; :set stable 1};\
    \n    :if (\$stable>=3) do={\
    \n     :local ok true; :local target \"SSTP\"; :if (\$proposed>=32) do={:set target \"IPSEC\"};\
    \n     :if (\$committed<0) do={:set ok [\$apply \$target]; :delay 1s; :if ([\$valid \$target]=false) do={:set ok false}};\
    \n     :if ((\$committed>=0)&&(\$target!=\$chosen)) do={:set ok false};\
    \n     :if (\$ok=true) do={\
    \n      :set retired \$committed; :set committed \$proposed; :set dummy [\$pub \$committed \$retired]; :set chosen \$target;\
    \n      :set lastFresh [/system resource get uptime]; :set lastGood \$lastFresh; :set candidate -1; :set stable 0;\
    \n      :log info (\"MPTM V4 RETURN SELECTED=\" . \$chosen . \" ACK=\" . \$committed)\
    \n     } else={\
    \n      :log error \"MPTM V4 RETURN APPLY_FAILED\"; :set dummy [\$reset]; :set chosen \"BLACKHOLE\"; :set committed -1; :set retired -1; :set candidate -1; :set stable 0; :set quiet 0s; :set armed false\
    \n     }\
    \n    }\
    \n   } else={:set candidate -1; :set stable 0}\
    \n  };\
    \n  :delay 2s\
    \n }\
    \n} on-error={:log error \"MPTM V4 RETURN EXCEPTION\"; :set dummy [\$reset]}"
/system script add dont-require-permissions=no name=MPTM-Route-Validate owner=ADMIN policy=read,test source="        :local selected \$1;        :local r \"\";        :if (\$selected=\"BLACKHOLE\") do={            :set r [/ip route find where routing-table=\"main\" and comment=\"MPTM-RETURN-KILLSWITCH\" and active=yes]        } else={            :set r [/ip route find where routing-table=\"main\" and comment=(\"MPTM-RETURN-\" . \$selected) and active=yes and disabled=no]        };        :return ([:len \$r]=1)    "
/system script add dont-require-permissions=no name=MPTM-Static-Watchdog owner=ADMIN policy=read,write,test source=" /ip route enable [find where comment~\"^MPTM-RETURN-\" and disabled=yes]; "
/system script add dont-require-permissions=no name=MPTM-Return-Apply-All owner=ADMIN policy=read,write,test source="        :local selected \$1;        :local tunnels {\"SSTP\";\"IPSEC\";\"L2TPV3-IP\";\"GRE\";\"L2TPV2\";\"L2TPV3-UDP\";\"VXLAN\"};        :local target \"\";        :foreach t in=\$tunnels do={            :if (\$t=\$selected) do={                :set target [/ip route find where comment=(\"MPTM-RETURN-\" . \$t)]            }        };        :if (\$selected!=\"BLACKHOLE\") do={            :if ([:len \$target]!=1) do={:error \"INVALID RETURN ROUTE\"}        };        :foreach t in=\$tunnels do={            :if (\$t!=\$selected) do={                /ip route disable [find where comment=(\"MPTM-RETURN-\" . \$t)]            }        };        :if (\$selected!=\"BLACKHOLE\") do={            /ip route enable \$target        };        :return \$selected    "
/system script add dont-require-permissions=no name=MPTM-Safe-Static owner=ADMIN policy=read,write,test source="/system scheduler disable [find where name=\"MPTM-Control-Watchdog\"]; /system scheduler disable [find where name=\"MPTM-Return-Worker\"]; /system scheduler disable [find where name=\"MPTM-Static-Watchdog\"]; /system script job remove [find where script=\"MPTM-Return-Worker\"]; /ip address disable [find where interface=\"mptm-ack-loopback\" and disabled=no]; :foreach t in={\"L2TPV3-IP\";\"GRE\";\"L2TPV2\";\"L2TPV3-UDP\";\"VXLAN\"} do={/ip route disable [find where comment=(\"MPTM-RETURN-\" . \$t)]}; :foreach t in={\"SSTP\";\"IPSEC\";\"KILLSWITCH\"} do={/ip route enable [find where comment=(\"MPTM-RETURN-\" . \$t)]}; /system scheduler disable [find where name=\"MPTM-Activation-Rollback\"]; :log warning \"MPTM PROTECTED STATIC RESTORED\""
/system script add dont-require-permissions=no name=MPTM-Return-Worker-PreHB owner=ADMIN policy=read,write,test source="        :global mptmControlHeartbeat;        :local receive [:parse [/system script get [find where name=\"MPTM-Return-Manager\"] source]];        :local apply [:parse [/system script get [find where name=\"MPTM-Return-Apply\"] source]];        :local validate [:parse [/system script get [find where name=\"MPTM-Route-Validate\"] source]];        :local publish [:parse [/system script get [find where name=\"MPTM-ACK-Publisher\"] source]];        :local tunnels {\"BLACKHOLE\";\"SSTP\";\"IPSEC\";\"L2TPV3-IP\";\"GRE\";\"L2TPV2\";\"L2TPV3-UDP\";\"VXLAN\"};        :local candidate \"INVALID\";        :local accepted \"INVALID\";        :local selected \"BLACKHOLE\";        :local stable 0;        :local armed false;        :local invalidSince 0s;        :local lastChange [/system resource get uptime];        :local result [\$apply \"BLACKHOLE\"];        /ip address disable [find where interface=\"mptm-ack-loopback\" and disabled=no];        :set mptmControlHeartbeat [/system resource get uptime];        :log info \"MPTM RETURN STARTED FAIL-CLOSED\";        :while (true) do={            :local now [/system resource get uptime];            :set mptmControlHeartbeat \$now;            :local transaction [\$receive];            :if (\$transaction=\"INVALID\") do={                :if (\$invalidSince=0s) do={                    :set invalidSince \$now                };                :if ((\$now-\$invalidSince)>=6s) do={                    :set armed true;                    :set accepted \"INVALID\";                    :if (\$selected!=\"BLACKHOLE\") do={                        :set result [\$apply \"BLACKHOLE\"];                        :set selected \"BLACKHOLE\";                        :log warning \"MPTM RETURN SIGNAL LOST\"                    };                    /ip address disable [find where interface=\"mptm-ack-loopback\" and disabled=no]                }            } else={                :set invalidSince 0s            };            :if (\$transaction!=\$candidate) do={                :set candidate \$transaction;                :set stable 1            } else={                :if (\$stable<3) do={                    :set stable (\$stable+1)                }            };            :if ((\$armed=true) && (\$candidate!=\"INVALID\") && (\$stable>=3) && (\$candidate!=\$accepted)) do={                :local separator [:find \$candidate \":\"];                :if ([:typeof \$separator]=\"num\") do={                    :local requested [:pick \$candidate 0 \$separator];                    :local seq [:tonum [:pick \$candidate (\$separator+1) [:len \$candidate]]];                    :local valid false;                    :foreach t in=\$tunnels do={                        :if (\$t=\$requested) do={                            :set valid true                        }                    };                    :if ([:typeof \$seq]!=\"num\") do={                        :set valid false                    } else={                        :if ((\$seq<0) || (\$seq>15)) do={                            :set valid false                        }                    };                    :if (\$valid=true) do={                        :if (\$requested!=\$selected) do={                            /ip address disable [find where interface=\"mptm-ack-loopback\" and disabled=no];                            :set result [\$apply \$requested];                            :delay 1s                        };                        :if ([\$validate \$requested]=true) do={                            :local ack [\$publish \$requested \$seq];                            :if (\$ack=true) do={                                :if (\$requested!=\$selected) do={                                    :log info (\"MPTM RETURN SELECTED=\" . \$requested)                                };                                :set selected \$requested;                                :set accepted \$candidate;                                :set lastChange [/system resource get uptime]                            } else={                                :set result [\$apply \"BLACKHOLE\"];                                :set selected \"BLACKHOLE\";                                :set armed false;                                /ip address disable [find where interface=\"mptm-ack-loopback\" and disabled=no]                            }                        } else={                            :set result [\$apply \"BLACKHOLE\"];                            :set selected \"BLACKHOLE\";                            :set armed false;                            /ip address disable [find where interface=\"mptm-ack-loopback\" and disabled=no];                            :log warning \"MPTM RETURN ROUTE INVALID\"                        }                    }                }            };            :if (((\$now-\$lastChange)>=30s) || ([\$validate \$selected]=false)) do={                :if (\$selected!=\"BLACKHOLE\") do={                    :set result [\$apply \"BLACKHOLE\"];                    :set selected \"BLACKHOLE\";                    :set armed false;                    :set accepted \"INVALID\";                    :log warning \"MPTM RETURN LEASE EXPIRED\"                };                /ip address disable [find where interface=\"mptm-ack-loopback\" and disabled=no]            };            :set mptmControlHeartbeat [/system resource get uptime];            :delay 2s        }    "
/system script add dont-require-permissions=no name=MPTM-Control-Watchdog-PreHB owner=ADMIN policy=read,write,test source="        :global mptmControlHeartbeat;        :local now [/system resource get uptime];        :local expired true;        :if ([:typeof \$mptmControlHeartbeat]=\"time\") do={            :if ((\$now >= \$mptmControlHeartbeat) && ((\$now-\$mptmControlHeartbeat)<15s)) do={                :set expired false            }        };        :local jobs [/system script job find where script=\"MPTM-Return-Worker\"];        :if ([:len \$jobs]!=1) do={:set expired true};        :if (\$expired=true) do={            :if ([:len \$jobs]>0) do={                /system script job remove \$jobs;                :log warning \"MPTM RETURN WORKER WATCHDOG RESET\"            };            /ip route disable [find where routing-table=\"main\" and comment~\"^MPTM-RETURN-(SSTP|IPSEC|L2TPV3-IP|GRE|L2TPV2|L2TPV3-UDP|VXLAN)\$\"];            /ip address disable [find where interface=\"mptm-ack-loopback\" and disabled=no];            :set mptmControlHeartbeat 0s        }    "
/system script add dont-require-permissions=no name=MPTM-Return-Worker-PreV4 owner=ADMIN policy=read,write,test source="        :global mptmControlHeartbeat;        :local receive [:parse [/system script get [find where name=\"MPTM-Return-Manager\"] source]];        :local apply [:parse [/system script get [find where name=\"MPTM-Return-Apply\"] source]];        :local validate [:parse [/system script get [find where name=\"MPTM-Route-Validate\"] source]];        :local publish [:parse [/system script get [find where name=\"MPTM-ACK-Publisher\"] source]];        :local tunnels {\"BLACKHOLE\";\"SSTP\";\"IPSEC\";\"L2TPV3-IP\";\"GRE\";\"L2TPV2\";\"L2TPV3-UDP\";\"VXLAN\"};        :local candidate \"INVALID\";        :local accepted \"INVALID\";        :local selected \"BLACKHOLE\";        :local stable 0;        :local armed false;        :local invalidSince 0s;        :local lastChange [/system resource get uptime];        :local result [\$apply \"BLACKHOLE\"];        /ip address disable [find where interface=\"mptm-ack-loopback\" and disabled=no];        :set mptmControlHeartbeat [/system resource get uptime];        :log info \"MPTM RETURN STARTED FAIL-CLOSED\";        :local hbseq 0; :while (true) do={            :local now [/system resource get uptime];            :set mptmControlHeartbeat \$now; :set hbseq ((\$hbseq+1)%64); :local hbip (\"127.0.0.\" . (\$hbseq+1)); :do {/ip firewall address-list add list=MPTM-Control-HB address=\$hbip timeout=15s} on-error={};             :local transaction [\$receive];            :if (\$transaction=\"INVALID\") do={                :if (\$invalidSince=0s) do={                    :set invalidSince \$now                };                :if ((\$now-\$invalidSince)>=6s) do={                    :set armed true;                    :set accepted \"INVALID\";                    :if (\$selected!=\"BLACKHOLE\") do={                        :set result [\$apply \"BLACKHOLE\"];                        :set selected \"BLACKHOLE\";                        :log warning \"MPTM RETURN SIGNAL LOST\"                    };                    /ip address disable [find where interface=\"mptm-ack-loopback\" and disabled=no]                }            } else={                :set invalidSince 0s            };            :if (\$transaction!=\$candidate) do={                :set candidate \$transaction;                :set stable 1            } else={                :if (\$stable<3) do={                    :set stable (\$stable+1)                }            };            :if ((\$armed=true) && (\$candidate!=\"INVALID\") && (\$stable>=3) && (\$candidate!=\$accepted)) do={                :local separator [:find \$candidate \":\"];                :if ([:typeof \$separator]=\"num\") do={                    :local requested [:pick \$candidate 0 \$separator];                    :local seq [:tonum [:pick \$candidate (\$separator+1) [:len \$candidate]]];                    :local valid false;                    :foreach t in=\$tunnels do={                        :if (\$t=\$requested) do={                            :set valid true                        }                    };                    :if ([:typeof \$seq]!=\"num\") do={                        :set valid false                    } else={                        :if ((\$seq<0) || (\$seq>15)) do={                            :set valid false                        }                    };                    :if (\$valid=true) do={                        :if (\$requested!=\$selected) do={                            /ip address disable [find where interface=\"mptm-ack-loopback\" and disabled=no];                            :set result [\$apply \$requested];                            :delay 1s                        };                        :if ([\$validate \$requested]=true) do={                            :local ack [\$publish \$requested \$seq];                            :if (\$ack=true) do={                                :if (\$requested!=\$selected) do={                                    :log info (\"MPTM RETURN SELECTED=\" . \$requested)                                };                                :set selected \$requested;                                :set accepted \$candidate;                                :set lastChange [/system resource get uptime]                            } else={                                :set result [\$apply \"BLACKHOLE\"];                                :set selected \"BLACKHOLE\";                                :set armed false;                                /ip address disable [find where interface=\"mptm-ack-loopback\" and disabled=no]                            }                        } else={                            :set result [\$apply \"BLACKHOLE\"];                            :set selected \"BLACKHOLE\";                            :set armed false;                            /ip address disable [find where interface=\"mptm-ack-loopback\" and disabled=no];                            :log warning \"MPTM RETURN ROUTE INVALID\"                        }                    }                }            };            :if (((\$now-\$lastChange)>=30s) || ([\$validate \$selected]=false)) do={                :if (\$selected!=\"BLACKHOLE\") do={                    :set result [\$apply \"BLACKHOLE\"];                    :set selected \"BLACKHOLE\";                    :set armed false;                    :set accepted \"INVALID\";                    :log warning \"MPTM RETURN LEASE EXPIRED\"                };                /ip address disable [find where interface=\"mptm-ack-loopback\" and disabled=no]            };            :set mptmControlHeartbeat [/system resource get uptime];            :delay 2s        }    "
/system script add dont-require-permissions=no name=MPTM-Control-Watchdog-PreV4 owner=ADMIN policy=read,write,test source=":local j [/system script job find where script=\"MPTM-Return-Worker\"]; :if (([:len \$j]!=1)||([:len [/ip firewall address-list find where list=\"MPTM-Control-HB\"]]=0)) do={:delay 3s; :set j [/system script job find where script=\"MPTM-Return-Worker\"]; :if (([:len \$j]!=1)||([:len [/ip firewall address-list find where list=\"MPTM-Control-HB\"]]=0)) do={:if ([:len \$j]>0) do={/system script job remove \$j}; :foreach t in={\"SSTP\";\"IPSEC\";\"L2TPV3-IP\";\"GRE\";\"L2TPV2\";\"L2TPV3-UDP\";\"VXLAN\"} do={/ip route disable [find where comment=(\"MPTM-RETURN-\" . \$t)]}; /ip address disable [find where interface=\"mptm-ack-loopback\" and disabled=no]; :log warning \"MPTM WATCHDOG HB EXPIRED\"}}"
/system script add dont-require-permissions=no name=MPTM-V4-Read owner=ADMIN policy=read,write,test source=":local result [:toarray \"\"]; :foreach rid in=[/routing route find where routing-table=\"MPTM-CONTROL\" and ospf=yes and active=yes] do={ :local pfx [:tostr [/routing route get \$rid dst-address]]; :if ([:pick \$pfx 0 9]=\"10.250.1.\") do={ :local sl [:find \$pfx \"/\"]; :if ([:typeof \$sl]=\"num\") do={ :local tok [:tonum [:pick \$pfx 9 \$sl]]; :if (([:typeof \$tok]=\"num\")&&(\$tok>=0)&&(\$tok<128)&&([:pick \$pfx (\$sl+1) [:len \$pfx]]=\"32\")) do={ :if ([:typeof [:find \$result \$tok]]!=\"num\") do={:set result (\$result,\$tok)} } } } }; :return \$result"
/system script add dont-require-permissions=no name=MPTM-V4-Publish owner=ADMIN policy=read,write,test source=":local a \$1; :local b \$2; :local lanes {\"BLACKHOLE\";\"SSTP\";\"IPSEC\";\"L2TPV3-IP\";\"GRE\";\"L2TPV2\";\"L2TPV3-UDP\";\"VXLAN\"}; :local ids [:toarray \"\"]; :foreach tok in=(\$a,\$b) do={ :if (\$tok>=0) do={ :if ((\$tok<16)||(\$tok>=48)) do={:error \"V4 UNPROTECTED TOKEN\"}; :local nm (\"MPTM-TXN-ACK-\" . (\$lanes->(\$tok/16)) . \"-\" . (\$tok%16)); :local got [/ip address find where interface=\"mptm-ack-loopback\" and comment=\$nm]; :if ([:len \$got]!=1) do={:error \"V4 TOKEN NOT UNIQUE\"}; :set ids (\$ids,[:pick \$got 0]) } }; :foreach aid in=\$ids do={ :if ([/ip address get \$aid disabled]=true) do={/ip address enable \$aid} }; :foreach aid in=[/ip address find where interface=\"mptm-ack-loopback\" and disabled=no] do={ :if ([:typeof [:find \$ids \$aid]]!=\"num\") do={/ip address disable \$aid} }; :return true"
/system script add dont-require-permissions=no name=MPTM-V4-Has owner=ADMIN policy=read,write,test source=":local items \$1; :local item \$2; :return ([:typeof [:find \$items \$item]]=\"num\")"
/system script add dont-require-permissions=no name=MPTM-V4-Next owner=ADMIN policy=read,write,test source=":local tok \$1; :return (((\$tok/16)*16)+((\$tok+1)%16))"
/system script add dont-require-permissions=no name=MPTM-V4-Apply owner=ADMIN policy=read,write,test source=":local chosen \$1; :if ((\$chosen!=\"SSTP\")&&(\$chosen!=\"IPSEC\")) do={:return false}; :local tunnels {\"SSTP\";\"IPSEC\";\"L2TPV3-IP\";\"GRE\";\"L2TPV2\";\"L2TPV3-UDP\";\"VXLAN\"}; :if ([:len [/ip route find where comment=(\"MPTM-RETURN-\" . \$chosen)]]!=1) do={:return false}; /ip route enable [find where comment=\"MPTM-RETURN-KILLSWITCH\" and disabled=yes]; :foreach t in=\$tunnels do={:if (\$t!=\$chosen) do={/ip route disable [find where comment=(\"MPTM-RETURN-\" . \$t) and disabled=no]}}; /ip route enable [find where comment=(\"MPTM-RETURN-\" . \$chosen) and disabled=yes]; :return true"
/system script add dont-require-permissions=no name=MPTM-V4-Validate owner=ADMIN policy=read,write,test source=":local chosen \$1; :if ((\$chosen!=\"SSTP\")&&(\$chosen!=\"IPSEC\")) do={:return false}; :local tunnels {\"SSTP\";\"IPSEC\";\"L2TPV3-IP\";\"GRE\";\"L2TPV2\";\"L2TPV3-UDP\";\"VXLAN\"}; :if ([:len [/ip route find where comment=\"MPTM-RETURN-KILLSWITCH\" and disabled=no]]!=1) do={:return false}; :if ([:len [/ip route find where comment=(\"MPTM-RETURN-\" . \$chosen) and active=yes and disabled=no]]!=1) do={:return false}; :foreach t in=\$tunnels do={:if (\$t!=\$chosen) do={:if ([:len [/ip route find where comment=(\"MPTM-RETURN-\" . \$t) and disabled=no]]!=0) do={:return false}}}; :return true"
/system script add dont-require-permissions=no name=MPTM-V4-Reset owner=ADMIN policy=read,write,test source=":local tunnels {\"SSTP\";\"IPSEC\";\"L2TPV3-IP\";\"GRE\";\"L2TPV2\";\"L2TPV3-UDP\";\"VXLAN\"}; /ip route enable [find where comment=\"MPTM-RETURN-KILLSWITCH\" and disabled=yes]; :foreach t in=\$tunnels do={/ip route disable [find where comment=(\"MPTM-RETURN-\" . \$t) and disabled=no]}; /ip address disable [find where interface=\"mptm-ack-loopback\" and disabled=no]; :return true"
/system script add dont-require-permissions=no name=MPTM-V4-Proof owner=ADMIN policy=read,write,test source=":local tok \$1; :local ok false; :if ((\$tok<16)||(\$tok>=48)) do={:return false}; :local src [:toip (\"10.250.2.\" . \$tok)]; :local dst [:toip (\"10.250.1.\" . \$tok)]; :do { :local replies [/ping \$dst src-address=\$src count=1]; :if (\$replies>0) do={:set ok true} } on-error={}; :return \$ok"
/tool bandwidth-server set enabled=no
