# 0005. Claude workers implement; Gemini Neon (agy) critiques and reviews

- Status: accepted
- Date: 2026-12-19

## Context
Since 2026-12-09 Gemini Neon (via the `agy` CLI) implemented features while Opus orchestrated. Neon's weekly quota ran low fast (about 10 % per feature), but its read-only reviews found real bugs that tests missed. The boilerplate's `scripts/ai/gemini.sh` expects the Gemini CLI, which is not installed.

## Decision
Orchestrator: Opus 5.5 (`claude-opus-5-5`). Implementation: Claude workers (`sonnet`, `haiku` for mechanical work). Gemini Neon is used only for plan critique and a read-only review of every L/XL change and every release branch, through `scripts/ai/gemini.sh` with the `agy` backend (`--mode plan`). Exit 3 (quota) → Claude `reviewer` instead.

## Options considered
- Neon implements (2026-12-09 mode) — burns the weekly quota; leaves nothing for reviews.
- Claude only — loses the second model's independent bug finding.

## Consequences
Replaces the "Gemini Neon implements" pairing from 2026-12-09. `.gemini/agents` get Neon model ids (only relevant when opened in Gemini CLI). Reverse by setting `GEMINI_BACKEND=gemini` in `.agents/config.env`.
