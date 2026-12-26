# IR router: moves LAN traffic onto the split design. Run only after lanes are up and the IP list is loaded (step 45).
:global MptmIrPub
:global MptmWanIf
:global MptmLanIf
:global MptmLanNet
:global MptmLanIp
:global MptmDnsIr1
:if ([:typeof $MptmIrPub]="nothing") do={:error "Import 00-settings.rsc first"}
:if ([:len [/ip firewall address-list find where list="MPTM-DIRECT-ALLOWED"]]<1000) do={:error "Load the IP list first (45-ir-iplist-bootstrap.rsc)"}
:if ([:len [/ip route find where comment="MPTM-FOREIGN-IPSEC" and active]]=0) do={:error "Lane 1 is not active yet"}
# DNS
/ip dns set allow-remote-requests=yes
/ip dns static add type=FWD regexp="(^|\\.)ir\$" forward-to=$MptmDnsIr1 address-list=MPTM-MANUAL-DIRECT comment=MPTM-DNS-IR-ZONE
/ip firewall filter add chain=input action=drop protocol=udp dst-port=53 in-interface-list=!MPTM-MGMT-LAN comment=MPTM-DNS-LIVE-INPUT-UDP
/ip firewall filter add chain=input action=drop protocol=tcp dst-port=53 in-interface-list=!MPTM-MGMT-LAN comment=MPTM-DNS-LIVE-INPUT-TCP
/ip firewall filter add chain=output action=drop protocol=udp dst-port=53 out-interface=$MptmWanIf dst-address-list=!MPTM-DNS-IR comment=MPTM-DNS-LIVE-OUTPUT-UDP
/ip firewall filter add chain=output action=drop protocol=tcp dst-port=53 out-interface=$MptmWanIf dst-address-list=!MPTM-DNS-IR comment=MPTM-DNS-LIVE-OUTPUT-TCP
/ip firewall filter add chain=output action=drop protocol=tcp dst-port=853 out-interface=$MptmWanIf comment=MPTM-DNS-LIVE-DOT
/ip firewall filter add chain=output action=drop protocol=udp dst-port=853 out-interface=$MptmWanIf comment=MPTM-DNS-LIVE-DOQ
# guard: nothing foreign may leave through the Iranian WAN
/ip firewall filter add chain=forward action=jump jump-target=MPTM-SPLIT-GUARD src-address=$MptmLanNet out-interface=$MptmWanIf comment=MPTM-GUARD-FORWARD
/ip firewall filter add chain=MPTM-SPLIT-GUARD action=drop dst-address-list=MPTM-FORCE-TUNNEL comment=MPTM-GUARD-FORCED
/ip firewall filter add chain=MPTM-SPLIT-GUARD action=drop dst-address-list=MPTM-DNS-FOREIGN comment=MPTM-GUARD-FOREIGN-DNS
/ip firewall filter add chain=MPTM-SPLIT-GUARD action=drop protocol=tcp dst-port=53 dst-address-list=!MPTM-DNS-IR comment=MPTM-GUARD-DNS-tcp
/ip firewall filter add chain=MPTM-SPLIT-GUARD action=drop protocol=udp dst-port=53 dst-address-list=!MPTM-DNS-IR comment=MPTM-GUARD-DNS-udp
/ip firewall filter add chain=MPTM-SPLIT-GUARD action=drop protocol=tcp dst-port=853 comment=MPTM-GUARD-ENCRYPTED-DNS-tcp
/ip firewall filter add chain=MPTM-SPLIT-GUARD action=drop protocol=udp dst-port=853 comment=MPTM-GUARD-ENCRYPTED-DNS-udp
/ip firewall filter add chain=MPTM-SPLIT-GUARD action=return dst-address-list=MPTM-DNS-IR comment=MPTM-GUARD-DOMESTIC-DNS
/ip firewall filter add chain=MPTM-SPLIT-GUARD action=return dst-address-list=MPTM-MANUAL-DIRECT comment=MPTM-GUARD-MANUAL
/ip firewall filter add chain=MPTM-SPLIT-GUARD action=return dst-address-list=MPTM-DIRECT-ALLOWED comment=MPTM-GUARD-DOMESTIC
/ip firewall filter add chain=MPTM-SPLIT-GUARD action=drop comment=MPTM-GUARD-DEFAULT-DROP
# NAT
/ip firewall nat add chain=srcnat action=src-nat src-address=$MptmLanNet out-interface=$MptmWanIf dst-address-list=MPTM-DNS-IR to-addresses=$MptmIrPub comment=MPTM-SPLIT-NAT-DNS
/ip firewall nat add chain=srcnat action=src-nat src-address=$MptmLanNet out-interface=$MptmWanIf dst-address-list=MPTM-MANUAL-DIRECT to-addresses=$MptmIrPub comment=MPTM-SPLIT-NAT-MANUAL
/ip firewall nat add chain=srcnat action=src-nat src-address=$MptmLanNet out-interface=$MptmWanIf dst-address-list=MPTM-DIRECT-ALLOWED to-addresses=$MptmIrPub comment=MPTM-SPLIT-NAT-DOMESTIC
/ip firewall nat add chain=srcnat action=accept src-address=$MptmLanNet routing-mark=FOREIGN comment=MPTM-NO-INTERSITE-NAT
/ip firewall nat add chain=srcnat action=masquerade out-interface=$MptmWanIf comment=MPTM-WAN-MASQUERADE
# split, in this order
/ip firewall mangle add chain=prerouting action=accept in-interface=$MptmLanIf src-address=$MptmLanNet dst-address-type=local comment=MPTM-SPLIT-LOCAL
/ip firewall mangle add chain=prerouting action=accept in-interface=$MptmLanIf src-address=$MptmLanNet dst-address=$MptmLanNet comment=MPTM-SPLIT-LAN
/ip firewall mangle add chain=prerouting action=mark-routing new-routing-mark=FOREIGN passthrough=no in-interface=$MptmLanIf src-address=$MptmLanNet dst-address-list=MPTM-FORCE-TUNNEL comment=MPTM-SPLIT-FORCED
/ip firewall mangle add chain=prerouting action=mark-routing new-routing-mark=FOREIGN passthrough=no in-interface=$MptmLanIf src-address=$MptmLanNet dst-address-list=MPTM-DNS-FOREIGN comment=MPTM-SPLIT-DNS-FOREIGN
/ip firewall mangle add chain=prerouting action=accept in-interface=$MptmLanIf src-address=$MptmLanNet dst-address-list=MPTM-DNS-IR comment=MPTM-SPLIT-DNS-IR
/ip firewall mangle add chain=prerouting action=accept in-interface=$MptmLanIf src-address=$MptmLanNet dst-address-list=MPTM-MANUAL-DIRECT comment=MPTM-SPLIT-MANUAL
/ip firewall mangle add chain=prerouting action=accept in-interface=$MptmLanIf src-address=$MptmLanNet dst-address-list=MPTM-DIRECT-ALLOWED comment=MPTM-SPLIT-DOMESTIC
/ip firewall mangle add chain=prerouting action=mark-routing new-routing-mark=FOREIGN passthrough=no in-interface=$MptmLanIf src-address=$MptmLanNet comment=MPTM-SPLIT-DEFAULT
