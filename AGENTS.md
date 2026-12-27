# oboje_app

Oboje: productivity for two. Local-first Flutter app for two people's shared lists, money and calendar (iOS + Android, Supabase backend). Live in both stores since 2026-12-10.

Full context: `docs/PROJECT.md`. Terms: `docs/GLOSSARY.md`. Decisions: `docs/adr/`.

<!-- ai-boilerplate:start v0.4.1 — managed block, edit via ai-boilerplate, not by hand -->
## How we work

### Session start / end
- Start: read the newest `docs/handoffs/*.md`, then `scripts/tasks.sh --status doing`. Continue from there.
- End (or context getting long): `/handoff` → save to `docs/handoffs/YYYY-MM-DD-HHMM.md`.
- After each verified M+ task: `scripts/ai/log-task.sh --task <id> --size <S> --agent <a> --model <m> --minutes <n> --result ok|redo`.
- After XL or a task that went badly: `/retro` → `docs/retros/`.

### Roles
- **Orchestrator** = the session the human talks to. Runs on the strongest model available (`.agents/config.env` → `ORCHESTRATOR_MODEL`). Only the orchestrator talks to the human.
- **Workers** = agents in `.agents/agents/`. They get a brief from the orchestrator, do one job, return a report. They never talk to the human and never spawn other agents.

### Size every task first (T-shirt)
| Size | Signal | Who | Process |
|---|---|---|---|
| XS | 1 file, <15 min, obvious | orchestrator itself | just do it |
| S | few files, clear scope, no design choice | orchestrator itself | do it, run checks |
| M | one feature/bug, one module | 1 worker (`standard` model) | brief → developer → tester |
| L | several modules or a design choice | workers, in sequence | `/to-spec` → task file → developer(s) → tester → reviewer + Gemini reviewer, ADR if a choice was made |
| XL | multi-session, unclear edges | workers, parallel where independent | `/grill-with-docs` → `/to-spec` → `/to-tickets` (task files) → per-ticket M/L flow → Gemini reviewer |

Pick the cheapest model that can do the job: `light` (haiku) for mechanical/lookup work, `standard` (sonnet) for code. Details and brief/report formats: `docs/workflow/orchestration.md`.

### Talk short
- To the human: Serbian, caveman style (`/caveman` skill, must be on). No filler, no recap, no "I will now…". Code, paths, numbers exact.
- Full sentences only for: security risk, irreversible action, the human is confused.
- Briefs to workers and their reports: English, follow the templates, nothing extra.

### Gemini = second pair of eyes (read-only)
`scripts/ai/gemini.sh researcher|reviewer "<brief>"` runs Gemini CLI headless. Gemini never edits files; only Claude does.
- Reading > `GEMINI_RESEARCH_MIN_FILES` files or large docs → Gemini researcher.
- Every L/XL before merge → Gemini reviewer (`--diff <base>`) in addition to the Claude `reviewer`.
- Exit code 3 = Gemini unavailable → use the Claude `researcher`/`reviewer` worker instead.

### Decisions live in files, not memory
- Never rely on tool/chat memory for project facts. If it matters later, write it down in the repo.
- Hard-to-reverse or surprising choice → ADR in `docs/adr/` (copy `0000-template.md`).
- Small choice / convention → one line in `docs/decisions-log.md`.
- New domain term → `docs/GLOSSARY.md`. Use glossary terms in code and talk.

### Tasks
L/XL work is tracked in `docs/tasks/NNNN-slug.md` (copy `0000-template.md`; frontmatter: status, size, agent, blocked-by). Board: `scripts/tasks.sh`. Update status as work moves.

### Diagrams
Explain structure with Mermaid in markdown (GitHub renders it): modules and data flow in `docs/ARCHITECTURE.md`, task graph via `scripts/tasks.sh --graph`, metrics via `scripts/ai/report.sh`.

