import unittest
from planner.assessment import build_plan
from planner.readiness import REQUIRED

class AssessmentTests(unittest.TestCase):
    def setUp(self):
        self.rows = [
            {"id": "db", "dependency": "", "effort": "2", "disposition": "replatform"},
            {"id": "app", "dependency": "db", "effort": "1", "disposition": "rehost"}]
        self.ready = dict.fromkeys(REQUIRED, True)

    def test_complete(self):
        self.assertEqual(build_plan(self.rows, {"db": self.ready, "app": self.ready}, 3)["waves"], [["db"], ["app"]])

    def test_missing_evidence(self):
        result = build_plan(self.rows, {"app": self.ready}, 3)
        self.assertEqual(result["waves"], [])
        self.assertIn("readiness_gate", result["blocked"]["db"])
        self.assertIn("unresolved_dependencies", result["blocked"]["app"])

    def test_duplicate(self):
        with self.assertRaises(ValueError):
            build_plan(self.rows + self.rows, {}, 3)
