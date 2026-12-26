# Manual installation (no AI)

To install with an AI assistant see [AI-INSTALL](../AI-INSTALL.md). Both methods run the same files.

> **Test status:** the design runs on two real routers, but these install templates have **not yet been run on clean routers**. Try them in a lab (two CHR VMs) first. The pictures are drawings, not screenshots.

## Requirements

- Two RouterOS 7 routers (**7.23.6 or later**) without default configuration, each with a public IP. The Iranian one has two interfaces (Internet and LAN).
- IP address and default route already set; both reach the Internet.
- Console access (VM or physical). Without it a firewall mistake cannot be undone.
- A `full` group user on both, and a backup: `/export file=before-mptm`

## Prepare

1. Download the repository (Code, Download ZIP).
2. Copy [00-settings.rsc](../../deployment/install/00-settings.rsc) to `env/` and replace **every value**. Use long random secrets.
3. Send the files to the routers.

## Connect and send files

**UI (WinBox)**

![01-connect](../ui/01-connect.svg)

![02-safe-mode](../ui/02-safe-mode.svg)

![03-upload](../ui/03-upload.svg)

![04-import](../ui/04-import.svg)

**SSH**

```bash
scp deployment/install/[1-9]*.rsc USER@ROUTER_IP:/
scp env/00-settings.rsc USER@ROUTER_IP:/
ssh USER@ROUTER_IP
```
```routeros
/import 00-settings.rsc
```

(Send only your edited `env/00-settings.rsc`, never the template.)

## Steps

On **each router** run `/import 00-settings.rsc` first, then the step file. Keep the order. Stop at the first error.

### 1. Lock management to your IP (IR and UN)

[10-both-management.rsc](../../deployment/install/10-both-management.rsc)

```routeros
/import 10-both-management.rsc
```

**Check:** Open a **second** WinBox/SSH session (use the new WinBox port). If it fails, wait 10 minutes: the rule disables itself.

![05-firewall-mgmt](../ui/05-firewall-mgmt.svg)

![06-scheduler](../ui/06-scheduler.svg)

### 2. Create the four tunnels (server side) (IR)

[20-ir-tunnels.rsc](../../deployment/install/20-ir-tunnels.rsc)

```routeros
/import 20-ir-tunnels.rsc
```

**Check:** `/certificate print` shows `mptm-sstp-server`; file `mptm-sstp-ca.crt` exists. Download it and upload it to UN.

![07-certificate](../ui/07-certificate.svg)

### 3. Foreign side: tunnels, return routes, NAT (UN)

[30-un-tunnels-routes.rsc](../../deployment/install/30-un-tunnels-routes.rsc)

```routeros
/import 30-un-tunnels-routes.rsc
```

**Check:** All four tunnels running; IPsec `established`; `/ping 10.250.0.61` answers.

![08-interfaces](../ui/08-interfaces.svg)

![09-ipsec](../ui/09-ipsec.svg)

### 4. Routes and routing rules (LAN not moved yet) (IR)

[40-ir-routing.rsc](../../deployment/install/40-ir-routing.rsc)

```routeros
/import 40-ir-routing.rsc
```

**Check:** In table FOREIGN only `MPTM-FOREIGN-IPSEC` is active; `/ping 8.8.8.8 src-address=10.250.0.61` answers.

![10-routes](../ui/10-routes.svg)

### 5. Load the Iranian IP list (IR)

[45-ir-iplist-bootstrap.rsc](../../deployment/install/45-ir-iplist-bootstrap.rsc)

```routeros
/import 45-ir-iplist-bootstrap.rsc
```

**Check:** Prints `Loaded N networks`, N above 1000. First upload `cacert.pem` and run `/certificate import file-name=cacert.pem passphrase=""`.

![11-address-list](../ui/11-address-list.svg)

### 6. Turn on the split, DNS and NAT (IR)

[50-ir-split-dns.rsc](../../deployment/install/50-ir-split-dns.rsc)

```routeros
/import 50-ir-split-dns.rsc
```

**Check:** From a LAN PC foreign sites show the foreign IP, Iranian sites the Iranian IP.

![12-nat](../ui/12-nat.svg)

### 7. IPsec guard (IR) (IR)

[60-ir-guard.rsc](../../deployment/install/60-ir-guard.rsc)

```routeros
/import 60-ir-guard.rsc
```

**Check:** `/system scheduler print` shows `MPTM-IPsec-Guard`.

![13-log](../ui/13-log.svg)

### 8. IPsec guard (UN) (UN)

[60-un-guard.rsc](../../deployment/install/60-un-guard.rsc)

```routeros
/import 60-un-guard.rsc
```

**Check:** Same scheduler exists on UN.

### 9. Automatic IP list updates (IR)

[70-ir-updater.rsc](../../deployment/install/70-ir-updater.rsc)

```routeros
/import 70-ir-updater.rsc
```

**Check:** `/system script run MPTM-DB-Updater-V2` ends with `PASS`.

### 10. Keep the protection, delete the secrets, back up (IR and UN)

[90-finish.rsc](../../deployment/install/90-finish.rsc)

```routeros
/import 90-finish.rsc
```

**Check:** No `MPTM-ROLLBACK` scheduler and no settings file left.

## Final tests

| Test | Expected |
| --- | --- |
| Briefly disable `mptm-ipsec-gre` on IR | SSTP route becomes active |
| Disable every tunnel (console access only) | foreign traffic stops and does not leave through Iran |
| Reboot the routers one at a time | [After a reboot](REBOOT.md) |

## Optional

- **IP list publisher:** [script](../../config/as-built/MPTM-IR.db-publisher.rsc); put your own repository name in it.
- **HAProxy on UN:** [haproxy.cfg](../../deployment/haproxy.cfg), needs the container package.
- **Port forwards (RDP/SSH):** add your own `dst-nat` rules; they are not part of the templates.

Problems? [Troubleshooting](TROUBLESHOOTING.md)
