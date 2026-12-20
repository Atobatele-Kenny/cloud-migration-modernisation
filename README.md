# Cloud Migration & Modernisation

I approached migration planning as a dependency and resource allocation problem. A workload may be technically ready to move but still be constrained by its upstream services, operational readiness or the capacity of the migration team.

This independent reference implements a deterministic wave planner using an explicit workload inventory, readiness gates and per-wave effort limits.

## Run

Requires Python 3.10 or later; CI targets 3.12. No external dependencies or cloud credentials.

```bash
python3.12 -m unittest discover -s tests -v
python3.12 -m planner examples/inventory.json
```

## Model

Each workload has a name, dependencies, positive integer effort, readiness flag and operator-selected migration strategy. A dependency must be completed in an earlier wave. The planner greedily packs eligible workloads in alphabetical order within each wave's capacity. Unscheduled workloads are returned with blocking reasons.

This is a heuristic, not a globally optimal scheduler. It assumes each wave succeeds before the next begins, and does not discover dependencies, infer readiness, choose strategies automatically or perform migration. Cycles remain unresolved and require investigation. Retain and retire dispositions require external review.

See [migration design](docs/design.md) and [cutover runbook](docs/cutover.md). The inventory is synthetic.
