import unittest
from planner.readiness import assess, REQUIRED

class ReadinessTests(unittest.TestCase):
    def test_all(self):
        self.assertTrue(assess(dict.fromkeys(REQUIRED, True))["ready"])

    def test_missing(self):
        self.assertFalse(assess({})["ready"])

    def test_non_boolean(self):
        gates = dict.fromkeys(REQUIRED, True)
        gates["network_tested"] = "true"
        self.assertEqual(assess(gates)["outstanding"], ["network_tested"])
