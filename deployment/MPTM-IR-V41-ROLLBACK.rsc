{
:if ([/system identity get name]!="MPTM-IR") do={:error "WRONG ROUTER"};
:if ([:len [/system script find where name="MPTM-Master-Worker-PreV41"]]!=1) do={:error "V4 BACKUP NOT FOUND"};
/system script run MPTM-Safe-Static;
/system script set [find where name="MPTM-Master-Worker"] source=[/system script get [find where name="MPTM-Master-Worker-PreV41"] source];
:put "V4.1 ROLLED BACK - SAFE STATIC"
}
