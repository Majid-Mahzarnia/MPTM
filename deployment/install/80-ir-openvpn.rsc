# Optional, IR router only, after 00-settings and the other install files: OpenVPN for users.
# UDP 1194, user name and password, 1 Mbit/s per user, one session per user name.
# Domestic destinations leave in Iran, the rest through the tunnels. Not tested on a clean router.
:global MptmIrPub
:global MptmLanIp
/certificate add name=ovpn-ca common-name=OVPN-CA key-size=2048 days-valid=3650 key-usage=key-cert-sign,crl-sign
/certificate sign ovpn-ca
/certificate add name=ovpn-server common-name=$MptmIrPub subject-alt-name="IP:$MptmIrPub" key-size=2048 days-valid=3650 key-usage=digital-signature,key-encipherment,tls-server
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
/ip firewall nat add chain=srcnat action=src-nat to-addresses=$MptmLanIp src-address=10.251.0.0/24 routing-mark=FOREIGN comment=OVPN-NAT-FOREIGN place-before=[:pick [find chain=srcnat action=masquerade] 0]
/interface ovpn-server server set enabled=yes protocol=udp port=1194 mode=ip netmask=24 certificate=ovpn-server auth=sha256 cipher=aes256-gcm tls-version=only-1.2 require-client-certificate=no default-profile=ovpn-users
/certificate export-certificate ovpn-ca file-name=ovpn-ca
