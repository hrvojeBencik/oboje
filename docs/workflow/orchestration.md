# Orchestration

How the orchestrator splits, routes and checks work. `AGENTS.md` has the short version.

## 1. Size the task

Ask: how many files/modules, is there a design choice, can it be verified quickly?

| Size | Rough scope | Typical examples |
|---|---|---|
| XS | 1 file, few lines | typo, rename, config value, one-line fix |
| S | 1–3 files, no design choice | small bug with known cause, add a field, tweak a test |
| M | one feature/bug inside one module | new endpoint, new component, bug needing diagnosis |
| L | several modules or one real design choice | new subsystem, schema change, refactor across modules |
| XL | more than one session, edges unclear | new product area, migration, rewrite |

If unsure between two sizes, pick the larger one. Re-size if scope changes mid-task and say so.

## 2. Route it

| Size | Orchestrator does | Delegates to | Model |
|---|---|---|---|
| XS, S | everything | nobody | orchestrator model |
| M | brief, verify result | `developer`, then `tester` | standard |
| L | spec (`/to-spec`), brief, verify, ADR | `developer` (one per module), `tester`, `reviewer` | standard |
| XL | grill (`/grill-with-docs`), spec, tickets (`/to-tickets`), integrate | per-ticket M/L flow, parallel when tickets don't block each other | standard; `light` for lookups/docs |

Light-model workers (`researcher`, `documenter`, `automator`) can be used at any size for mechanical sub-steps.
Specialists: `designer` (UI), `devops` (CI/CD, infra), `db-engineer` (schema, migrations), `security-auditor` (read-only audit; always on L/XL touching auth, payments or user data).

### Gemini routing
Gemini CLI is called via `scripts/ai/gemini.sh`, headless, plan (read-only) mode. It answers; it never edits.

| When | Call |
|---|---|
| Need to read more than `GEMINI_RESEARCH_MIN_FILES` files, a large doc set, or a whole module to answer a question | `scripts/ai/gemini.sh researcher "<brief>"` |
| L/XL work is done, before merge | `scripts/ai/gemini.sh reviewer --diff <base> "<brief>"` (plus the Claude `reviewer`) |
| ADR with a real trade-off | optional: `scripts/ai/gemini.sh reviewer "<ADR path + question>"` as a second opinion |

Exit codes: 0 ok, 3 Gemini unavailable (not installed / not signed in) → route to the Claude worker, 1 other error.
Gemini calls can take minutes: run them with a long command timeout (e.g. 10 min) or in the background.
Treat Gemini output like any worker report: verify before acting, disagreements between reviewers go to the human.
`consultant` is for a second opinion on a design choice before an ADR. It never edits.

## 3. Brief format (orchestrator → worker)

```
TASK: <one line, glossary terms>
SIZE: <XS..XL>
CONTEXT: <files/docs to read first, max ~5 paths>
DO: <bullets>
DON'T: <bullets: out of scope, files not to touch>
DONE WHEN: <checkable criteria, e.g. "tests in X pass">
REPORT: standard
```

Give paths, not pasted content. The worker reads them itself.

## 4. Report format (worker → orchestrator)

```
STATUS: done | blocked | partial
CHANGED: <file paths>
CHECKS: <commands run + result>
NOTES: <max 5 bullets: surprises, risks, follow-ups>
DECISIONS: <choices made that the orchestrator should record, or "none">
```

## 5. Verify and record

- Orchestrator checks DONE WHEN itself (run the test command, read the diff). Do not trust a report blindly.
- DECISIONS from reports → ADR or `docs/decisions-log.md`.
- New terms → `docs/GLOSSARY.md`.
- Same manual sequence seen twice → ask `automator` for a script.

## 6. Models

Set in `.agents/config.env`:

- `ORCHESTRATOR_MODEL` — strongest available on the subscription (`fable` if available, else `opus`).
- `MODEL_STANDARD` — default for code workers (`sonnet`).
- `MODEL_LIGHT` — mechanical/lookup workers (`haiku`).
- `GEMINI_*` — Gemini models for `gemini.sh` and `.gemini/agents`.

Each agent file declares `model_tier: standard|light`. `scripts/ai/sync.sh` turns that into the tool-specific model. The orchestrator may override per call (e.g. a trivial M on `light`) and should say why.
