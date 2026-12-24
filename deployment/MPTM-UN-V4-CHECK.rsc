{
:if ([/system identity get name]!="MPTM-UN") do={:error "WRONG ROUTER"};
/system script job print;
/ip firewall address-list print count-only where list="MPTM-Control-HB";
/ip route print detail without-paging where comment~"^MPTM-(RETURN)" and active=yes;
/ip address print without-paging where interface="mptm-ack-loopback" and disabled=no;
/system scheduler print detail where name="MPTM-Activation-Rollback";
/log print where topics~"script" and message~"MPTM V4"
}
