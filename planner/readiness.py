"""Fail-closed readiness assessment; evidence is supplied by reviewers."""
REQUIRED = ("inventory_verified", "dependencies_verified", "landing_zone_approved",
            "network_tested", "identity_tested", "backup_restore_tested",
            "replication_rehearsed", "rollback_approved", "owner_approved")

def assess(gates):
    missing = [key for key in REQUIRED if gates.get(key) is not True]
    return {"ready": not missing, "outstanding": missing}
