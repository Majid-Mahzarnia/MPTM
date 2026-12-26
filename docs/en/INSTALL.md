# Installation and setup

This guide rebuilds the 2026-12-26 design on two MikroTik routers. It was written from the running
configuration; **it has not been replayed on clean routers**, so test it in a lab first.

Addresses are examples: `192.0.2.10` = Iran public IP, `198.51.100.20` = foreign public IP.
Keep your real values in `env/` (see [env.example](../../env.example/README.md)).
The full reference is in [config/as-built](../../config/as-built/). Do not import those files as-is.

## 0. Before you start

- RouterOS 7 on both, **version 7.23.6 or later** (see the [attack analysis](../security/ATTACK-ANALYSIS-2026-12-26.md)).
- Console access to both VMs. Without it a firewall mistake cannot be undone.
- IR: `ether1` = Internet, `ether2` = LAN (`192.168.176.254/24`). UN: `ether1` = Internet.
- Use Safe Mode (Ctrl+X) for every firewall or route change.
- Take `/export file=before` and copy it off the router.

## 1. Management access first

```routeros
/import trusted-ips.rsc
# check that your current address is in the list, then:
/ip firewall filter add chain=input protocol=tcp dst-port=22,8291 connection-state=new src-address-list=!MGMT-TRUSTED action=drop comment=MGMT-ACL-DROP
/ip service disable telnet,ftp,www,api,api-ssl
/tool bandwidth-server set enabled=no
/ipv6 settings set disable-ipv6=yes
```

## 2. Lane 1: IPsec + GRE (IR side; mirror it on UN)

```routeros
/interface bridge add name=mptm-ipsec-loopback protocol-mode=none
/ip address add address=10.250.0.33/32 interface=mptm-ipsec-loopback
/ip ipsec profile add name=mptm-ipsec hash-algorithm=sha256 enc-algorithm=aes-128 dh-group=modp2048 lifetime=8h dpd-interval=10s dpd-maximum-failures=3
/ip ipsec proposal add name=mptm-ipsec enc-algorithms=aes-128-gcm auth-algorithms="" pfs-group=modp2048
/ip ipsec peer add name=mptm-ipsec address=198.51.100.20/32 local-address=192.0.2.10 exchange-mode=ike2 passive=yes profile=mptm-ipsec
/ip ipsec identity add peer=mptm-ipsec secret="<long random secret>"
/ip ipsec policy add peer=mptm-ipsec tunnel=yes src-address=10.250.0.33/32 dst-address=10.250.0.34/32 proposal=mptm-ipsec
/ip route add dst-address=10.250.0.34/32 gateway=192.0.2.1 comment=MPTM-IPSEC-ENDPOINT-ROUTE
/interface gre add name=mptm-ipsec-gre local-address=10.250.0.33 remote-address=10.250.0.34 mtu=1420 keepalive=1s,3 allow-fast-path=no
/ip address add address=10.250.0.61/30 interface=mptm-ipsec-gre
/ip firewall filter add chain=output protocol=gre src-address=10.250.0.33 dst-address=10.250.0.34 ipsec-policy=out,none action=drop comment=MPTM-IPSEC-GRE-NO-LEAK
```

IR must also exempt the inner GRE from NAT, **above** any masquerade rule:

```routeros
/ip firewall nat add chain=srcnat action=accept protocol=gre src-address=10.250.0.33 dst-address=10.250.0.34 comment=MPTM-IPSEC-GRE-NO-NAT place-before=0
```

On UN: swap the addresses, omit `passive=yes`, use `.34` and `.62`.

## 3. Lanes 2 to 4

| Lane | IR | UN | Tunnel addresses (IR / UN) |
| --- | --- | --- | --- |
| SSTP | server with certificate, TLS 1.2, PFS | client, `verify-server-certificate=yes` | 10.250.0.45 / .46 |
| GRE | `/interface gre` | `/interface gre` | 10.250.0.5 / .6 |
| L2TPv3-IP | L2TP server, circuit id `MPTM-V3` | L2TP client, `l2tp-proto-version=l2tpv3-ip` | 10.250.0.53 / .54 |

