# INTEGRATION_GUIDE_FINAL (Member 1 + Member 3) - corrected final, 2026-11-22
*Corrected copy. Original is in `original_versions/`. This file is authoritative.*

## Data flow (one owner per step)
```
Form -> WF-1 (Member 1) -> register_event_submission -> notification_events
     -> WF-5 (Member 1) builds the ONE bilingual confirmation -> generated_emails
     -> view email_outbox (status 'ready' only)
     -> WF-N1 integrated (Member 3, every 5 min) -> Gmail -> notification_log (email_id)
Hourly/daily: WF-N2, WF-N4, WF-N5, WF-N3, WF-ERR (Member 3)
Separate branch: webhook /clinic-notify (cancel/reschedule only) - not fed by Member 1 today
```
- WF-5 writes the confirmation; WF-N1 only sends the stored `subject` + `body_html`. WF-1 hands off to WF-5 only.
- Member 2 has left the team.
- Duplicate guard: one email per submission (WF-5); WF-N1 skips `email_id` already logged; unique index `notification_log_one_sent_confirmation`.

## Database access (no service-role key for Member 3)
Role `m3_email_reader` via an n8n Postgres credential: SELECT on `email_outbox`, `m3_event_info`, `m3_registrations`; SELECT+INSERT on `notification_log` (INSERT limited by RLS to `sent`/`failed`/`alerted`). No UPDATE/DELETE, nothing on Member 1's five tables.

## Workflows
Integrated, inactive: `WF-N1_Booking_and_Cancellation_Notifications_integrated.json` (17 nodes: 10 original-path nodes + 7 confirmation-branch nodes), WF-N2..N5 integrated (only database nodes changed). Originals are kept unchanged.

## Status (honest)
| Item | Status |
|---|---|
| SQL 09 / 09b / 09c and verifications | Run by the owner. 09 verify 8/8; 09b first verify 7/8; 09c verify 7/7; 09b after 09c 8/8 PASS (privilege/policy level only) |
| Integrated JSON: valid, connections valid, inactive, placeholders | Static checks done |
| Real `m3_email_reader` login | **NOT TESTED** |
| n8n Cloud to Supabase Postgres (pooler / IPv6) | **NOT TESTED** |
| Postgres node `queryReplacement` behaviour | **NOT TESTED** |
| Execution of any integrated workflow | **NOT TESTED** |
| Real Gmail sending / inbox delivery | **NOT TESTED** |

## Setup order
1. SQL 09, 09b, 09c already run and verified (never rerun 09).
2. Owner sets the `m3_email_reader` password in the SQL Editor (never in files/chat).
3. n8n: Postgres credential + Gmail credential, import integrated workflows, pick credentials. **Keep inactive until the owner decides.**
4. Smoke test (not done): `select * from email_outbox limit 1;`
