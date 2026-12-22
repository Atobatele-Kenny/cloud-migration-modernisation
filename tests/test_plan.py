import unittest
from automation.check_plan import inspect

def plan(kind, after, unknown=None, actions=None):
    return {"resource_changes": [{"address": "example", "type": kind,
            "change": {"actions": actions or ["create"], "after": after,
                       "after_unknown": unknown or {}}}]}

class PlanTests(unittest.TestCase):
    def test_private_sql(self):
        self.assertEqual(inspect(plan("azurerm_mssql_server", {"public_network_access_enabled": False, "minimum_tls_version": "1.2"})), [])
    def test_public_sql(self):
        self.assertTrue(inspect(plan("azurerm_mssql_server", {"public_network_access_enabled": True, "minimum_tls_version": "1.2"})))
    def test_unknown(self):
        self.assertTrue(inspect(plan("azurerm_linux_virtual_machine", {}, {"disable_password_authentication": True})))
    def test_delete(self):
        self.assertTrue(inspect(plan("azurerm_resource_group", {}, actions=["delete"])))
    def test_public_nic(self):
        self.assertTrue(inspect(plan("azurerm_network_interface", {"ip_configuration": [{"public_ip_address_id": "example"}]})))
