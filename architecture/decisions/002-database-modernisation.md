# ADR 002 — Separate relocation from database modernisation
Status: proposed reference decision.

Changing hosting location and database engine compatibility in the same cutover increases uncertainty. Prefer a compatibility assessment and rehearsal before selecting Azure SQL Database. If unsupported features remain, retain SQL Server semantics using a VM or evaluate Managed Instance. Compare licensing, maintenance responsibility, failover, performance and application changes. The sample SQL Database is a target pattern, not proof that an arbitrary source database is compatible.
