# LinkedIn project announcement

🔐 **Securing Windows Server RDP with Cloudflare Tunnel and Zero Trust**

I recently implemented a practical remote-access architecture using **Cloudflare Tunnel and Cloudflare Access** to protect Windows Server RDP access.

The objective was to reduce direct public exposure of Remote Desktop while keeping public web services separate from administrative access.

### Architecture highlights
- Windows Server running RDP on TCP 3389.
- Cloudflare Tunnel connector running on the Windows Server.
- Published RDP hostname protected by a Cloudflare Access self-hosted application.
- Identity-based access policy, with MFA and additional restrictions considered as appropriate.
- macOS client using `cloudflared access rdp` to create a local proxy on `localhost:13389`.
- Microsoft Windows App connecting to the local proxy.

### What I learned
A Tunnel published route and a Cloudflare Access application have different responsibilities:
- The Tunnel route defines how traffic reaches the origin service.
- Access determines which identities are authorized.
- The client-side proxy provides a local endpoint for the RDP client.
- Windows Firewall and provider firewall rules remain important for origin protection.

This project strengthened my understanding of Zero Trust access, DNS and hostname routing, TCP proxying, Windows Server administration and layered network security.

### Next steps
I plan to extend the lab with more granular Access policies, protected database connectivity, public IIS protection with Cloudflare WAF, and connector resilience testing.

The goal is not just to make a connection work, but to understand the traffic flow, security boundaries, failure modes and operational controls behind it.

#Cloudflare #ZeroTrust #CloudflareTunnel #WindowsServer #RDP #CyberSecurity #InfrastructureSecurity #NetworkSecurity #SystemAdministration

*Lab note: This repository uses example values: `rdp.example.com`, server TCP 3389, and client proxy `localhost:13389`.*
