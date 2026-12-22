"""Selected fail-closed checks on Terraform show -json output."""
import json
import sys

RULES = {
    "azurerm_mssql_server": {"public_network_access_enabled": False, "minimum_tls_version": "1.2"},
    "azurerm_linux_virtual_machine": {"disable_password_authentication": True},
}

def inspect(plan):
    failures = []
    for resource in plan.get("resource_changes", []):
        change = resource["change"]
        if "delete" in change["actions"]:
            failures.append(f"{resource['address']}: deletion requires separate review")
        if change["actions"] == ["delete"]:
            continue
        after = change.get("after") or {}
        unknown = change.get("after_unknown") or {}
        for field, expected in RULES.get(resource["type"], {}).items():
            if unknown.get(field) or after.get(field) != expected:
                failures.append(f"{resource['address']}: {field} not verified")
        if resource["type"] == "azurerm_network_interface":
            configs = after.get("ip_configuration") or []
            unknown_configs = unknown.get("ip_configuration")
            if unknown_configs is True or not configs:
                failures.append(f"{resource['address']}: NIC configuration unknown")
            for index, config in enumerate(configs):
                pending = unknown_configs[index] if isinstance(unknown_configs, list) and index < len(unknown_configs) else {}
                if config.get("public_ip_address_id") or (isinstance(pending, dict) and pending.get("public_ip_address_id")):
                    failures.append(f"{resource['address']}: public IP present or unknown")
    return failures

if __name__ == "__main__":
    with open(sys.argv[1]) as stream:
        errors = inspect(json.load(stream))
    for error in errors:
        print(error)
    sys.exit(bool(errors))
