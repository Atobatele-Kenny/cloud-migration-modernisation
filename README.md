# Enterprise Cloud Migration & Modernisation

Migration is not simply moving a server from one hosting environment to another. The difficult part is preserving the relationships between applications, data, identity, connectivity and operational responsibilities while changing the underlying infrastructure. I designed this reference around those relationships, separating migration preparedness, cloud foundation, workload transition and operational acceptance.

## Scenario

A synthetic manufacturing organisation operates a three-tier application, SQL Server and file services on-premises. It needs a phased transition to Azure without assuming every workload can be modernised at the same time. The reference uses an existing Azure subscription and a hub-and-spoke topology with optional site-to-site connectivity, private SQL access and scoped audit permissions.

```mermaid
flowchart TD
 A[Discovery and business case] --> B[Readiness gates]
 B --> C[Governed Azure foundation]
 C --> D[Hybrid connectivity and identity]
 D --> E[Migration waves and rehearsal]
 E --> F[Cutover and reconciliation]
 F --> G[Operational acceptance]
 G --> H[Cost and service optimisation]
```

## Engineering artefacts

| Domain | Implementation or guidance |
|---|---|
| Architecture | [Reference design](architecture/reference-architecture.md), [hybrid ADR](architecture/decisions/001-hybrid-transition.md), [database ADR](architecture/decisions/002-database-modernisation.md) |
| Discovery | [Synthetic inventory](discovery/inventory.csv), [planning model](docs/design.md) |
| Cloud foundation | [Terraform root](terraform/main.tf), [network module](terraform/modules/network/main.tf), [data module](terraform/modules/data/main.tf), [policy](terraform/governance.tf) |
| Connectivity | [Optional IPsec connection](terraform/connectivity.tf), [validation runbook](runbooks/hybrid-connectivity.md) |
| Governance | [Risk register](governance/risk-register.csv), [RACI](governance/raci.md), [readiness gates](governance/readiness.json) |
| Migration | [Database](migration/database.md), [server and storage](migration/server-and-storage.md), [wave planner](planner/migration.py) |
| Operations | [Cutover](docs/cutover.md), [handover](runbooks/operational-handover.md), [business case](finops/business-case.md) |

## Design choices

I use a temporary hybrid topology to permit dependency validation and phased cutover. The trade-off is additional operational complexity, including route ownership, private DNS, dual-running cost and replication risk. The sample workload subnet allows HTTPS from the synthetic source range and denies other inbound traffic. Production rules must be derived from the discovered application flows; outbound inspection is not implemented.

The database target uses private connectivity and Entra-only administration. Database-level permissions for application identities are a separate migration task. Subscription activity logs and an audit Reader role establish a management-plane baseline, not comprehensive security monitoring. The sample location policy audits rather than denies, allowing teams to assess existing compliance before enforcing controls.

## Platform governance and deployment controls

The independent [landing zone root](landing-zone/README.md) models management groups and subscription placement. The workload root remains a single-subscription lab slice; the two roots are deliberately not automatically applied together. A multi-subscription hub/spoke deployment requires provider aliases, cross-subscription permissions and separate state ownership.

Optional [egress inspection and hybrid DNS](runbooks/inspection-and-dns.md) add Azure Firewall, a default route and an inbound Private DNS Resolver. The application VM is optional, uses a private NIC and system-assigned identity. Database diagnostics complement subscription activity logging. Neither the firewall nor the diagnostic settings constitute comprehensive security coverage.

The manually invoked [OIDC plan workflow](.github/workflows/plan.yml) requires an externally configured protected environment, federated identity and remote state. It checks selected plan properties without applying changes. See [deployment design](automation/deployment-design.md) and [recovery validation](runbooks/recovery-validation.md).

## Integrated migration assessment

```bash
python3.12 -m planner.assessment discovery/inventory.csv examples/evidence.json --capacity 4
```

The assessment joins reviewed evidence to inventory records, then schedules only eligible workloads. Missing evidence blocks a workload and unresolved dependencies block its consumers. Example evidence is synthetic, not proof of operational readiness.

## Offline validation

Requires Python 3.10+ and Terraform 1.6+. No cloud credentials are needed for the following checks.

```bash
python3.12 -m unittest discover -s tests -v
python3.12 -m planner examples/inventory.json
terraform -chdir=terraform init -backend=false
terraform -chdir=terraform validate
terraform -chdir=landing-zone init -backend=false
terraform -chdir=landing-zone validate
terraform fmt -recursive -check
```

The wave planner uses a deterministic greedy heuristic and explicit effort budgets. It does not optimise globally, discover dependencies or execute migration. The readiness module fails closed on missing or non-boolean gates. Reviewers must verify underlying evidence; readiness is not inferred from the inventory.

## Deployment boundary

The Terraform root is an illustrative foundation, not a complete CAF enterprise landing zone. Existing management groups, subscription placement, deployment identity, secure remote state, approved address space and globally unique names are prerequisites. The optional VPN requires peer configuration and securely supplied credentials. Terraform state may contain the shared key. The root creates billable resources if applied. No apply is included in CI.

Replication services, application installation, comprehensive workload audit, database permissions and actual cutover are not implemented. Optional compute, egress firewall and inbound DNS resolver are implemented as untested infrastructure definitions. AWS connectivity is a possible external peer pattern, not a tested integration. Migration runbooks describe execution and evidence requirements; they do not claim a completed migration. All examples are synthetic. Live deployment and recovery results have not been established.

## References

- [Microsoft Cloud Adoption Framework](https://learn.microsoft.com/azure/cloud-adoption-framework/)
- [Azure landing zones](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/landing-zone/)
- [Azure Migrate](https://learn.microsoft.com/azure/migrate/)
- [Azure VPN Gateway](https://learn.microsoft.com/azure/vpn-gateway/)
- [Azure SQL migration](https://learn.microsoft.com/azure/azure-sql/migration-guides/)
