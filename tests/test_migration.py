import unittest
from planner.migration import Workload, schedule

class PlannerTests(unittest.TestCase):
    def test_dependencies(self):
        self.assertEqual(schedule([Workload("app", ("db",)), Workload("db")], 2)["waves"], [["db"], ["app"]])

    def test_capacity(self):
        self.assertEqual(schedule([Workload("a", effort=2), Workload("b", effort=2)], 3)["waves"], [["a"], ["b"]])

    def test_cycle(self):
        self.assertEqual(set(schedule([Workload("a", ("b",)), Workload("b", ("a",))], 2)["blocked"]), {"a", "b"})

    def test_readiness(self):
        result = schedule([Workload("db", ready=False), Workload("app", ("db",))], 2)
        self.assertEqual(result["waves"], [])
        self.assertIn("readiness_gate", result["blocked"]["db"])
        self.assertIn("unresolved_dependencies", result["blocked"]["app"])

    def test_unknown_dependency(self):
        with self.assertRaises(ValueError):
            schedule([Workload("app", ("missing",))], 2)

    def test_duplicate(self):
        with self.assertRaises(ValueError):
            schedule([Workload("a"), Workload("a")], 2)

    def test_oversized(self):
        self.assertIn("capacity_exceeded", schedule([Workload("a", effort=3)], 2)["blocked"]["a"])

    def test_retain(self):
        self.assertIn("external_disposition_review", schedule([Workload("a", strategy="retain")], 2)["blocked"]["a"])

    def test_invalid_capacity(self):
        with self.assertRaises(ValueError):
            schedule([], 0)
