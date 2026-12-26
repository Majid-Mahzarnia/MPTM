# IR router: four lanes (IPsec+GRE, SSTP, GRE, L2TPv3-IP). Run after 10-both-management.rsc.
:global MptmIrPub
:global MptmIrGw
:global MptmUnPub
:global MptmWanIf
:global MptmIpsecSecret
:global MptmSstpPass
:global MptmL2tpPass
:if ([:typeof $MptmIrPub]="nothing") do={:error "Import 00-settings.rsc first"}
/system identity set name=MPTM-IR
# lane 1: IPsec IKEv2 + GRE
/interface bridge add name=mptm-ipsec-loopback protocol-mode=none
/ip address add address=10.250.0.33/32 interface=mptm-ipsec-loopback comment=MPTM-IPSEC
/ip ipsec profile add name=mptm-ipsec hash-algorithm=sha256 enc-algorithm=aes-128 dh-group=modp2048 lifetime=8h dpd-interval=10s dpd-maximum-failures=3
/ip ipsec proposal add name=mptm-ipsec enc-algorithms=aes-128-gcm auth-algorithms="" pfs-group=modp2048
/ip ipsec peer add name=mptm-ipsec address=($MptmUnPub . "/32") local-address=$MptmIrPub exchange-mode=ike2 passive=yes profile=mptm-ipsec
/ip ipsec identity add peer=mptm-ipsec secret=$MptmIpsecSecret
/ip ipsec policy add peer=mptm-ipsec tunnel=yes src-address=10.250.0.33/32 dst-address=10.250.0.34/32 proposal=mptm-ipsec
/ip route add dst-address=10.250.0.34/32 gateway=$MptmIrGw comment=MPTM-IPSEC-ENDPOINT-ROUTE
/interface gre add name=mptm-ipsec-gre local-address=10.250.0.33 remote-address=10.250.0.34 mtu=1420 keepalive=1s,3 allow-fast-path=no
/ip address add address=10.250.0.61/30 interface=mptm-ipsec-gre comment=MPTM-IPSEC-GRE
/ip firewall filter add chain=output action=drop protocol=gre src-address=10.250.0.33 dst-address=10.250.0.34 ipsec-policy=out,none comment=MPTM-IPSEC-GRE-NO-LEAK
/ip firewall filter add chain=input action=drop protocol=gre src-address=10.250.0.34 dst-address=10.250.0.33 ipsec-policy=in,none comment=MPTM-IPSEC-GRE-IN-PROTECT
# must stay ABOVE any masquerade rule, or lane 1 dies after a reboot
/ip firewall nat add chain=srcnat action=accept protocol=gre src-address=10.250.0.33 dst-address=10.250.0.34 comment=MPTM-IPSEC-GRE-NO-NAT
:if ([:len [/ip firewall nat find]]>1) do={/ip firewall nat move [find where comment="MPTM-IPSEC-GRE-NO-NAT"] destination=0}
# lane 2: SSTP server with its own CA
/certificate add name=mptm-sstp-ca common-name=mptm-sstp-ca key-usage=key-cert-sign,crl-sign days-valid=3650
/certificate sign mptm-sstp-ca
/certificate add name=mptm-sstp-server common-name=$MptmIrPub subject-alt-name=("IP:" . $MptmIrPub) key-usage=digital-signature,key-encipherment,tls-server days-valid=3650
/certificate sign mptm-sstp-server ca=mptm-sstp-ca
/certificate export-certificate mptm-sstp-ca file-name=mptm-sstp-ca
/ppp profile add name=mptm-sstp local-address=10.250.0.45 remote-address=10.250.0.46 change-tcp-mss=yes only-one=yes
/ppp secret add name=mptm-un-sstp password=$MptmSstpPass service=sstp profile=mptm-sstp caller-id=$MptmUnPub
/interface sstp-server server set enabled=yes certificate=mptm-sstp-server default-profile=mptm-sstp authentication=mschap2 pfs=yes tls-version=only-1.2 keepalive-timeout=5 max-mtu=1450 max-mru=1450
# lane 3: GRE (NOT encrypted)
/interface gre add name=mptm-gre local-address=$MptmIrPub remote-address=$MptmUnPub mtu=1476 keepalive=1s,3
/ip address add address=10.250.0.5/30 interface=mptm-gre comment=MPTM-GRE
# lane 4: L2TPv3-IP (NOT encrypted)
/ppp profile add name=mptm-l2tpv3-ip local-address=10.250.0.53 remote-address=10.250.0.54 change-tcp-mss=yes only-one=yes
/ppp secret add name=mptm-un-v3-ip password=$MptmL2tpPass service=l2tp profile=mptm-l2tpv3-ip caller-id=$MptmUnPub
/interface l2tp-server server set enabled=yes authentication=mschap2 default-profile=mptm-l2tpv3-ip l2tpv3-circuit-id=MPTM-V3
# tunnel ports only from the foreign router
/ip firewall address-list add list=MPTM-PEER address=$MptmUnPub
/ip firewall filter add chain=input action=drop in-interface=$MptmWanIf dst-address=$MptmIrPub src-address-list=!MPTM-PEER protocol=tcp dst-port=443 comment=MPTM-TUN-ACL
/ip firewall filter add chain=input action=drop in-interface=$MptmWanIf dst-address=$MptmIrPub src-address-list=!MPTM-PEER protocol=udp dst-port=500,1701,4500 comment=MPTM-TUN-ACL
/ip firewall filter add chain=input action=drop in-interface=$MptmWanIf dst-address=$MptmIrPub src-address-list=!MPTM-PEER protocol=gre comment=MPTM-TUN-ACL
/ip firewall filter add chain=input action=drop in-interface=$MptmWanIf dst-address=$MptmIrPub src-address-list=!MPTM-PEER protocol=ipsec-esp comment=MPTM-TUN-ACL
/ip firewall filter add chain=input action=drop in-interface=$MptmWanIf dst-address=$MptmIrPub src-address-list=!MPTM-PEER protocol=l2tp comment=MPTM-TUN-ACL
