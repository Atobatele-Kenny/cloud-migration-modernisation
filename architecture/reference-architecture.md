# Migration reference architecture

## Scenario and constraints
A synthetic manufacturer operates a three-tier application in a private data centre. The web tier calls an application service, which depends on SQL Server, directory services and file shares. The business requires phased migration, with a temporary hybrid operating model. Illustrative targets are RPO 15 minutes and RTO four hours for the transactional service; these are design requirements, not measured outcomes.

## Target topology
```mermaid
flowchart LR
 DC[On-premises 172.20.0.0/16] --> VPN[IPsec gateway]
 VPN --> HUB[Connectivity hub 10.100.0.0/16]
 HUB --> APP[Workload spoke 10.110.0.0/16]
 APP --> VM[Private application VM]
 APP --> PE[SQL private endpoint]
 PE --> SQL[Azure SQL Database]
 APP --> DNS[Private DNS]
 VM --> LAW[Log Analytics]
 SQL --> LAW
```
The hub and spoke use non-overlapping ranges. Gateway transit permits the spoke to use the hub gateway when enabled. Peering alone is not a transit router. Optional internet egress inspection uses Azure Firewall and a default route; hybrid and east-west inspection are not implemented. The SQL private endpoint is linked to the workload VNet via private DNS. Hybrid DNS requires conditional forwarding through a resolver reachable from on-premises; an optional inbound resolver is implemented; source DNS forwarding remains external.

## CAF alignment
Strategy: establish business outcomes and migration constraints. Plan: inventory, dependency graph, disposition and waves. Ready: establish subscription governance, network and identity foundations. Adopt: replicate, test, cut over and modernise. Govern, Secure and Manage are continuous disciplines rather than final phases.

An independent landing-zone root models management groups and placement of existing subscriptions; the workload root remains a single-subscription lab. The Terraform root targets an existing workload subscription and creates resource groups, hub/spoke networking, optional VPN gateway, SQL private connectivity and logging. It is a migration foundation slice, not a full enterprise-scale landing zone.

## Decision boundaries
Rehost the application initially if compatibility or time constraints preclude refactoring. Evaluate Azure SQL Database only after checking SQL Agent, cross-database queries, CLR, authentication and vendor support; use SQL Managed Instance or SQL VM where requirements demand it. No database migration is executed by Terraform. No real customer configuration is used.
