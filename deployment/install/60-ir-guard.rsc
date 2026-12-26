# MPTM-IPsec-Guard as installed on MPTM-IR on 2026-12-26.
# Falls back to SSTP on loss and returns after 5 healthy minutes. Scheduler runs do not keep globals,
# so the timer lives in timed address-list entries.
/system script add name=MPTM-IPsec-Guard policy=read,write,test source={
# Falls back to SSTP on loss; returns to IPsec after 5 minutes without trouble.
# State is kept in timed address-list entries: globals do not survive between scheduler runs.
:if ([/system resource get uptime] > 2m) do={
  :local d [/ip route get [find where comment="MPTM-FOREIGN-IPSEC"] distance]
  :if (($d = 5) || ($d = 15)) do={
    :local a [/ping 10.250.0.62 count=10 interval=500ms]
    :local b [/ping 8.8.8.8 src-address=10.250.0.61 count=10 interval=500ms]
    :local healthy (($a >= 9) && ($b >= 9))
    :if (($d = 5) || (!$healthy)) do={
      /ip firewall address-list remove [find where list="MPTM-GUARD-ARMED" or list="MPTM-GUARD-WAIT"]
    }
    :if (($d = 5) && (($a < 7) || ($b < 7))) do={
      /ip route set [find where comment="MPTM-FOREIGN-IPSEC" or comment="MPTM-HAPROXY-RETURN-IPSEC"] distance=15
      :log error ("MPTM-IPSEC-GUARD reverted to SSTP peer=" . $a . "/10 internet=" . $b . "/10")
    }
    :if (($d = 15) && $healthy) do={
      :if ([:len [/ip firewall address-list find where list="MPTM-GUARD-ARMED"]] = 0) do={
        /ip firewall address-list add list=MPTM-GUARD-ARMED address=127.0.0.2 timeout=30m
        /ip firewall address-list add list=MPTM-GUARD-WAIT address=127.0.0.2 timeout=5m
      } else={
        :if ([:len [/ip firewall address-list find where list="MPTM-GUARD-WAIT"]] = 0) do={
          /ip route set [find where comment="MPTM-FOREIGN-IPSEC" or comment="MPTM-HAPROXY-RETURN-IPSEC"] distance=5
          /ip firewall address-list remove [find where list="MPTM-GUARD-ARMED"]
          :log warning "MPTM-IPSEC-GUARD returned to IPsec after 5m healthy"
        }
      }
    }
  }
}
}
/system scheduler add name=MPTM-IPsec-Guard interval=10s policy=read,write,test on-event="/system script run MPTM-IPsec-Guard"
