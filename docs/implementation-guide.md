# Implementation Guide

Reference values: `rdp.example.com`, server RDP TCP `3389`, macOS local proxy `13389`. Replace the example hostname and verify the actual server listener.

## Prerequisites
- Windows Server with Remote Desktop enabled.
- Cloudflare account and a domain managed in Cloudflare.
- Cloudflare Tunnel installed and connected on the Windows Server.
- Cloudflare Access self-hosted application and restrictive Allow policy.
- macOS with Homebrew and Microsoft Windows App.
- Alternate recovery path before firewall changes.

## 1. Verify RDP on Windows Server
Run PowerShell as administrator:
```powershell
Get-NetTCPConnection -LocalPort 3389 -State Listen
Get-ItemProperty `
  -Path 'HKLM:\SYSTEM\\CurrentControlSet\\Control\\Terminal Server\\WinStations\\RDP-Tcp' `
  -Name PortNumber
```
Expected configured decimal port: `3389`. If the listener is absent, troubleshoot Windows RDP and firewall configuration first.

## 2. Configure Tunnel published application route
In Cloudflare Zero Trust, open **Networks → Connectors → Cloudflare Tunnels**, select the Windows Server tunnel, and add a published application route.

| Field | Value |
|---|---|
| Hostname | `rdp.example.com` |
| Service type | RDP |
| Service URL | `localhost:3389` |

`localhost` is resolved on the machine running the connector. If the connector runs on the Windows Server, it refers to that server.

## 3. Configure Cloudflare Access
A Tunnel route and Access application are separate configurations.

1. Open **Zero Trust → Access → Applications**.
2. Add a **Self-hosted** application.
3. Set the application domain to exactly `rdp.example.com`.
4. Add an Allow policy restricted to approved users/groups.
5. Require MFA where available and appropriate.
6. Consider IP/country conditions only after testing legitimate administrator access.
7. Review policy behavior and Access logs.

Avoid broad Allow rules unless explicitly intended. Check hostname spelling and policy precedence.

## 4. Install cloudflared on macOS
```bash
brew install cloudflared
cloudflared --version
```

## 5. Start the client-side RDP proxy
```bash
cloudflared access rdp \
  --hostname rdp.example.com \
  --url rdp://localhost:13389
```
Keep Terminal open during the RDP session. This creates a local proxy on the Mac; it does not change the Windows Server's RDP port.

## 6. Connect using Microsoft Windows App
| Setting | Value |
|---|---|
| PC name | `localhost:13389` |
| User account | Windows Server account |
| Password | Corresponding Windows password |

Complete Cloudflare Access authentication in the browser if prompted, then authenticate to Windows.

## 7. Validate
- Tunnel connector is healthy.
- Published route uses `rdp.example.com` → `localhost:3389`.
- Access app hostname exactly matches.
- Policy permits only intended identities.
- Local proxy is running on `localhost:13389`.
- Windows App connects and Windows sign-in succeeds.
- Review Cloudflare Access and Windows logs.

## 8. Firewall hardening — after testing only
1. Identify all rules allowing inbound TCP 3389.
2. Confirm provider/network firewall and Windows Firewall rules.
3. Remove or restrict unrestricted public inbound RDP.
4. Preserve required Tunnel outbound connectivity.
5. Keep provider console or other recovery access available.
6. Test a fresh Tunnel-based RDP session after changes.
7. Document final rules and rollback steps.

**Lockout warning:** Never remove your only management path. Use a maintenance window and confirm out-of-band access first.

## 9. Rollback
If the tunnel path fails after firewall hardening, use provider console/out-of-band access, inspect connector health, Access policy logs, RDP listener and firewall rules. If a temporary inbound rule is required for recovery, restrict its source and duration, approve it, and remove it after restoring the intended tunnel path.

## 10. Production readiness
Review identity-provider resilience, emergency access, endpoint security, patching, monitoring, audit retention, backup/recovery, change management and formal security requirements.
