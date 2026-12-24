{
:if ([/system identity get name]!="MPTM-IR") do={:error "WRONG ROUTER"};
/system script job print;
/ip firewall address-list print count-only where list="MPTM-Control-HB";
/ip route print detail without-paging where comment~"^MPTM-(FOREIGN|HAPROXY-RETURN|HAPROXY-KILLSWITCH)" and active=yes;
/ip address print without-paging where interface="mptm-control-loopback" and disabled=no;
/system scheduler print detail where name="MPTM-Activation-Rollback";
/log print where topics~"script" and message~"MPTM V4"
}
