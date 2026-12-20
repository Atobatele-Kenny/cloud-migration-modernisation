# Hybrid connectivity validation
Before deployment obtain peer public IP, local prefixes, routing mode, approved IKE/IPsec settings and ownership. Confirm CIDRs do not overlap with connected networks. The sample uses static routing and IKEv2; negotiate cryptographic settings with the peer. Do not place shared keys in Git; Terraform state still contains sensitive values and requires restricted encrypted remote storage.

After both peers are configured, inspect Azure connection status and tunnel metrics. Connected does not prove application reachability. Inspect effective routes on the workload NIC, verify return routes on the source firewall and test the actual service port from both relevant networks. Resolve the SQL FQDN from the workload subnet; confirm the returned address is private. On-premises resolution requires conditional forwarding to an Azure-connected resolver. Investigate NSGs, UDRs, peer selectors, NAT and asymmetric routing before changing cryptography.

Example read-only commands:
```bash
az network vpn-connection show -g "$RG" -n "$CONNECTION" --query connectionStatus
az network nic show-effective-route-table -g "$WORKLOAD_RG" -n "$NIC"
az network nic list-effective-nsg -g "$WORKLOAD_RG" -n "$NIC"
```
```powershell
Resolve-DnsName $SqlFqdn
Test-NetConnection $SqlFqdn -Port 1433
```
Record source, destination, timestamp and result. Do not accept ping alone as evidence.
