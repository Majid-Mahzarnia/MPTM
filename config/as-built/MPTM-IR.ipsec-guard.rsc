# MPTM-IPsec-Guard as installed on MPTM-IR on 2026-12-26.
# Returns to SSTP (one way) when the IPsec lane loses more than 3 of 10 probes.
/system script add name=MPTM-IPsec-Guard policy=read,write,test source={
:if ([/ip route get [find where comment="MPTM-FOREIGN-IPSEC"] distance] = 5) do={
  :local a [/ping 10.250.0.62 count=10 interval=500ms]
  :local b [/ping 8.8.8.8 src-address=10.250.0.61 count=10 interval=500ms]
  :if (($a < 7) || ($b < 7)) do={
    /ip route set [find where comment="MPTM-FOREIGN-IPSEC" or comment="MPTM-HAPROXY-RETURN-IPSEC"] distance=15
    :log error ("MPTM-IPSEC-GUARD reverted to SSTP peer=" . $a . "/10 internet=" . $b . "/10")
  }
}
}
/system scheduler add name=MPTM-IPsec-Guard interval=10s policy=read,write,test on-event="/system script run MPTM-IPsec-Guard"