### Script repetitive work
Same manual steps done twice → write a script in `scripts/`, list it in `scripts/README.md`, use the script from then on. LLM time is for judgment, not repetition.

### Skills
Use the Matt Pocock skills (`mattpocock/skills`): `/grill-with-docs` before any L/XL work, `/to-spec`, `/to-tickets`, `/implement`, `/tdd`, `/diagnosing-bugs`, `/code-review`, `/handoff` when a session gets long. Need a capability no skill covers? Search with `/find-skills` first, then **propose** the skill (link + what it does) and install only after the human says yes; log it in `docs/decisions-log.md`. Never install skills on your own. Destructive git commands are blocked by `scripts/ai/git-guard.sh`. Project skills live in `.agents/skills/`. Run `scripts/ai/sync.sh` after changing `.agents/` (regenerates `.claude/` and `.gemini/`).
<!-- ai-boilerplate:end -->

## Project rules
<!-- Project-specific rules go here: stack, commands (build/test/lint), conventions. `/kickoff` fills this. -->
Stack: Flutter 3.47.2 / Dart ^3.13.2, BLoC/Cubit, get_it + injectable, auto_route, freezed, Drift, Supabase, RevenueCat, FCM, Sentry, MightyS Pulse. Why: `docs/adr/0002`–`0005`.

### Commands
- Setup: `flutter pub get && scripts/codegen.sh` (needs `env/dev.json`; never edit or commit `env/*.json`).
- Codegen after touching ARB, freezed, injectable, drift, json or routes: `scripts/codegen.sh`.
- Check (= CI `test` job): `scripts/check.sh` — `dart format --set-exit-if-changed lib test`, `flutter analyze`, `flutter test --exclude-tags integration --timeout 60s`.
- Run: `flutter run --dart-define-from-file=env/dev.json`.
- Build (CI): `flutter build ios --no-codesign --dart-define-from-file=env/dev.json`, `flutter build apk --debug --dart-define-from-file=env/dev.json`.
- Store builds: `tool/build_store.sh` (uses `env/prod.json`); only with the owner's yes.
- Integration tests (real Supabase, tag `integration`): see `README.md` → *Test*; never in CI.

### Conventions
- Feature = `lib/features/<name>/{domain,data,presentation}`, tests mirrored in `test/features/<name>`.
- Screens (`@RoutePage()`) ≤ 80 lines, other widgets ≤ 100, any `build()` ≤ 50.
- No `Colors.*` outside theme files: `AppColors` / `AppSizes` / `AppTextStyles`. Reuse `lib/shared/widgets` (`App*`).
- Every user-facing string in all 8 ARB files (en source; hr, de, fr, es, it, pt = Brazilian, tr). Native strings and push texts too. Use the `localizer` worker.
- Every feature ships Pulse analytics events (`lib/core/analytics`) and a test that they fire. Reviewers check this.
- Plus gates go through `PlusAccess` with a `PlusFeature`.
- Never `.watch().first` on a Drift stream.
- DB: additive migrations only in `supabase/migrations/`; old app versions must keep working. Load the `supabase` and `supabase-postgres-best-practices` skills first. The orchestrator applies non-destructive migrations to production with the linked CLI; destructive ones need the owner's yes.
- Edge Functions: `supabase/functions/<name>`, deploy with `supabase functions deploy <name>`.
- Sentry project `oboje` is this app; resolve fixed issues with `--in @next`.

### Git and release
- Branches: `feat/*`, `fix/*`, `chore/*` from `main`; release branches `release/x.y.z`. Small conventional commits, push the working branch regularly.
- Merge to `main`, force-push, store submission and production deploys of the site only with the owner's yes.
- Version: `pubspec.yaml` `version` and `AppConfig.appVersion` together; store notes in all 8 languages under `store/`.
- Before every release branch is submitted: Gemini Neon read-only review (`scripts/ai/gemini.sh reviewer --diff main "<scope>"`).
