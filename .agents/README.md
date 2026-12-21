# .agents/

Tool-agnostic source of truth for AI setup. Edit here, never in `.claude/` (generated).

- `config.env` — models for orchestrator and worker tiers.
- `agents/` — worker definitions. New agent: copy `agents/_TEMPLATE.md`, fill every section, run `scripts/ai/sync.sh`.
- `skills/` — project skills (Agent Skills format, read natively by Codex and `npx skills`). Synced into `.claude/skills/`.

`scripts/ai/sync.sh` generates `.claude/agents/*.md`, links `.claude/skills/*`, and sets the orchestrator model in `.claude/settings.json`.
