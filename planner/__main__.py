import argparse
import json
from pathlib import Path
from .migration import Workload, schedule

def main():
    p = argparse.ArgumentParser(description="Offline migration wave planner")
    p.add_argument("inventory")
    args = p.parse_args()
    config = json.loads(Path(args.inventory).read_text())
    print(json.dumps(schedule([Workload(**w) for w in config["workloads"]], config["capacity"]), indent=2))

if __name__ == "__main__":
    main()
