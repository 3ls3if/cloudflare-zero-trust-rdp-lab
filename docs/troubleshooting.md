# Troubleshooting Guide

Troubleshoot by layer: Windows origin, Tunnel connector, Access policy, client proxy, and RDP client.

## 1. Verify the origin listener
```powershell
Get-NetTCPConnection -LocalPort 3389 -State Listen
```
If no listener appears, investigate Windows Remote Desktop configuration and local firewall first.

## 2. Check Tunnel connector
Confirm the intended tunnel is healthy in Cloudflare. On Windows, inspect the service using the service name and installation method used in your environment:
```powershell
Get-Service | Where-Object {
  $_.Name -match 'cloudflared' -or $_.DisplayName -match 'cloudflared'
}
```

## 3. Check published route
- Hostname is `rdp.example.com` or your actual hostname.
- Service type is RDP.
- Destination is the correct local listener, e.g. `localhost:3389`.
- Connector runs on the machine where that localhost service exists.

## 4. Check Access application
- Access application exists and uses the appropriate application type.
- Hostname exactly matches the Tunnel hostname.
- Allow policy includes the intended identity.
- No conflicting or higher-priority policy denies the user.
- Identity provider and MFA flow work.

## 5. Check macOS proxy
```bash
cloudflared --version
cloudflared access rdp \
  --hostname rdp.example.com \
  --url rdp://localhost:13389
```
Keep the process running. If the local port is in use, choose another unused local port and update Windows App accordingly. Do not confuse the local proxy port with the origin RDP port.

## 6. Windows App
Use PC name `localhost:13389`. If the proxy process exits, the local endpoint is no longer available.

## 7. Common symptoms
| Symptom | Investigate |
|---|---|
| Access application not found | Missing app, wrong type, hostname mismatch |
| Access denied | Identity, Include/Require rules, policy order, MFA |
| WebSocket/handshake error | Route type, hostname, Access app, connector, client compatibility |
| Local connection refused | Proxy not running, wrong local port, port conflict |
| Windows credentials rejected | Username format, password, account status, RDP permissions |
| RDP listener unavailable | Windows RDP configuration, service, local firewall |
| Fails after firewall change | Windows/provider firewall, connector outbound path, route destination |

Do not assume an error has one cause. Capture exact command, timestamp, sanitized logs and relevant configuration before changing settings.

## 8. Safe diagnostic order
1. Verify Windows RDP listener locally.
2. Verify Tunnel connector health.
3. Verify route hostname and destination.
4. Verify Access application and policy.
5. Verify client proxy is running.
6. Verify Windows App uses the local proxy.
7. Review Windows authentication/RDP logs.
8. Review Cloudflare Access and connector logs.
9. Change one variable at a time.

## 9. Escalation data
Collect timestamp/timezone, sanitized hostname, client and connector `cloudflared` versions, tunnel health, route service type/destination, Access policy result, exact sanitized error, RDP listener status, and whether failure occurs before or after Access authentication.

Never share tokens, tunnel credentials, passwords, private keys or authentication headers.
