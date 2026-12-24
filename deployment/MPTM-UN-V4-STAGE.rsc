# MPTM V4 staged installation - no activation
{
:if ([/system identity get name]!="MPTM-UN") do={:error "WRONG ROUTER"};
:foreach nm in={"MPTM-Return-Worker";"MPTM-Control-Watchdog";"MPTM-Activation-Rollback";"MPTM-Static-Watchdog"} do={:if ([:len [/system scheduler find where name=$nm]]!=1) do={:error ("MISSING SCHEDULER " . $nm)}; :if ([:len [/system scheduler find where name=$nm and disabled=no]]!=0) do={:error ("DISABLE SCHEDULER FIRST " . $nm)}};
:if ([:len [/system script job find where script="MPTM-Return-Worker"]]!=0) do={:error "OLD WORKER RUNNING"};
:foreach nm in={"MPTM-Return-Worker";"MPTM-Control-Watchdog";"MPTM-Safe-Static"} do={:if ([:len [/system script find where name=$nm]]!=1) do={:error ("MISSING SCRIPT " . $nm)}};
:local all {"BLACKHOLE";"SSTP";"IPSEC";"L2TPV3-IP";"GRE";"L2TPV2";"L2TPV3-UDP";"VXLAN"}; :for ix from=0 to=127 do={:local label ("MPTM-TXN-ACK-" . ($all->($ix/16)) . "-" . ($ix%16)); :local row [/ip address find where interface="mptm-ack-loopback" and comment=$label]; :if ([:len $row]!=1) do={:error ("TOKEN MISSING " . $label)}; :if ([:tostr [/ip address get $row address]]!=("10.250.2." . $ix . "/32")) do={:error ("TOKEN ADDRESS MISMATCH " . $label)}};
:if ([:len [/ip address find where interface="mptm-ack-loopback"]]!=128) do={:error "UNEXPECTED LOOPBACK ITEMS"}; :if ([:len [/ip address find where interface="mptm-ack-loopback" and disabled=no]]!=0) do={:error "CONTROL TOKENS STILL ENABLED"};
:foreach t in={"SSTP";"IPSEC";"L2TPV3-IP";"GRE";"L2TPV2";"L2TPV3-UDP";"VXLAN"} do={:local rr [/ip route find where comment=("MPTM-RETURN-" . $t)]; :if ([:len $rr]!=1) do={:error ("ROUTE NOT UNIQUE " . $t)}; :if ([:tostr [/ip route get $rr dst-address]]!="192.168.176.0/24") do={:error ("DESTINATION MISMATCH " . $t)}};
:local kr0 [/ip route find where comment="MPTM-RETURN-KILLSWITCH"]; :if ([:len $kr0]!=1) do={:error "KILLSWITCH MISSING"}; :if ([/ip route get $kr0 disabled]=true) do={:error "KILLSWITCH DISABLED"};
:if ([:len [/system script find where name="MPTM-Return-Worker-PreV4"]]=0) do={/system script add name="MPTM-Return-Worker-PreV4" policy=read,write,test source=[/system script get [find where name="MPTM-Return-Worker"] source]};
:if ([:len [/system script find where name="MPTM-Control-Watchdog-PreV4"]]=0) do={/system script add name="MPTM-Control-Watchdog-PreV4" policy=read,write,test source=[/system script get [find where name="MPTM-Control-Watchdog"] source]};
:if ([:len [/system script find where name="MPTM-V4-Read"]]=0) do={/system script add name="MPTM-V4-Read" policy=read,write,test source={:local result [:toarray ""]; :foreach rid in=[/routing route find where routing-table="MPTM-CONTROL" and ospf=yes and active=yes] do={ :local pfx [:tostr [/routing route get $rid dst-address]]; :if ([:pick $pfx 0 9]="10.250.1.") do={ :local sl [:find $pfx "/"]; :if ([:typeof $sl]="num") do={ :local tok [:tonum [:pick $pfx 9 $sl]]; :if (([:typeof $tok]="num")&&($tok>=0)&&($tok<128)&&([:pick $pfx ($sl+1) [:len $pfx]]="32")) do={ :if ([:typeof [:find $result $tok]]!="num") do={:set result ($result,$tok)} } } } }; :return $result}} else={/system script set [find where name="MPTM-V4-Read"] source={:local result [:toarray ""]; :foreach rid in=[/routing route find where routing-table="MPTM-CONTROL" and ospf=yes and active=yes] do={ :local pfx [:tostr [/routing route get $rid dst-address]]; :if ([:pick $pfx 0 9]="10.250.1.") do={ :local sl [:find $pfx "/"]; :if ([:typeof $sl]="num") do={ :local tok [:tonum [:pick $pfx 9 $sl]]; :if (([:typeof $tok]="num")&&($tok>=0)&&($tok<128)&&([:pick $pfx ($sl+1) [:len $pfx]]="32")) do={ :if ([:typeof [:find $result $tok]]!="num") do={:set result ($result,$tok)} } } } }; :return $result}};
:if ([:len [/system script find where name="MPTM-V4-Publish"]]=0) do={/system script add name="MPTM-V4-Publish" policy=read,write,test source={:local a $1; :local b $2; :local lanes {"BLACKHOLE";"SSTP";"IPSEC";"L2TPV3-IP";"GRE";"L2TPV2";"L2TPV3-UDP";"VXLAN"}; :local ids [:toarray ""]; :foreach tok in=($a,$b) do={ :if ($tok>=0) do={ :if (($tok<16)||($tok>=48)) do={:error "V4 UNPROTECTED TOKEN"}; :local nm ("MPTM-TXN-ACK-" . ($lanes->($tok/16)) . "-" . ($tok%16)); :local got [/ip address find where interface="mptm-ack-loopback" and comment=$nm]; :if ([:len $got]!=1) do={:error "V4 TOKEN NOT UNIQUE"}; :set ids ($ids,[:pick $got 0]) } }; :foreach aid in=$ids do={ :if ([/ip address get $aid disabled]=true) do={/ip address enable $aid} }; :foreach aid in=[/ip address find where interface="mptm-ack-loopback" and disabled=no] do={ :if ([:typeof [:find $ids $aid]]!="num") do={/ip address disable $aid} }; :return true}} else={/system script set [find where name="MPTM-V4-Publish"] source={:local a $1; :local b $2; :local lanes {"BLACKHOLE";"SSTP";"IPSEC";"L2TPV3-IP";"GRE";"L2TPV2";"L2TPV3-UDP";"VXLAN"}; :local ids [:toarray ""]; :foreach tok in=($a,$b) do={ :if ($tok>=0) do={ :if (($tok<16)||($tok>=48)) do={:error "V4 UNPROTECTED TOKEN"}; :local nm ("MPTM-TXN-ACK-" . ($lanes->($tok/16)) . "-" . ($tok%16)); :local got [/ip address find where interface="mptm-ack-loopback" and comment=$nm]; :if ([:len $got]!=1) do={:error "V4 TOKEN NOT UNIQUE"}; :set ids ($ids,[:pick $got 0]) } }; :foreach aid in=$ids do={ :if ([/ip address get $aid disabled]=true) do={/ip address enable $aid} }; :foreach aid in=[/ip address find where interface="mptm-ack-loopback" and disabled=no] do={ :if ([:typeof [:find $ids $aid]]!="num") do={/ip address disable $aid} }; :return true}};
:if ([:len [/system script find where name="MPTM-V4-Has"]]=0) do={/system script add name="MPTM-V4-Has" policy=read,write,test source={:local items $1; :local item $2; :return ([:typeof [:find $items $item]]="num")}} else={/system script set [find where name="MPTM-V4-Has"] source={:local items $1; :local item $2; :return ([:typeof [:find $items $item]]="num")}};
:if ([:len [/system script find where name="MPTM-V4-Next"]]=0) do={/system script add name="MPTM-V4-Next" policy=read,write,test source={:local tok $1; :return ((($tok/16)*16)+(($tok+1)%16))}} else={/system script set [find where name="MPTM-V4-Next"] source={:local tok $1; :return ((($tok/16)*16)+(($tok+1)%16))}};
:if ([:len [/system script find where name="MPTM-V4-Apply"]]=0) do={/system script add name="MPTM-V4-Apply" policy=read,write,test source={:local chosen $1; :if (($chosen!="SSTP")&&($chosen!="IPSEC")) do={:return false}; :local tunnels {"SSTP";"IPSEC";"L2TPV3-IP";"GRE";"L2TPV2";"L2TPV3-UDP";"VXLAN"}; :if ([:len [/ip route find where comment=("MPTM-RETURN-" . $chosen)]]!=1) do={:return false}; /ip route enable [find where comment="MPTM-RETURN-KILLSWITCH" and disabled=yes]; :foreach t in=$tunnels do={:if ($t!=$chosen) do={/ip route disable [find where comment=("MPTM-RETURN-" . $t) and disabled=no]}}; /ip route enable [find where comment=("MPTM-RETURN-" . $chosen) and disabled=yes]; :return true}} else={/system script set [find where name="MPTM-V4-Apply"] source={:local chosen $1; :if (($chosen!="SSTP")&&($chosen!="IPSEC")) do={:return false}; :local tunnels {"SSTP";"IPSEC";"L2TPV3-IP";"GRE";"L2TPV2";"L2TPV3-UDP";"VXLAN"}; :if ([:len [/ip route find where comment=("MPTM-RETURN-" . $chosen)]]!=1) do={:return false}; /ip route enable [find where comment="MPTM-RETURN-KILLSWITCH" and disabled=yes]; :foreach t in=$tunnels do={:if ($t!=$chosen) do={/ip route disable [find where comment=("MPTM-RETURN-" . $t) and disabled=no]}}; /ip route enable [find where comment=("MPTM-RETURN-" . $chosen) and disabled=yes]; :return true}};
:if ([:len [/system script find where name="MPTM-V4-Validate"]]=0) do={/system script add name="MPTM-V4-Validate" policy=read,write,test source={:local chosen $1; :if (($chosen!="SSTP")&&($chosen!="IPSEC")) do={:return false}; :local tunnels {"SSTP";"IPSEC";"L2TPV3-IP";"GRE";"L2TPV2";"L2TPV3-UDP";"VXLAN"}; :if ([:len [/ip route find where comment="MPTM-RETURN-KILLSWITCH" and disabled=no]]!=1) do={:return false}; :if ([:len [/ip route find where comment=("MPTM-RETURN-" . $chosen) and active=yes and disabled=no]]!=1) do={:return false}; :foreach t in=$tunnels do={:if ($t!=$chosen) do={:if ([:len [/ip route find where comment=("MPTM-RETURN-" . $t) and disabled=no]]!=0) do={:return false}}}; :return true}} else={/system script set [find where name="MPTM-V4-Validate"] source={:local chosen $1; :if (($chosen!="SSTP")&&($chosen!="IPSEC")) do={:return false}; :local tunnels {"SSTP";"IPSEC";"L2TPV3-IP";"GRE";"L2TPV2";"L2TPV3-UDP";"VXLAN"}; :if ([:len [/ip route find where comment="MPTM-RETURN-KILLSWITCH" and disabled=no]]!=1) do={:return false}; :if ([:len [/ip route find where comment=("MPTM-RETURN-" . $chosen) and active=yes and disabled=no]]!=1) do={:return false}; :foreach t in=$tunnels do={:if ($t!=$chosen) do={:if ([:len [/ip route find where comment=("MPTM-RETURN-" . $t) and disabled=no]]!=0) do={:return false}}}; :return true}};
:if ([:len [/system script find where name="MPTM-V4-Reset"]]=0) do={/system script add name="MPTM-V4-Reset" policy=read,write,test source={:local tunnels {"SSTP";"IPSEC";"L2TPV3-IP";"GRE";"L2TPV2";"L2TPV3-UDP";"VXLAN"}; /ip route enable [find where comment="MPTM-RETURN-KILLSWITCH" and disabled=yes]; :foreach t in=$tunnels do={/ip route disable [find where comment=("MPTM-RETURN-" . $t) and disabled=no]}; /ip address disable [find where interface="mptm-ack-loopback" and disabled=no]; :return true}} else={/system script set [find where name="MPTM-V4-Reset"] source={:local tunnels {"SSTP";"IPSEC";"L2TPV3-IP";"GRE";"L2TPV2";"L2TPV3-UDP";"VXLAN"}; /ip route enable [find where comment="MPTM-RETURN-KILLSWITCH" and disabled=yes]; :foreach t in=$tunnels do={/ip route disable [find where comment=("MPTM-RETURN-" . $t) and disabled=no]}; /ip address disable [find where interface="mptm-ack-loopback" and disabled=no]; :return true}};
:if ([:len [/system script find where name="MPTM-V4-Proof"]]=0) do={/system script add name="MPTM-V4-Proof" policy=read,write,test source={:local tok $1; :local ok false; :if (($tok<16)||($tok>=48)) do={:return false}; :local src [:toip ("10.250.2." . $tok)]; :local dst [:toip ("10.250.1." . $tok)]; :do { :local replies [/ping $dst src-address=$src count=1]; :if ($replies>0) do={:set ok true} } on-error={}; :return $ok}} else={/system script set [find where name="MPTM-V4-Proof"] source={:local tok $1; :local ok false; :if (($tok<16)||($tok>=48)) do={:return false}; :local src [:toip ("10.250.2." . $tok)]; :local dst [:toip ("10.250.1." . $tok)]; :do { :local replies [/ping $dst src-address=$src count=1]; :if ($replies>0) do={:set ok true} } on-error={}; :return $ok}};
:if ([:len [/routing rule find where comment="MPTM-V4-CONTROL-PROOF"]]=0) do={/routing rule add src-address=10.250.2.0/25 dst-address=10.250.1.0/25 action=lookup-only-in-table table=MPTM-CONTROL comment="MPTM-V4-CONTROL-PROOF"};
:if ([:len [/ip firewall nat find where comment="MPTM-V4-CONTROL-NO-NAT"]]=0) do={:local rows [/ip firewall nat find where chain=srcnat]; :if ([:len $rows]=0) do={/ip firewall nat add chain=srcnat action=accept protocol=icmp src-address=10.250.2.0/25 dst-address=10.250.1.0/25 comment="MPTM-V4-CONTROL-NO-NAT"} else={/ip firewall nat add chain=srcnat action=accept protocol=icmp src-address=10.250.2.0/25 dst-address=10.250.1.0/25 place-before=[:pick $rows 0] comment="MPTM-V4-CONTROL-NO-NAT"}};
:if ([:len [/ip firewall filter find where comment="MPTM-V4-PROOF-NO-WAN"]]=0) do={/ip firewall filter add chain=output action=drop protocol=icmp src-address=10.250.2.0/25 dst-address=10.250.1.0/25 out-interface=ether1 comment="MPTM-V4-PROOF-NO-WAN"};
/system script set [find where name="MPTM-Return-Worker"] source={:local readset [:parse [/system script get [find where name="MPTM-V4-Read"] source]];
:local pub [:parse [/system script get [find where name="MPTM-V4-Publish"] source]];
:local has [:parse [/system script get [find where name="MPTM-V4-Has"] source]];
:local nexttok [:parse [/system script get [find where name="MPTM-V4-Next"] source]];
:local apply [:parse [/system script get [find where name="MPTM-V4-Apply"] source]];
:local valid [:parse [/system script get [find where name="MPTM-V4-Validate"] source]];
:local reset [:parse [/system script get [find where name="MPTM-V4-Reset"] source]];
:local hb 0; :local chosen "BLACKHOLE"; :local committed -1; :local retired -1;
:local candidate -1; :local stable 0; :local quiet 0s; :local armed false; :local lastFresh 0s; :local lastGood 0s;
:local dummy [$reset]; :log info "MPTM V4 RETURN STARTED FAIL-CLOSED";
:do {
 :while (true) do={
  :local now [/system resource get uptime];
  :set hb (($hb+1)%64); :do {/ip firewall address-list add list=MPTM-Control-HB address=("127.0.0." . ($hb+1)) timeout=15s} on-error={};
  :local signals [$readset]; :local proposed -1; :local reason "";
  :if ($committed<0) do={
   :if ([:len $signals]=0) do={:if ($quiet=0s) do={:set quiet $now}; :if (($now-$quiet)>=18s) do={:set armed true}} else={:set quiet 0s};
   :if (($armed=true)&&([:len $signals]=1)) do={:local tok ($signals->0); :if (($tok>=16)&&($tok<48)) do={:set proposed $tok}}
  } else={
   :local compatible false;
   :if ([$has $signals $committed]) do={
    :if ([:len $signals]=1) do={
     :set compatible true;
     :if ($retired>=0) do={:set dummy [$pub $committed -1]; :set retired -1}
    };
    :if ([:len $signals]=2) do={
     :if (($retired>=0)&&([$has $signals $retired])) do={:set compatible true};
     :local nxt [$nexttok $committed];
     :if (($retired<0)&&([$has $signals $nxt])) do={:set compatible true; :set proposed $nxt}
    }
   };
   :if ($compatible=true) do={:set lastGood $now};
   :if (($now-$lastGood)>=12s) do={:set reason "SIGNAL_LOST_OR_CONFLICT"};
   :if (($now-$lastFresh)>=55s) do={:set reason "RETURN_LEASE_EXPIRED"};
   :if ([$valid $chosen]=false) do={:set reason "RETURN_ROUTE_INVALID"};
  };
  :if ([:len $reason]>0) do={
   :log warning ("MPTM V4 RETURN FAIL-CLOSED " . $reason . " token=" . $committed);
   :set dummy [$reset]; :set chosen "BLACKHOLE"; :set committed -1; :set retired -1; :set armed false; :set quiet 0s; :set candidate -1; :set stable 0
  } else={
   :if ($proposed>=0) do={
    :if ($candidate=$proposed) do={:set stable ($stable+1)} else={:set candidate $proposed; :set stable 1};
    :if ($stable>=3) do={
     :local ok true; :local target "SSTP"; :if ($proposed>=32) do={:set target "IPSEC"};
     :if ($committed<0) do={:set ok [$apply $target]; :delay 1s; :if ([$valid $target]=false) do={:set ok false}};
     :if (($committed>=0)&&($target!=$chosen)) do={:set ok false};
     :if ($ok=true) do={
      :set retired $committed; :set committed $proposed; :set dummy [$pub $committed $retired]; :set chosen $target;
      :set lastFresh [/system resource get uptime]; :set lastGood $lastFresh; :set candidate -1; :set stable 0;
      :log info ("MPTM V4 RETURN SELECTED=" . $chosen . " ACK=" . $committed)
     } else={
      :log error "MPTM V4 RETURN APPLY_FAILED"; :set dummy [$reset]; :set chosen "BLACKHOLE"; :set committed -1; :set retired -1; :set candidate -1; :set stable 0; :set quiet 0s; :set armed false
     }
    }
   } else={:set candidate -1; :set stable 0}
  };
  :delay 2s
 }
} on-error={:log error "MPTM V4 RETURN EXCEPTION"; :set dummy [$reset]}};
/system script set [find where name="MPTM-Control-Watchdog"] source={:local jobs [/system script job find where script="MPTM-Return-Worker"]; :if (([:len $jobs]!=1)||([:len [/ip firewall address-list find where list="MPTM-Control-HB"]]=0)) do={:delay 3s; :set jobs [/system script job find where script="MPTM-Return-Worker"]; :if (([:len $jobs]!=1)||([:len [/ip firewall address-list find where list="MPTM-Control-HB"]]=0)) do={:if ([:len $jobs]>0) do={/system script job remove $jobs}; :local reset [:parse [/system script get [find where name="MPTM-V4-Reset"] source]]; :local dummy [$reset]; :log warning "MPTM V4 WATCHDOG FAIL-CLOSED"}}};
:put "MPTM V4 STAGED - WORKERS DISABLED - DATA ROUTES UNCHANGED"
}
