# IR router: first load of the Iranian IP list (the updater refuses to start with fewer than 1000 entries).
# HTTPS checks need a CA bundle: upload cacert.pem (https://curl.se/ca/cacert.pem) and run
#   /certificate import file-name=cacert.pem passphrase=""
:if ([:len [/ip firewall address-list find where list="MPTM-DIRECT-ALLOWED"]]>0) do={:error "List already loaded"}
:local d ([/tool fetch url="https://raw.githubusercontent.com/Majid-Mahzarnia/MPTM-Database/main/iran-db.txt" check-certificate=yes output=user as-value]->"data")
:local pos 0
:while ($pos<[:len $d]) do={
  :local e [:find $d "\n" $pos]
  :if ([:typeof $e]="nil") do={:set e [:len $d]}
  :local ln [:pick $d $pos $e]
  :set pos ($e+1)
  :if (([:len $ln]>8) && ([:pick $ln 0 1]!="#")) do={/ip firewall address-list add list=MPTM-DIRECT-ALLOWED address=$ln comment=MPTM-IR-DB-MANAGED}
}
:put ("Loaded " . [:len [/ip firewall address-list find where list="MPTM-DIRECT-ALLOWED"]] . " networks")
