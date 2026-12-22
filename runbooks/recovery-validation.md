# Recovery and migration acceptance

Define acceptance before replication begins. For the synthetic transactional workload the illustrative RPO is 15 minutes and RTO four hours. Record the last recoverable committed transaction timestamp and incident reference time; their difference measures observed data loss exposure. Record recovery declaration and business service acceptance timestamps; their difference measures observed recovery duration. Agree clock synchronisation and measurement boundaries in advance.

Rehearse in an isolated environment. Restore data, verify application identity and dependencies, reconcile business totals, test representative transactions and capture elapsed time. A successful VM boot is not a recovered service. Record backup identifiers, recovery point, test results, exceptions and owner sign-off. Fail the gate when evidence is absent or targets are missed.

For rollback after target writes, stop writes and reconcile divergent transactions before returning traffic. Escalate to the data owner when reconciliation cannot be completed within the outage budget. Do not destroy the source until retention and rollback requirements expire.
