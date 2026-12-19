---
title: Merge AI workflow kickoff into main and release/1.1.0
status: done
size: XS
agent: orchestrator
blocked-by:
spec:
---

## Goal
Bring `chore/ai-kickoff` (AGENTS.md, docs/, .agents/, scripts/) into `main` and `release/1.1.0` so every branch has the workflow.

## Done when
- [x] Owner's yes → `chore/ai-kickoff` merged into `main`.
- [x] `main` merged into `release/1.1.0` (or kickoff commit cherry-picked); `scripts/ai/sync.sh --check` passes there.

## Notes
main fast-forwarded to 6253968; release/1.1.0 merge d746c17 (conflict in tool/store/publish_appstore.py, kept VERSION = "1.1").
