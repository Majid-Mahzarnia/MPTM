# V4.1 IR only: validate local health state, then replace stopped Master Worker.
{
:if ([/system identity get name]!="MPTM-IR") do={:error "WRONG ROUTER"};
:foreach nm in={"MPTM-Master-Worker";"MPTM-Control-Watchdog";"MPTM-Activation-Rollback";"MPTM-Static-Watchdog"} do={:if ([:len [/system scheduler find where name=$nm]]!=1) do={:error ("SCHEDULER NOT UNIQUE " . $nm)}; :if ([:len [/system scheduler find where name=$nm and disabled=no]]!=0) do={:error ("STOP SCHEDULER " . $nm)}};
:if ([:len [/system script job find where script="MPTM-Master-Worker"]]!=0) do={:error "WORKER RUNNING"};
:if ([:len [/system script find where name="MPTM-Master-Worker"]]!=1) do={:error "MASTER NOT UNIQUE"};
:if ([:len [/system script find where name="MPTM-Master-Worker-PreV41"]]!=0) do={:error "BACKUP EXISTS; DO NOT REPEAT STAGE"};
:foreach nm in={"MPTM-HEALTH-SSTP";"MPTM-INTERNET-SSTP";"MPTM-HEALTH-IPSEC";"MPTM-INTERNET-IPSEC"} do={:if ([:len [/tool netwatch find where name=$nm]]!=1) do={:error ("PROBE NOT UNIQUE " . $nm)}};
:foreach nm in={"MPTM-FOREIGN-KILLSWITCH";"MPTM-HAPROXY-KILLSWITCH"} do={:if ([:len [/ip route find where comment=$nm and disabled=no]]!=1) do={:error ("KILLSWITCH NOT ENABLED " . $nm)}};
:if ([:len [/ip route find where comment="MPTM-FOREIGN-SSTP" and active=yes]]!=1) do={:error "SAFE STATIC SSTP NOT ACTIVE"};
:local before [/system script get [find where name="MPTM-Master-Worker"] source];
:if ([:typeof [:find $before "MPTM-Health-Select"]]!="num") do={:error "UNEXPECTED MASTER SOURCE"};
:if ([:typeof [:find $before "MPTM V4 MASTER STARTED FAIL-CLOSED"]]!="num") do={:error "NOT V4 MASTER"};
:put "V4.1 HEALTH PRECHECK - DATA ROUTES UNCHANGED";
:local sstLast -1; :local sstInetLast -1; :local sstGood 0; :local sstBad 0; :local sstFresh 0s; :local sstInetFresh 0s; :local sstEligible false;
:local ipsLast -1; :local ipsInetLast -1; :local ipsGood 0; :local ipsBad 0; :local ipsFresh 0s; :local ipsInetFresh 0s; :local ipsEligible false;
:local selectedOK false;
:for j from=1 to=16 do={
 :local now [/system resource get uptime];

  :local sstH [/tool netwatch find where name="MPTM-HEALTH-SSTP"];
  :local sstP [/tool netwatch find where name="MPTM-INTERNET-SSTP"];
  :if (([:len $sstH]=1)&&([:len $sstP]=1)) do={
   :local sstN [/tool netwatch get $sstH done-tests];
   :local sstPN [/tool netwatch get $sstP done-tests];
   :if ($sstPN!=$sstInetLast) do={:set sstInetLast $sstPN; :set sstInetFresh $now};
   :if (($sstN<$sstLast)||($sstN>($sstLast+1))) do={:set sstEligible false; :set sstGood 0; :set sstBad 0};
   :if ($sstN!=$sstLast) do={
    :set sstLast $sstN; :set sstFresh $now;
    :if (([/tool netwatch get $sstH status]="up")&&([/tool netwatch get $sstP status]="up")&&($sstN>0)&&($sstPN>0)&&([/tool netwatch get $sstH loss-percent]<=200)&&([/tool netwatch get $sstH rtt-avg]<=250ms)&&([/tool netwatch get $sstP rtt-avg]<=300ms)) do={
     :set sstBad 0; :if ($sstGood<3) do={:set sstGood ($sstGood+1)}; :if ($sstGood>=3) do={:set sstEligible true}
    } else={
     :set sstGood 0; :if ($sstBad<2) do={:set sstBad ($sstBad+1)}; :if ($sstBad>=2) do={:set sstEligible false}
    }
   };
   :if ((($now-$sstFresh)>=15s)||(($now-$sstInetFresh)>=45s)||([/tool netwatch get $sstH disabled]=true)||([/tool netwatch get $sstP disabled]=true)) do={:set sstEligible false; :set sstGood 0; :set sstBad 0}
  } else={:set sstEligible false; :set sstGood 0; :set sstBad 0};

  :local ipsH [/tool netwatch find where name="MPTM-HEALTH-IPSEC"];
  :local ipsP [/tool netwatch find where name="MPTM-INTERNET-IPSEC"];
  :if (([:len $ipsH]=1)&&([:len $ipsP]=1)) do={
   :local ipsN [/tool netwatch get $ipsH done-tests];
   :local ipsPN [/tool netwatch get $ipsP done-tests];
   :if ($ipsPN!=$ipsInetLast) do={:set ipsInetLast $ipsPN; :set ipsInetFresh $now};
   :if (($ipsN<$ipsLast)||($ipsN>($ipsLast+1))) do={:set ipsEligible false; :set ipsGood 0; :set ipsBad 0};
   :if ($ipsN!=$ipsLast) do={
    :set ipsLast $ipsN; :set ipsFresh $now;
    :if (([/tool netwatch get $ipsH status]="up")&&([/tool netwatch get $ipsP status]="up")&&($ipsN>0)&&($ipsPN>0)&&([/tool netwatch get $ipsH loss-percent]<=200)&&([/tool netwatch get $ipsH rtt-avg]<=250ms)&&([/tool netwatch get $ipsP rtt-avg]<=300ms)) do={
     :set ipsBad 0; :if ($ipsGood<3) do={:set ipsGood ($ipsGood+1)}; :if ($ipsGood>=3) do={:set ipsEligible true}
    } else={
     :set ipsGood 0; :if ($ipsBad<2) do={:set ipsBad ($ipsBad+1)}; :if ($ipsBad>=2) do={:set ipsEligible false}
    }
   };
   :if ((($now-$ipsFresh)>=15s)||(($now-$ipsInetFresh)>=45s)||([/tool netwatch get $ipsH disabled]=true)||([/tool netwatch get $ipsP disabled]=true)) do={:set ipsEligible false; :set ipsGood 0; :set ipsBad 0}
  } else={:set ipsEligible false; :set ipsGood 0; :set ipsBad 0};

  :local desired "BLACKHOLE";
  :if ($sstEligible=true) do={:set desired "SSTP"} else={:if ($ipsEligible=true) do={:set desired "IPSEC"}};

 :set selectedOK ($desired="SSTP");
 :put ("TEST " . $j . " SELECTED=" . $desired . " SSTP-GOOD=" . $sstGood . " IPSEC-GOOD=" . $ipsGood);
 :delay 2s
};
:if ($selectedOK=false) do={:error "HEALTH PRECHECK FAILED - NOTHING CHANGED"};
:put "LOCAL HEALTH PRECHECK PASS";

/system script add name="MPTM-Master-Worker-PreV41" policy=read,write,test source=$before;
/system script set [find where name="MPTM-Master-Worker"] source={:local readset [:parse [/system script get [find where name="MPTM-V4-Read"] source]];
:local pub [:parse [/system script get [find where name="MPTM-V4-Publish"] source]];
:local has [:parse [/system script get [find where name="MPTM-V4-Has"] source]];
:local nexttok [:parse [/system script get [find where name="MPTM-V4-Next"] source]];
:local apply [:parse [/system script get [find where name="MPTM-V4-Apply"] source]];
:local valid [:parse [/system script get [find where name="MPTM-V4-Validate"] source]];
:local reset [:parse [/system script get [find where name="MPTM-V4-Reset"] source]];
:local sstLast -1; :local sstInetLast -1; :local sstGood 0; :local sstBad 0; :local sstFresh 0s; :local sstInetFresh 0s; :local sstEligible false;
:local ipsLast -1; :local ipsInetLast -1; :local ipsGood 0; :local ipsBad 0; :local ipsFresh 0s; :local ipsInetFresh 0s; :local ipsEligible false;
:local lastHealth "INIT";
:local proof [:parse [/system script get [find where name="MPTM-V4-Proof"] source]];
:local hb 0; :local chosen "BLACKHOLE"; :local requested "BLACKHOLE";
:local committed -1; :local trial -1; :local retired -1; :local seq 0;
:local quiet 0s; :local sent 0s; :local confirmed 0s; :local seen 0s; :local stable 0; :local lastProbe 0s; :local lastProof 0s;
:local dummy [$reset]; :log info "MPTM V4 MASTER STARTED FAIL-CLOSED";
:do {
 :while (true) do={
  :local now [/system resource get uptime];
  :set hb (($hb+1)%64); :do {/ip firewall address-list add list=MPTM-Control-HB address=("127.0.0." . ($hb+1)) timeout=15s} on-error={};
  
  :local sstH [/tool netwatch find where name="MPTM-HEALTH-SSTP"];
  :local sstP [/tool netwatch find where name="MPTM-INTERNET-SSTP"];
  :if (([:len $sstH]=1)&&([:len $sstP]=1)) do={
   :local sstN [/tool netwatch get $sstH done-tests];
   :local sstPN [/tool netwatch get $sstP done-tests];
   :if ($sstPN!=$sstInetLast) do={:set sstInetLast $sstPN; :set sstInetFresh $now};
   :if (($sstN<$sstLast)||($sstN>($sstLast+1))) do={:set sstEligible false; :set sstGood 0; :set sstBad 0};
   :if ($sstN!=$sstLast) do={
    :set sstLast $sstN; :set sstFresh $now;
    :if (([/tool netwatch get $sstH status]="up")&&([/tool netwatch get $sstP status]="up")&&($sstN>0)&&($sstPN>0)&&([/tool netwatch get $sstH loss-percent]<=200)&&([/tool netwatch get $sstH rtt-avg]<=250ms)&&([/tool netwatch get $sstP rtt-avg]<=300ms)) do={
     :set sstBad 0; :if ($sstGood<3) do={:set sstGood ($sstGood+1)}; :if ($sstGood>=3) do={:set sstEligible true}
    } else={
     :set sstGood 0; :if ($sstBad<2) do={:set sstBad ($sstBad+1)}; :if ($sstBad>=2) do={:set sstEligible false}
    }
   };
   :if ((($now-$sstFresh)>=15s)||(($now-$sstInetFresh)>=45s)||([/tool netwatch get $sstH disabled]=true)||([/tool netwatch get $sstP disabled]=true)) do={:set sstEligible false; :set sstGood 0; :set sstBad 0}
  } else={:set sstEligible false; :set sstGood 0; :set sstBad 0};

  :local ipsH [/tool netwatch find where name="MPTM-HEALTH-IPSEC"];
  :local ipsP [/tool netwatch find where name="MPTM-INTERNET-IPSEC"];
  :if (([:len $ipsH]=1)&&([:len $ipsP]=1)) do={
   :local ipsN [/tool netwatch get $ipsH done-tests];
   :local ipsPN [/tool netwatch get $ipsP done-tests];
   :if ($ipsPN!=$ipsInetLast) do={:set ipsInetLast $ipsPN; :set ipsInetFresh $now};
   :if (($ipsN<$ipsLast)||($ipsN>($ipsLast+1))) do={:set ipsEligible false; :set ipsGood 0; :set ipsBad 0};
   :if ($ipsN!=$ipsLast) do={
    :set ipsLast $ipsN; :set ipsFresh $now;
    :if (([/tool netwatch get $ipsH status]="up")&&([/tool netwatch get $ipsP status]="up")&&($ipsN>0)&&($ipsPN>0)&&([/tool netwatch get $ipsH loss-percent]<=200)&&([/tool netwatch get $ipsH rtt-avg]<=250ms)&&([/tool netwatch get $ipsP rtt-avg]<=300ms)) do={
     :set ipsBad 0; :if ($ipsGood<3) do={:set ipsGood ($ipsGood+1)}; :if ($ipsGood>=3) do={:set ipsEligible true}
    } else={
     :set ipsGood 0; :if ($ipsBad<2) do={:set ipsBad ($ipsBad+1)}; :if ($ipsBad>=2) do={:set ipsEligible false}
    }
   };
   :if ((($now-$ipsFresh)>=15s)||(($now-$ipsInetFresh)>=45s)||([/tool netwatch get $ipsH disabled]=true)||([/tool netwatch get $ipsP disabled]=true)) do={:set ipsEligible false; :set ipsGood 0; :set ipsBad 0}
  } else={:set ipsEligible false; :set ipsGood 0; :set ipsBad 0};

  :local desired "BLACKHOLE";
  :if ($sstEligible=true) do={:set desired "SSTP"} else={:if ($ipsEligible=true) do={:set desired "IPSEC"}};

  :if ($desired!=$lastHealth) do={:log info ("MPTM V4.1 HEALTH=" . $desired . " SSTP-GOOD=" . $sstGood . " IPSEC-GOOD=" . $ipsGood); :set lastHealth $desired};

  :local acks [$readset]; :local reason "";
  :if ($committed>=0) do={
   :if ($chosen!=$desired) do={:set reason "HEALTH_CHANGED"};
   :if ([$valid $chosen]=false) do={:set reason "ROUTE_INVALID"};
   :if (($now-$confirmed)>=40s) do={:set reason "ACK_EXPIRED"}; :if (($now-$lastProbe)>=4s) do={:set lastProbe $now; :if (([$has $acks $committed])&&([$proof $committed])) do={:set lastProof [/system resource get uptime]} else={:if (($trial>=0)&&([$has $acks $trial])&&([$proof $trial])) do={:set lastProof [/system resource get uptime]}}}; :if (($now-$lastProof)>=12s) do={:set reason "ACK_LIVE_PROOF_LOST"};
   :if (([$has $acks $committed])||(($trial>=0)&&([$has $acks $trial]))) do={:set seen $now};
   :if (($now-$seen)>=12s) do={:set reason "ACK_SIGNAL_LOST"};
  };
  :if ($trial>=0) do={
   :if ($desired!=$requested) do={:set reason "PENDING_HEALTH_CHANGED"};
   :if (($now-$sent)>=22s) do={:set reason "ACK_TIMEOUT"};
  };
  :if ([:len $reason]>0) do={
   :log warning ("MPTM V4 FAIL-CLOSED " . $reason . " selected=" . $chosen . " desired=" . $desired . " ack-age=" . ($now-$confirmed) . " token=" . $committed . " pending=" . $trial);
   :set dummy [$reset]; :set chosen "BLACKHOLE"; :set requested "BLACKHOLE"; :set committed -1; :set trial -1; :set retired -1; :set quiet 0s; :set stable 0;
  } else={
   :if ($trial>=0) do={
    :local match [$has $acks $trial]; :local compatible true;
    :foreach q in=$acks do={:if (($q!=$trial)&&($q!=$committed)) do={:set compatible false}};
    :if (($match=true)&&($compatible=true)) do={
     :if ([$proof $trial]=true) do={:set stable ($stable+1)} else={:set stable 0}
    } else={:set stable 0};
    :if ($stable>=3) do={
     :local ok true;
     :if ($committed<0) do={:set ok [$apply $requested]; :delay 1s; :if ([$valid $requested]=false) do={:set ok false}};
     :if ($ok=true) do={
      :set retired $committed; :set committed $trial; :set seq ($committed%16); :set trial -1; :set dummy [$pub $committed -1]; :set chosen $requested;
      :set confirmed [/system resource get uptime]; :set seen $confirmed; :set lastProof $confirmed; :set lastProbe $confirmed; :set stable 0;
      :log info ("MPTM V4 ACTIVE=" . $chosen . " ACK=" . $committed);
     } else={
      :log error "MPTM V4 APPLY_OR_VALIDATE_FAILED"; :set dummy [$reset]; :set chosen "BLACKHOLE"; :set committed -1; :set trial -1; :set retired -1; :set quiet 0s; :set stable 0
     }
    }
   } else={
    :if ($committed<0) do={
     :if ([:len $acks]=0) do={:if ($quiet=0s) do={:set quiet $now}} else={:set quiet 0s};
     :if (($quiet>0s)&&(($now-$quiet)>=25s)&&($desired!="BLACKHOLE")) do={
      :set seq (($seq+1)%16); :local base 16; :if ($desired="IPSEC") do={:set base 32};
      :set requested $desired; :set trial ($base+$seq); :set stable 0;
      :if ([$has $acks $trial]=true) do={:error "V4 INITIAL ACK NOT ABSENT"};
      :set dummy [$pub $trial -1]; :set sent [/system resource get uptime]; :log info ("MPTM V4 REQUEST=" . $trial)
     }
    } else={
     :if (($retired>=0)&&([$has $acks $retired]=false)) do={:set retired -1};
     :if ((($now-$confirmed)>=12s)&&($retired<0)&&([:len $acks]=1)&&([$has $acks $committed])) do={
      :local candidate [$nexttok $committed];
      :if ([$has $acks $candidate]=false) do={
       :set requested $chosen; :set trial $candidate; :set stable 0; :set dummy [$pub $committed $trial];
       :set sent [/system resource get uptime]; :log info ("MPTM V4 RENEW " . $committed . "->" . $trial)
      }
     }
    }
   }
  };
  :delay 2s
 }
} on-error={:log error "MPTM V4 MASTER EXCEPTION"; :set dummy [$reset]}};
:put "V4.1 STAGED - WORKERS DISABLED - DATA ROUTES UNCHANGED"
}
