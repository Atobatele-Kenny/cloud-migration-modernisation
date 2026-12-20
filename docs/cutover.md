# Cutover and rollback

1. Confirm workload owner approval, change window, dependencies, recovery objectives and validated backups.
2. Verify target connectivity, identity, monitoring, data replication and application smoke tests.
3. Freeze or coordinate writes where required; record replication lag and reconciliation evidence.
4. Execute the approved workload-specific cutover procedure. Validate data integrity and business transactions.
5. Stop progression if acceptance criteria fail. Invoke the approved rollback procedure only after evaluating data divergence and recovery implications.
6. Obtain owner sign-off before marking the wave complete. Reassess downstream readiness.

This is a generic operational checklist, not an executable cutover procedure. Rollback thresholds and recovery actions must be defined for each workload.
