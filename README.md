<<<<<<< HEAD
# cloudflare-zero-trust-rdp-lab
=======
# Cloudflare Zero Trust RDP Lab

A practical reference implementation for protecting Windows Server Remote Desktop Protocol (RDP) access with **Cloudflare Tunnel** and **Cloudflare Access**.

> **Reference configuration:** hostname `rdp.example.com`; Windows Server RDP `TCP 3389`; macOS local proxy `localhost:13389`. Replace the example hostname with one in a Cloudflare-managed zone and verify the actual RDP listener in your environment.

## Goals
- Publish RDP through a Cloudflare Tunnel.
- Require Cloudflare Access authentication and authorization.
- Connect from macOS using `cloudflared access rdp`.
- Keep server-side and client-side ports distinct.
- Document safe firewall hardening and validation.
- Separate public IIS traffic from protected administration.

## Architecture

```mermaid
flowchart TB
  U[Remote user / Internet] --> CF[Cloudflare network]
  CF --> A[Cloudflare Access<br/>Identity • MFA • Policies]
  A --> T[Cloudflare Tunnel]
  T --> W[Windows Server<br/>cloudflared connector]
  W --> I[IIS website<br/>HTTP 80 / HTTPS 443]
  W --> R[RDP listener<br/>TCP 3389]
  W --> S[Database service<br/>Configured SQL port]
```

## Repository map
| Path | Purpose |
|---|---|
| `docs/architecture.md` | Components, traffic flows, trust boundaries |
| `docs/implementation-guide.md` | Windows, Cloudflare and macOS setup |
| `docs/security-hardening.md` | Identity, firewall and operational controls |
| `docs/troubleshooting.md` | Diagnostics and common failure modes |
| `diagrams/` | Standalone Mermaid diagrams |
| `scripts/` | Read-only PowerShell validation scripts |
| `linkedin/project-announcement.md` | Portfolio post |
| `screenshots/README.md` | Sanitized evidence guidance |

## Quick start

### Verify the Windows Server listener
```powershell
Get-NetTCPConnection -LocalPort 3389 -State Listen
Get-ItemProperty `
  -Path 'HKLM:\SYSTEM\\CurrentControlSet\\Control\\Terminal Server\\WinStations\\RDP-Tcp' `
  -Name PortNumber
```

### Cloudflare Tunnel published route
| Setting | Value |
|---|---|
| Hostname | `rdp.example.com` |
| Service type | RDP |
| Service destination | `localhost:3389` |

### Cloudflare Access
Create a **Self-hosted** Access application for exactly `rdp.example.com`. Add an Allow policy restricted to approved identities/groups. Require MFA where supported and appropriate.

### macOS client
```bash
brew install cloudflared
cloudflared access rdp \
  --hostname rdp.example.com \
  --url rdp://localhost:13389
```
Keep the process running. In Microsoft Windows App, set the PC name to `localhost:13389`.

**Port distinction:** `3389` is the Windows Server's RDP listener. `13389` is only the Mac's local proxy port.

## Validation checklist
- [ ] Windows Server RDP listener confirmed on TCP 3389.
- [ ] Tunnel connector is healthy.
- [ ] Tunnel route points to `localhost:3389`.
- [ ] Access application hostname exactly matches.
- [ ] Access policy allows only intended users/groups.
- [ ] MFA is required where applicable.
- [ ] macOS proxy starts on `localhost:13389`.
- [ ] Windows App connects to `localhost:13389`.
- [ ] Direct public inbound RDP is restricted only after testing.
- [ ] Out-of-band recovery path is documented.
- [ ] Logs and operational ownership are documented.

## Security notes
- Do not leave unrestricted public inbound access to TCP 3389 after validating the tunnel path.
- Before firewall changes, test the Cloudflare path and preserve provider-console or other recovery access.
- Keep required outbound connectivity for the Tunnel connector.
- Maintain Windows patching, endpoint protection, least privilege, backups and monitoring.
- SQL access needs a separate design; this RDP setup does not automatically secure database connectivity.
- Tunnel does not provide database replication, backups, disaster recovery, or application HA.

## Disclaimer
This is a lab/reference guide, not a universal production blueprint. Validate current Cloudflare product behavior and your organization's security requirements. Never commit credentials, tunnel tokens, private keys, customer details, or unredacted screenshots.
>>>>>>> d882e78 (Initial commit: Cloudflare Zero Trust RDP lab)
