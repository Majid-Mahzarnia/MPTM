# MPTM settings. Copy this file to env/, edit the copy, upload it to BOTH routers and import it FIRST.
# It holds passwords: never commit the edited copy, and delete it from the routers afterwards.
# The addresses below are documentation examples. Replace every value.
:global MptmIrPub "192.0.2.10"
:global MptmIrGw "192.0.2.1"
:global MptmUnPub "198.51.100.20"
:global MptmUnGw "198.51.100.1"
# IR interfaces and LAN
:global MptmWanIf "ether1"
:global MptmLanIf "ether2"
:global MptmLanNet "192.168.176.0/24"
:global MptmLanIp "192.168.176.254"
# UN Internet interface
:global MptmUnWanIf "ether1"
# Management: the public IP you connect from NOW, and the WinBox port you want
:global MptmAdminIp "203.0.113.5"
:global MptmWinbox "8291"
# Secrets: long and random, the same values on both routers
:global MptmIpsecSecret "CHANGE-ME"
:global MptmSstpPass "CHANGE-ME"
:global MptmL2tpPass "CHANGE-ME"
# DNS
:global MptmDnsIr1 "217.218.127.127"
:global MptmDnsIr2 "217.218.155.155"
