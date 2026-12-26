# Re-creates the MPTM scripts and schedulers so the account that runs this becomes their owner.
# Run on a router, logged in as the account that will stay, BEFORE disabling or removing the old one.
# Export first. Syntax-checked only; the ownership move itself has not been tested.
:foreach n in={"MPTM-DB-Updater-V2";"MPTM-DB-Updater-V2-PreRecovery";"MPTM-DB-Publisher";"MPTM-IPsec-Guard";"MPTM-GH-Token"} do={
  :local i [/system script find where name=$n]
  :if ([:len $i] > 0) do={
    :local src [/system script get $i source]
    :local pol [/system script get $i policy]
    /system script remove $i
    /system script add name=$n policy=$pol source=$src
  }
}
:foreach n in={"MPTM-DB-Updater";"MPTM-DB-Publisher";"MPTM-IPsec-Guard"} do={
  :local i [/system scheduler find where name=$n]
  :if ([:len $i] > 0) do={
    :local ev [/system scheduler get $i on-event]
    :local iv [/system scheduler get $i interval]
    :local st [/system scheduler get $i start-time]
    :local pol [/system scheduler get $i policy]
    /system scheduler remove $i
    /system scheduler add name=$n on-event=$ev interval=$iv start-time=$st policy=$pol
  }
}
:foreach i in=[/system scheduler find where name~"^MPTM-"] do={:put ([/system scheduler get $i name] . " owner=" . [/system scheduler get $i owner])}
