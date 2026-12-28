# Decisions log

Small decisions and conventions, newest first. One line each: `YYYY-MM-DD — decision — why`. Hard-to-reverse choices go to `adr/` instead.

- 2026-12-28 — Installed skills `social`, `ai-seo`, `directory-submissions` (coreyhaines31/marketingskills, MIT, without `evals/`) — owner said yes; organic reach work. Our own rules win over theirs: no mass "alternatives" pages, no cold outreach, posting only with the owner's yes
- 2026-12-28 — Site homepages are built from `tool/site/` (template + one JSON per language), Plus benefits read from the ARB files — 8 languages can’t be kept in step by hand; support and legal pages stay English
- 2026-12-28 — Feature pages say what Oboje does not do (more than two people, who owes whom) — honest fit keeps wrong installs and bad ratings away
- 2026-12-28 — Private admin dashboard (`admin.oboje.app`, separate private repo `oboje-admin`) on Cloudflare Workers behind Cloudflare Access, reading Supabase only through `service_role`-only `admin_*` RPCs — owner visibility without exposing secrets or user content
- 2026-12-27 — Welcome screen: one filled button (start without an account); Apple, Google and email live in a sheet behind "Sign in" — owner: too many buttons, must look clean and premium
- 2026-12-27 — Store title is "Oboje: Shared Lists & Budget" (search terms per language), `en-GB` and `es-MX` added in the App Store — owner's choice, data in `docs/aso.md`
- 2026-12-26 — Spanish says "la otra persona", not "tu pareja" (which only means a romantic partner); Thanks uses a thumbs-up, not a heart — see ADR 0006
- 2026-12-26 — Store category Productivity first, Lifestyle second; "couples" stays only in the hidden App Store keywords — people still search for it
- 2026-12-26 — Apple sign-in hidden on Android — it needs a web flow (Services ID, callback) that is not set up, so every attempt failed
- 2026-12-19 — Orchestrator model = Opus 5.5 (`claude-opus-5-5`) — owner choice at kickoff
- 2026-12-19 — `scripts/ai/gemini.sh` uses `agy --mode plan` (Gemini Neon) when installed; Gemini CLI not installed — see ADR 0005
- 2026-12-19 — Added `mobile` worker — native iOS/Android work (widgets, App Intents, signing) needs its own checklist
- 2026-12-19 — Added `localizer` worker — 8 languages for every string, native pass
- 2026-12-20 — No GDPR Art. 27 EU representative for now; placeholder removed from `site/privacy/` — owner accepted the low enforcement risk for a small non-EU developer; revisit when EU revenue grows
- 2026-12-19 — Installed skills `supabase` and `supabase-postgres-best-practices` (supabase/agent-skills) — owner said yes; Supabase/RLS/migration guidance
- 2026-12-19 — `ai-check.yml` runs only AI-file and task-board checks; project checks stay in `ci.yml` — no duplicate CI minutes
- 2026-12-19 — Tasks stay in `docs/tasks/`, not GitHub Issues — owner confirmed at kickoff
- 2026-12-19 — Kickoff docs written on `chore/ai-kickoff` from `main`; `launch/1.0.0` is stale (main is ahead)
- 2026-12-19 — Project created from ai-boilerplate v0.4.1 — standard AI workflow across projects
