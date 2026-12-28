# Scripts

Repetitive work lives here, not in prompts. Rule: same manual steps twice → script (ask the `automator` worker).
Each script: `set -euo pipefail`, `--help`, dry-run flag if it changes files.

| Script | What | Example |
|---|---|---|
| `codegen.sh` | gen-l10n + build_runner (`--watch` to keep running) | `scripts/codegen.sh` |
| `check.sh` | Format, analyze, tests — same as CI `test` job | `scripts/check.sh --codegen` |
| `ai/sync.sh` | Regenerate tool-specific AI files from `.agents/` | `scripts/ai/sync.sh` |
| `ai/gemini.sh` | Ask Gemini Neon via `agy`, else Gemini CLI (read-only) as researcher or reviewer | `scripts/ai/gemini.sh reviewer --diff main "Review the auth change"` |
| `tasks.sh` | Task board from `docs/tasks/` | `scripts/tasks.sh --ready` |
| `tasks.sh --graph` | Mermaid task dependency graph | `scripts/tasks.sh --graph` |
| `ai/log-task.sh` | Append a finished task to `docs/metrics/tasks.csv` | `scripts/ai/log-task.sh --task 0007 --size M --agent developer --minutes 25` |
| `ai/report.sh` | Metrics report with charts → `docs/metrics/REPORT.md` | `scripts/ai/report.sh --usage` |
| `ai/git-guard.sh` | Claude Code hook that blocks destructive git commands | (automatic) |

## Existing app tooling (`tool/`)

| Script | What |
|---|---|
| `tool/build_store.sh` | Signed store builds (ipa / appbundle) from `env/prod.json` |
| `tool/store_screenshots.sh` | Store screenshots from demo data |
| `tool/setup_push.sh` | FCM / APNs setup |
| `tool/setup_apple_revoke.sh` | Sign in with Apple revocation secrets |
| `tool/site/build_pages.py` | Build oboje.app homepages (8 languages), feature pages and sitemap; `--check` reports stale pages |
| `tool/site/build_images.py` | Website phone screens and link-preview images from the store captures |
| `tool/add_siri_language.rb` | Add a language to the Siri / App Intents target |
| `tool/review_account/` | Seed the App Review demo couple |

## Script candidates (write when done the second time)

| Candidate | Would do |
|---|---|
| `scripts/deploy-functions.sh` | `supabase functions deploy <name>` for one or all Edge Functions, with a dry run listing what changed |
| `scripts/bump-version.sh` | Bump `pubspec.yaml` version+build and `AppConfig.appVersion` together; print the store-notes files to update |
| `scripts/new-migration.sh` | Create a dated `supabase/migrations/YYYYMMDDHHMMSS_<slug>.sql` from a template (additive-only checklist) |
| `scripts/arb-check.sh` | Fail when any ARB file is missing a key that `app_en.arb` has |
