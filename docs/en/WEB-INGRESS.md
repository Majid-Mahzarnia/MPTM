<div dir="ltr" align="left">

[فارسی / Persian](../fa/WEB-INGRESS.md)

# Web ingress on the IR router (HAProxy)

Publishes LAN web servers through the Iran router. Added on 28 December 2026. It does not use the tunnels.
The HAProxy on the foreign router stays available and uses the same [haproxy.cfg](../../deployment/haproxy.cfg): moving a DNS record at the CDN back to it is enough to use it. Both publish 443 and 80. Unknown names are refused on both.

![Publishing web servers](../diagrams/web-en-2026-12.svg)

```
client -> CDN -> <WEB_IP>:443/80 (second public IP on IR) -> dst-nat -> HAProxy container 172.30.101.2:8443/8080 -> <BACKEND_IP>:443/80
```

## Why a second public IP
The SSTP server on IR already listens on TCP 443 of the main address. A dst-nat on that address would take over the tunnel port.

## Requirements
- A second public IP on `ether1`.
- RouterOS `container` package of the same version, and `container: yes` in `/system device-mode`. Installing the package needs a reboot: all traffic and tunnels stop for that time.
- A backup taken first.

## Commands (IR)
Replace `<WEB_IP>` and `<BACKEND_IP>`.

```routeros
/ip address add address=<WEB_IP>/24 interface=ether1
/interface veth add name=atlas-haproxy-veth address=172.30.101.2/24 gateway=172.30.101.1
/interface bridge add name=atlas-haproxy-bridge protocol-mode=none comment=ATLAS-HAPROXY
/interface bridge port add bridge=atlas-haproxy-bridge interface=atlas-haproxy-veth
/ip address add address=172.30.101.1/24 interface=atlas-haproxy-bridge comment=ATLAS-HAPROXY-GATEWAY
/ip firewall filter add chain=input in-interface=ether1 dst-address=<WEB_IP> connection-state=new action=drop comment=ATLAS-IP-PROTECT place-before=[find where comment="MGMT-ACL-DROP"]
/ip firewall filter add chain=forward src-address=172.30.101.0/24 out-interface=ether1 connection-state=new action=drop comment=ATLAS-HAPROXY-NO-WAN
/container mounts add name=ATLAS-HAPROXY-CONFIG src=/atlas-hap dst=/usr/local/etc/haproxy
/container config set registry-url=https://registry-1.docker.io tmpdir=atlas-container-tmp
/container add remote-image=library/haproxy:3.2-alpine interface=atlas-haproxy-veth root-dir=containers/atlas-haproxy mounts=ATLAS-HAPROXY-CONFIG workdir=/var/lib/haproxy hostname=haproxy logging=yes start-on-boot=yes comment=ATLAS-HAPROXY
```

1. When the image is imported, start the container once. It stops with "No such file", and RouterOS has now created `atlas-hap`.
2. Upload [haproxy.cfg](../../deployment/haproxy.cfg) as `atlas-hap/haproxy.cfg` and start the container again.
3. Test from the router: `/tool fetch url=https://172.30.101.2:8443/ check-certificate=no output=none`
4. Only then publish it:

```routeros
/ip firewall nat add chain=dstnat in-interface=ether1 dst-address=<WEB_IP> protocol=tcp dst-port=443 action=dst-nat to-addresses=172.30.101.2 to-ports=8443 comment=ATLAS-HTTPS
/ip firewall nat add chain=dstnat in-interface=ether1 dst-address=<WEB_IP> protocol=tcp dst-port=80 action=dst-nat to-addresses=172.30.101.2 to-ports=8080 comment=ATLAS-HTTP
```

## Add another server
Add its names and a `backend` pair with `use_backend` lines in `haproxy.cfg`, copy the file to both routers (`atlas-hap/` on IR, `haproxy-config/` on UN) and restart each container. No reboot.

## Known points
- Do not create the config folder over SFTP: it gets mode 0700 and HAProxy answers "Permission denied".
- The backend sees a router address, not the visitor. Take the visitor address from the CDN header.
- The image tag is not pinned to a digest.

## Rollback
Disable the two `ATLAS-HTTP*` NAT rules, or point the DNS records at the foreign router again.

</div>
