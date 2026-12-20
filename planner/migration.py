"""Deterministic dependency-aware migration planning."""
from dataclasses import dataclass

@dataclass(frozen=True)
class Workload:
    name: str
    dependencies: tuple[str, ...] = ()
    effort: int = 1
    ready: bool = True
    strategy: str = "rehost"

STRATEGIES = {"rehost", "replatform", "refactor", "retain", "retire", "repurchase", "relocate"}

def schedule(workloads, capacity):
    if type(capacity) is not int or capacity <= 0:
        raise ValueError("Capacity must be a positive integer")
    items = list(workloads)
    inventory = {w.name: w for w in items}
    if len(inventory) != len(items):
        raise ValueError("Duplicate workload names")
    for w in items:
        if not w.name or type(w.effort) is not int or w.effort <= 0 or w.strategy not in STRATEGIES:
            raise ValueError("Invalid workload")
        if set(w.dependencies) - inventory.keys():
            raise ValueError(f"Unknown dependency for {w.name}")
    remaining = set(inventory)
    resolved = set()
    waves = []
    blocked = {}
    while remaining:
        eligible = sorted(n for n in remaining if set(inventory[n].dependencies) <= resolved)
        wave = []
        available = capacity
        for name in eligible:
            w = inventory[name]
            if not w.ready or w.strategy in {"retain", "retire"} or w.effort > capacity:
                continue
            if w.effort <= available:
                wave.append(name)
                available -= w.effort
        if not wave:
            break
        waves.append(wave)
        resolved.update(wave)
        remaining.difference_update(wave)
    for name in sorted(remaining):
        w = inventory[name]
        reasons = []
        if not w.ready:
            reasons.append("readiness_gate")
        if w.strategy in {"retain", "retire"}:
            reasons.append("external_disposition_review")
        if w.effort > capacity:
            reasons.append("capacity_exceeded")
        if set(w.dependencies) - resolved:
            reasons.append("unresolved_dependencies")
        blocked[name] = reasons
    return {"waves": waves, "blocked": blocked}
