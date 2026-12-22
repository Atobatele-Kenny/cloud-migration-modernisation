"""Join reviewed discovery records to evidence and migration scheduling."""
import csv
import json
import argparse
from .migration import Workload, schedule
from .readiness import assess

def build_plan(rows, evidence, capacity):
    workloads = []
    assessments = {}
    for row in rows:
        name = row["id"]
        if name in assessments:
            raise ValueError(f"Duplicate inventory ID: {name}")
        result = assess(evidence.get(name, {}))
        assessments[name] = result
        workloads.append(Workload(name=name,
            dependencies=tuple(x.strip() for x in row["dependency"].split(";") if x.strip()),
            effort=int(row["effort"]), ready=result["ready"], strategy=row["disposition"]))
    return {"readiness": assessments, **schedule(workloads, capacity)}

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("inventory")
    parser.add_argument("evidence")
    parser.add_argument("--capacity", type=int, required=True)
    args = parser.parse_args()
    with open(args.inventory, newline="") as inventory, open(args.evidence) as evidence:
        print(json.dumps(build_plan(csv.DictReader(inventory), json.load(evidence), args.capacity), indent=2))

if __name__ == "__main__":
    main()
