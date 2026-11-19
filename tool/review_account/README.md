# App-review demo couple

Store reviewers sign in as `review@oboje.app` (Alex), already connected to
`review-partner@oboje.app` (Sam) with sample lists, expenses, a savings goal and
events. Both use the same password, kept only in the macOS keychain:

    security find-generic-password -a oboje -s oboje-review-account -w

Create (aborts if the accounts exist) / remove:

    PW=$(security find-generic-password -a oboje -s oboje-review-account -w)
    sed "s/__REVIEW_PASSWORD__/$PW/g" tool/review_account/create.sql > /tmp/ra.sql
    supabase db query --remote --yes -f /tmp/ra.sql && rm /tmp/ra.sql
    supabase db query --remote --yes -f tool/review_account/delete.sql

Created on the live project on 2026-11-19. Dates are relative to the run day,
so re-create the couple (delete, then create) if the data looks stale before a
later review.
