# Inspection and hybrid name resolution

Optional Azure Firewall routes application-subnet default traffic through a Standard firewall. The example allows HTTPS to two Ubuntu update domains only; it is not a complete package mirror or application egress policy. More-specific VNet, private endpoint and VPN routes can bypass the default route. This is internet egress inspection, not east-west or hybrid inspection. Design symmetric routes and firewall rules separately before claiming full inspection.

The optional inbound Private DNS Resolver uses a dedicated delegated subnet. Link the SQL private DNS zone to the hub and spoke. Configure source DNS servers to conditionally forward database.windows.net queries to the resolver inbound IP, subject to approved DNS design. Verify TCP and UDP 53 reachability, then resolve the normal SQL server FQDN and test TCP 1433. The resolver does not provide outbound forwarding to on-premises zones; add outbound endpoint and rulesets if required.

Both options incur charges. Validate regional availability, routing, DNS forwarding loops and service dependencies before deployment. Disable neither during a live migration without an approved change.
