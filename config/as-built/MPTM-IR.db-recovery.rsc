# Recovery block inserted into MPTM-DB-Updater-V2 (replaces the UNFINISHED TRANSACTION stop). 2026-12-26.
:if (([:len [/ip firewall address-list find where list=$stage]]>0)||([:len [/ip firewall address-list find where list=$nextLkg]]>0)) do={
  :log warning "MPTM DB: recovering unfinished transaction"
  :if ([:len [/ip firewall address-list find where list=$stage]]>0) do={
    :foreach rid in=[/ip firewall address-list find where list=$lkg] do={
      :local ad [/ip firewall address-list get $rid address]
      :if ([:len [/ip firewall address-list find where list=$target and address=$ad]]=0) do={ /ip firewall address-list add list=$target address=$ad comment=MPTM-IR-DB-MANAGED }
    }
  }
  :if ([:len [/ip firewall address-list find where list=$nextLkg]]>0) do={ /ip firewall address-list remove [find where list=$lkg] }
  /ip firewall address-list remove [find where list=$stage]
  /ip firewall address-list remove [find where list=$nextLkg]
}
