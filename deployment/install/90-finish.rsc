# Both routers, last: keep the management rule and remove the secrets from memory and disk.
/system scheduler remove [find where name="MPTM-ROLLBACK"]
/ip firewall filter enable [find where comment="MGMT-ACL-DROP"]
/system script environment remove [find where name~"^Mptm"]
/file remove [find where name~"00-settings"]
/system backup save name=mptm-installed
:put "MPTM finished"
