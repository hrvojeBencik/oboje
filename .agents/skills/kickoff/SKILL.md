---
name: kickoff
description: Interview the human about a freshly created project and turn the answers into docs, ADRs, folder structure and project rules. Run once, right after /new-project or adopting ai-boilerplate.
disable-model-invocation: true
---

# Kickoff

Goal: after this, any agent can open the repo, read `AGENTS.md` + `docs/`, and know what to build, how, and why — without asking the human again.

## 0. Preflight (report problems, don't block)
- `/caveman` available? If not: tell the human to run `ai-boilerplate install-skills`. Caveman is required for this workflow.
- `/find-skills` available? Same fix if not.
- `/grill-with-docs` available? If not: same fix; until then grill without it, one question at a time.
- `scripts/ai/gemini.sh researcher --dry-run "ping"` and `command -v gemini`: note whether Gemini is available. If not, Claude workers cover its jobs.

## 1. Read first
`AGENTS.md`, `docs/PROJECT.md`, `docs/GLOSSARY.md`, `docs/ARCHITECTURE.md`, `docs/adr/`. In an existing repo also skim the code layout, package manifests and CI config, and answer from the code whatever it already answers. Don't ask the human what the repo already tells you.

## 2. Grill
Use `/grill-with-docs` (the `grilling` + `domain-modeling` skills): rounds of numbered questions, a recommended answer for each, so the human can accept with "ok". Ask in the human's language (`HUMAN_LANGUAGE`). Walk these branches in order and stop each when it is resolved:

1. Problem and users — who hurts, how today.
2. Goals, non-goals, what "done v1" means.
3. Constraints — deadline, budget, platforms, compliance, scale.
4. Domain — the core nouns and verbs → `docs/GLOSSARY.md` as you go.
5. Stack — language, framework, DB, hosting. Each real choice → ADR.
6. Modules and boundaries — what talks to what → `docs/ARCHITECTURE.md`, including the Mermaid diagram.
7. Quality — test strategy, lint/format, CI, review rules. Put the real commands into `.github/workflows/ai-check.yml` (replace the TODO step).
8. Workflow — branching, release. Tasks live in `docs/tasks/` (already configured in `docs/agents/issue-tracker.md`); only change it if the human wants GitHub Issues. Run `/setup-matt-pocock-skills` to confirm.
9. Agents — defaults: developer, tester, reviewer, consultant, researcher, documenter, automator, designer, devops, security-auditor, db-engineer. Remove ones the project will never use (e.g. `designer` for a CLI). Add specialists it needs (e.g. `mobile`, `performance`) with `/add-agent`.
10. Skills — does the stack have well-known skills (framework, cloud)? Search `/find-skills`, propose, install only on a yes.
11. Repetition — what will be done over and over (seed data, deploys, codegen)? → list as script candidates in `scripts/README.md`.

## 3. Write
- `docs/PROJECT.md` — every section filled or explicitly `n/a`. Move unresolved items to *Open questions*.
- `docs/GLOSSARY.md`, `docs/ARCHITECTURE.md`, one ADR per real decision (`docs/adr/NNNN-*.md`).
- `AGENTS.md` → *Project rules*: exact build/test/lint/run commands, conventions. Don't touch the managed block.
- Small conventions → `docs/decisions-log.md`.
- First tasks → `docs/tasks/NNNN-*.md` (`scripts/tasks.sh --next-id`).

## 4. Scaffold
Propose the folder tree (one code block). After a yes, create the folders with minimal stubs (README per module, config files the stack needs). No feature code unless asked.

## 5. Finish
1. `scripts/ai/sync.sh`
2. Show `git status --short` and ask before committing. On a yes: `git add -A && git commit -m "chore: kickoff"`.
3. Tell the human, terse, in their language: what was written, open questions, suggested first task with its T-shirt size.
