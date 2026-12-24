{
:if ([/system identity get name]!="MPTM-UN") do={:error "WRONG ROUTER"};
:if ([:len [/system script find where name="MPTM-Return-Worker-PreV4"]]!=1) do={:error "V4 NOT STAGED"};
:if ([:len [/system script find where name="MPTM-V4-Reset"]]!=1) do={:error "V4 NOT STAGED"};
:if ([:len [/system scheduler find where name="MPTM-Return-Worker" and disabled=no]]!=0) do={:error "WORKER ALREADY ENABLED"};
:local now [:totime [/system clock get time]]; :if ($now>23:50:00) do={:error "RETRY AFTER MIDNIGHT"};
/system scheduler set [find where name="MPTM-Activation-Rollback"] start-date=[/system clock get date] start-time=($now+8m) disabled=no;
:if ([:len [/system scheduler find where name="MPTM-Activation-Rollback" and disabled=no]]!=1) do={:error "ROLLBACK NOT ARMED"};
/system scheduler print detail where name="MPTM-Activation-Rollback";
/system scheduler disable [find where name="MPTM-Static-Watchdog"];
/ip firewall address-list remove [find where list="MPTM-Control-HB"];
/system scheduler enable [find where name="MPTM-Return-Worker"];
:delay 6s;
/system scheduler enable [find where name="MPTM-Control-Watchdog"];
:put "V4 ACTIVE TRIAL STARTED - ROLLBACK ARMED"
}
