# Security Hardening and Operations

## Objectives
- Minimize publicly reachable management services.
- Require strong identity verification.
- Restrict access to explicitly approved administrators.
- Maintain visibility into authentication and connection events.
- Preserve a tested recovery path.

## Identity and Access
- Use an organization-managed identity provider where possible.
- Require MFA for privileged remote access.
- Allow only approved administrators or groups.
- Review group membership and remove access when roles change.
- Use separate administrative accounts and least privilege.
- Set appropriate session duration.
- Consider device posture controls if supported and suitable.

## IP and country restrictions
IP/country rules are supplemental controls, not replacements for identity verification. Confirm administrator egress IPs, VPN behavior, roaming needs and emergency access. Test with a non-production user before enforcement.

## Origin firewall
After successful end-to-end validation:
- Restrict or remove unrestricted public inbound TCP 3389.
- Review both Windows Firewall and provider/network firewall rules.
- Permit only required inbound service traffic.
- Preserve required outbound connectivity for the Tunnel connector.
- Verify that the origin public IP cannot bypass the intended Access path.
- Do not assume that creating a Tunnel automatically blocks direct-to-origin access.

## Windows Server hardening
- Patch Windows Server and installed applications.
- Use strong unique credentials and least-privilege group membership.
- Restrict Remote Desktop Users and local Administrators membership.
- Enable appropriate audit and account-lockout policies.
- Use endpoint protection and centralized logging.
- Disable unused services.
- Protect backups and test restoration.
- Monitor unusual sign-ins and privileged activity.

## Tunnel connector operations
- Run under an appropriately managed service identity.
- Keep `cloudflared` updated through change control.
- Monitor connector health and startup after reboot.
- Protect configuration files and credentials.
- Document connector ownership, host, version and recovery procedure.

## Logging and monitoring
Review Cloudflare Tunnel health, Access authentication/policy logs, Windows Security logs, Remote Desktop Services logs, firewall events and endpoint-protection events.

Consider alerts for repeated failed authentication, unexpected privileged logons, tunnel disconnection, firewall changes and unexpected Access policy modifications.

## Database services
Do not expose SQL Server directly to the public internet as a shortcut. Design a separate private-network or client-side TCP access method, strict identity policy, source restrictions, database authentication, encryption and auditing.

## Scope limitations
Tunnel and Access do not replace Windows patch management, endpoint detection, database encryption at rest, database replication/clustering, backup/DR, application HA, or protection against compromised authorized endpoints and stolen Windows credentials.

## Change control checklist
- [ ] Change approved and maintenance window defined.
- [ ] Provider console/out-of-band access tested.
- [ ] Current firewall rules documented.
- [ ] Tunnel connector health verified.
- [ ] Access policy reviewed.
- [ ] Test session completed.
- [ ] Public RDP restriction applied.
- [ ] New session tested after restriction.
- [ ] Logs reviewed.
- [ ] Rollback owner and procedure recorded.
