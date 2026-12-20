# Migration design

Discovery precedes planning. Record application ownership, data flows, identity dependencies, network paths, licensing, recovery objectives and operational constraints. Validate dependencies with owners and observed telemetry.

Select a migration disposition using business and technical evidence: rehost, replatform, refactor, retain, retire, repurchase or relocate. The planner accepts this decision rather than inferring it.

Readiness requires a reviewed target architecture, tested recovery, connectivity, access, monitoring and owner approval. The boolean readiness flag represents an external gate, not an automated certification.

For each wave W, sum of workload effort must not exceed capacity C. For every dependency edge u -> v, wave(u) must precede wave(v). Effort is a relative planning unit, not elapsed time. The greedy scheduler is deterministic but may use more waves than an optimal solution.

Mutual dependencies may require coordinated migration or redesign; this implementation does not automatically collapse cycles. A retained dependency may remain accessible through hybrid connectivity, but that must be assessed outside the planner before changing the inventory.
