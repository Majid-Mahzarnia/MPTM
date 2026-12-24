{
:if ([/system identity get name]!="MPTM-IR") do={:error "WRONG ROUTER"};
/system script run MPTM-Safe-Static;
/system script set [find where name="MPTM-Master-Worker"] source=[/system script get [find where name="MPTM-Master-Worker-PreV4"] source];
/system script set [find where name="MPTM-Control-Watchdog"] source=[/system script get [find where name="MPTM-Control-Watchdog-PreV4"] source];
/routing rule remove [find where comment="MPTM-V4-CONTROL-PROOF"];
/ip firewall nat remove [find where comment="MPTM-V4-CONTROL-NO-NAT"];
/ip firewall filter remove [find where comment="MPTM-V4-PROOF-NO-WAN"];
/ip firewall address-list remove [find where list="MPTM-Control-HB"];
:put "V4 ROLLED BACK - PROTECTED STATIC RESTORED"
}
