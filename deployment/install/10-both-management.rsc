# Run on BOTH routers. Restricts SSH/WinBox to trusted addresses.
# A rollback scheduler disables the rule after 10 minutes unless you remove it (see step 10 in the guide).
:global MptmAdminIp
:global MptmWinbox
:global MptmIrPub
:global MptmIpsecSecret
:if ([:typeof $MptmAdminIp]="nothing") do={:error "Import 00-settings.rsc first"}
:if (($MptmAdminIp="203.0.113.5")||($MptmIrPub="192.0.2.10")||($MptmIpsecSecret="CHANGE-ME")) do={:error "Settings still hold example values"}
/ip firewall address-list add list=MGMT-TRUSTED address=$MptmAdminIp comment="admin"
/system scheduler add name=MPTM-ROLLBACK interval=10m on-event="/ip firewall filter disable [find where comment=\"MGMT-ACL-DROP\"]"
/ip firewall filter add chain=input action=drop protocol=tcp dst-port=("22," . $MptmWinbox) connection-state=new src-address-list=!MGMT-TRUSTED comment=MGMT-ACL-DROP
/ip service set winbox port=[:tonum $MptmWinbox]
/ip service disable telnet,ftp,www,www-ssl,api,api-ssl
/tool bandwidth-server set enabled=no
/ipv6 settings set disable-ipv6=yes
