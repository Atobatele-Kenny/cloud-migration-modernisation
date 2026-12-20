# ADR 001 — Hybrid transition before cutover
Status: proposed reference decision.

A big-bang migration reduces the hybrid period but concentrates outage and rollback risk. A phased approach permits dependency testing and incremental acceptance at the cost of temporary connectivity, dual operations and replication complexity. Choose phased migration for the synthetic workload. Require non-overlapping CIDRs, bidirectional route validation, DNS resolution, measured latency and explicit ownership before replication. Remove transitional routes and credentials only after service acceptance and rollback expiry.
