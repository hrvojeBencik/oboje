---
name: add-agent
description: Create a new worker agent from the project's agent template. Use when the human asks for a new kind of worker or kickoff finds a job no existing worker covers.
---

# Add agent

1. Check `.agents/agents/` — if an existing worker covers the job, say so and stop.
2. Copy `.agents/agents/_TEMPLATE.md` to `.agents/agents/<name>.md`.
3. Fill every section. Rules:
   - One job only. The name says the job (`migrator`, not `helper`).
   - `description`: what + when to pick it, one sentence — the orchestrator routes on this.
   - `model_tier: light` unless the job needs reasoning over code (`standard`).
   - `tools`: the minimum. Read-only roles get no `edit`/`write`/`bash`.
   - Keep the shared *Don't* bullets and the standard *Report* section unchanged.
4. Run `scripts/ai/sync.sh`.
5. Add a line to `docs/decisions-log.md`: `YYYY-MM-DD — added <name> worker — <why>`.