Exact commands for each are in the as-built files. Use a different strong password per PPP secret
and set `caller-id` to the foreign public IP. GRE and L2TPv3-IP are **not encrypted**.

Then allow the tunnel ports on IR only from UN (`MPTM-TUN-ACL` rules in the as-built file).

## 4. Routing and split (IR)

```routeros
/routing table add name=FOREIGN fib
/ip route add routing-table=FOREIGN dst-address=0.0.0.0/0 gateway=10.250.0.62@main distance=5 check-gateway=ping comment=MPTM-FOREIGN-IPSEC
/ip route add routing-table=FOREIGN dst-address=0.0.0.0/0 gateway=10.250.0.46@main distance=10 check-gateway=ping comment=MPTM-FOREIGN-SSTP
/ip route add routing-table=FOREIGN dst-address=0.0.0.0/0 gateway=10.250.0.6@main distance=30 check-gateway=ping comment=MPTM-FOREIGN-GRE
/ip route add routing-table=FOREIGN dst-address=0.0.0.0/0 gateway=10.250.0.54@main distance=40 check-gateway=ping comment=MPTM-FOREIGN-L2TPV3-IP
/ip route add routing-table=FOREIGN dst-address=0.0.0.0/0 blackhole distance=254 comment=MPTM-FOREIGN-KILLSWITCH
```

Add the `MPTM-SPLIT-*` mangle, `MPTM-GUARD-*` filter and `MPTM-SPLIT-NAT-*` NAT rules **in the order
shown in the as-built file**. UN needs the return routes `MPTM-RETURN-*` to the LAN, a blackhole, and one source NAT rule.

## 5. DNS

```routeros
/ip dns set servers=1.1.1.1,1.0.0.1 allow-remote-requests=yes
/ip dns static add type=FWD regexp="(^|\\.)ir\$" forward-to=217.218.127.127 address-list=MPTM-MANUAL-DIRECT comment=MPTM-DNS-IR-ZONE
/ip firewall filter add chain=input protocol=udp dst-port=53 in-interface=!ether2 action=drop
/ip firewall filter add chain=input protocol=tcp dst-port=53 in-interface=!ether2 action=drop
```

Add the `MPTM-DNS-*` routing rules so foreign resolvers use table `FOREIGN` and Iranian ones use `main`.

## 6. Guard, IP list, publisher

- Guard: import [IR](../../config/as-built/MPTM-IR.ipsec-guard.rsc) / [UN](../../config/as-built/MPTM-UN.ipsec-guard.rsc)
  (needs the `MPTM-PROBE-IPSEC` table, route and rule on IR).
- IP list updater: script `MPTM-DB-Updater-V2`, every 6 hours; it combines two public sources and publishes
  to `MPTM-IR-DB` lists with a last-known-good copy. See the as-built export and the
  [recovery block](../../config/as-built/MPTM-IR.db-recovery.rsc).
- Publisher: [script](../../config/as-built/MPTM-IR.db-publisher.rsc). Change the repository name, create a
  fine-grained GitHub token limited to that repository (Contents: read and write), and store it **only on the router**:
  `/system script add name=MPTM-GH-Token source=":return \"<token>\""`. Router logs may show script text; restrict log access.

## 7. Optional: HAProxy container on UN

SNI pass-through from the foreign port 443 to two LAN servers: [haproxy.cfg](../../deployment/haproxy.cfg).
Replace the `.invalid` names privately.

## 8. Verify

| Check | Expected |
| --- | --- |
| `/ip route print where routing-table=FOREIGN` | IPsec route active |
| `/ip ipsec active-peers print` | established |
| From a LAN PC: `nslookup -type=txt o-o.myaddr.l.google.com ns1.google.com` | foreign public IP |
| Disable the IPsec GRE interface for a moment | SSTP route becomes active |
| Disable every tunnel | foreign traffic stops; it does not leave through Iran |

Run the failure tests only with console access.
