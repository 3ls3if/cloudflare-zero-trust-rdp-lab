# Architecture and Design

## Objective
Protect Windows Server RDP using Cloudflare Tunnel and Cloudflare Access while handling public IIS traffic separately.

## Topology
```mermaid
flowchart TB
  subgraph Client["macOS administrator workstation"]
    APP[Microsoft Windows App]
    LOCAL[Local proxy<br/>localhost:13389]
    CLI[cloudflared access rdp]
    APP --> LOCAL
    CLI --> LOCAL
  end
  subgraph Edge["Cloudflare"]
    DNS[Hostname<br/>rdp.example.com]
    ACCESS[Access<br/>Identity • MFA • Policy]
    TUNNEL[Tunnel]
    DNS --> ACCESS --> TUNNEL
  end
  subgraph Origin["Windows Server"]
    CONNECTOR[cloudflared connector]
    RDP[RDP listener<br/>localhost:3389]
    CONNECTOR --> RDP
  end
  LOCAL <--> ACCESS
  TUNNEL <--> CONNECTOR
```

## Components
| Component | Responsibility |
|---|---|
| Windows Server | Hosts RDP and optionally IIS/database services |
| `cloudflared` connector | Establishes server-side tunnel connection |
| Cloudflare Tunnel | Carries traffic between Cloudflare and origin |
| Cloudflare Access | Authenticates and authorizes users |
| macOS `cloudflared` | Creates local client proxy |
| Microsoft Windows App | RDP client connecting to local proxy |

## Port mapping
| Purpose | Example | Location |
|---|---|---|
| Access hostname | `rdp.example.com` | Cloudflare |
| RDP origin | TCP 3389 | Windows Server |
| Local proxy | `localhost:13389` | macOS |
| IIS HTTP/HTTPS | TCP 80/443 | Web service |
| SQL Server | Actual configured port | Database |

The local proxy port and origin port are intentionally different. The Mac listens locally on 13389; the tunnel route targets the server's RDP listener on 3389.

## Traffic flow
1. Administrator starts `cloudflared access rdp` on macOS.
2. A local proxy listens on `localhost:13389`.
3. Windows App connects to that local endpoint.
4. Cloudflare Access authenticates the user and evaluates policy.
5. Traffic traverses the Tunnel to the Windows Server connector.
6. The connector forwards to the configured local RDP service, `localhost:3389`.
7. Windows performs its own user authentication and authorization.

## Separate control points
- **Tunnel route:** where traffic is sent after reaching the tunnel.
- **Access application/policy:** who is authorized to reach the hostname.
- **Windows/provider firewall:** network-level reachability to the origin.
- **Windows logon controls:** whether the user can sign in to the OS.

These controls complement each other; do not assume one replaces the others.

## Public website and protected administration
```mermaid
flowchart LR
  NET((Internet)) --> DNS[Cloudflare DNS / Proxy] --> IIS[IIS<br/>HTTP 80 / HTTPS 443]
  NET --> ACCESS[Cloudflare Access] --> TUN[Tunnel] --> RDP[RDP<br/>TCP 3389]
```
Configure website and administrative routes according to the chosen Cloudflare features and origin design.

## Database extension
SQL Server requires a separate access design: an appropriate private-network or client-side TCP method, separate identity policy, database authentication, encryption and audit logging. Do not expose a database port broadly to the internet.

## Dependencies
Windows Server, local RDP service, Tunnel connector, outbound network access, Cloudflare, identity provider, client proxy and Windows App are all dependencies. Tunnel connectivity alone does not make the origin application highly available.
