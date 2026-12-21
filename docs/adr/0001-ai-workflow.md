# 0001. Standard AI workflow from ai-boilerplate

- Status: accepted
- Date: 2026-12-19

## Context
We want every project to work with AI the same way: tool-agnostic, token-efficient, decisions kept in the repo.

## Decision
Use ai-boilerplate v0.4.1: `AGENTS.md` as the single instruction file (`CLAUDE.md` imports it), an orchestrator on the strongest model, workers on cheaper models routed by T-shirt size, decisions in `docs/`, repetitive work in `scripts/`.

## Options considered
- Tool-specific setup per project — drifts between projects, locks into one tool.
- Rely on AI memory features — not versioned, not shared, gets lost.

## Consequences
Same layout in every repo. Updating the workflow = re-run `ai-boilerplate adopt` on the repo.
