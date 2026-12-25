# Publishes the active list to MPTM-Database. The token lives only on the router, in script MPTM-GH-Token.
/system script add name=MPTM-DB-Publisher policy=ftp,read,write,test dont-require-permissions=no source={
:if ([/system identity get name]!="MPTM-IR") do={:error "WRONG ROUTER"}
:local api "https://api.github.com/repos/Majid-Mahzarnia/MPTM-Database"
:local ids [/ip firewall address-list find where list="MPTM-DIRECT-ALLOWED"]
:if ([:len $ids]<1000) do={:error "ACTIVE DB INVALID"}
:local m [:toarray ""]
:foreach i in=$ids do={
  :local s [:tostr [/ip firewall address-list get $i address]]
  :if ([:typeof [:find $s "/"]]="nil") do={:set s ($s . "/32")}
  :local ip [:pick $s 0 [:find $s "/"]]
  :local num 0
  :local k 0
  :for j from=1 to=4 do={
    :local q [:find $ip "." ($k-1)]
    :if ($j=4) do={:set q [:len $ip]}
    :set num ($num*256+[:tonum [:pick $ip $k $q]])
    :set k ($q+1)
  }
  :set ($m->("k" . (10000000000+$num))) $s
}
:local body ""
:foreach v in=$m do={:set body ($body . $v . "\n")}
:local remote ([/tool fetch url="https://raw.githubusercontent.com/Majid-Mahzarnia/MPTM-Database/main/iran-db.txt" check-certificate=yes output=user as-value]->"data")
:if ($remote=$body) do={
  :put "PUBLISH: unchanged"
} else={
  :if ([:len [/system script find where name="MPTM-GH-Token"]]=0) do={:log warning "MPTM DB publish: list changed but no token"; :error "NO TOKEN"}
  :local tk [:parse [/system script get [find where name="MPTM-GH-Token"] source]]
  :local hdr ("Authorization: Bearer " . [$tk] . ",User-Agent: MPTM-router,Content-Type: application/json")
  :local tree ([/tool fetch url=($api . "/git/trees/main") http-header-field=$hdr check-certificate=yes output=user as-value]->"data")
  :local p [:find $tree "\"iran-db.txt\""]
  :if ([:typeof $p]!="num") do={:error "FILE NOT FOUND"}
  :local h [:find $tree "\"sha\":" $p]
  :local b ([:find $tree "\"" ($h+6)]+1)
  :local sha [:pick $tree $b ($b+40)]
  :local json ("{\"message\":\"data: update from MPTM-IR\",\"branch\":\"main\",\"sha\":\"" . $sha . "\",\"content\":\"" . [:convert $body to=base64] . "\"}")
  /tool fetch url=($api . "/contents/iran-db.txt") http-method=put http-header-field=$hdr http-data=$json check-certificate=yes output=none
  :log info "MPTM DB published to GitHub"
  :put "PUBLISH: updated"
}
}
/system scheduler add name=MPTM-DB-Publisher start-time=01:20:00 interval=6h policy=ftp,read,write,test on-event="/system script run MPTM-DB-Publisher"
