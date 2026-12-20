# Migration economics
Compare equivalent service levels, not simply VM prices. Model source hardware amortisation, licensing, support, power and connectivity; target compute, disks, database, backup, logging, network egress, support and security; and one-off replication, engineering and dual-running costs.

Illustrative monthly model (GBP, not a vendor quote): source 4200, target 3100, one-off migration 18000, dual-running incremental cost 6200. Steady-state saving = 1100/month. Simple payback after cutover = (18000 + 6200)/1100 = 22 months. If target cost rises 20%, saving falls to 480/month and payback exceeds 50 months. Excludes discounting and tax. Validate actual prices, utilisation and commitments before approval.

Review rightsizing after representative load, not immediately after a quiet cutover. Track cost by workload owner, environment and service. Investigate anomalies and retention costs before purchasing long-term commitments.
