# Database

Tables (Member 1): `event_configurations`, `submissions`, `notification_events`, `execution_logs`, `generated_emails`.
Table (Member 3): `notification_log` (column `email_id` and a unique index for one sent confirmation per email, added by `integration/sql/09_m3_integration_access.sql`).

Functions: `register_event_submission`, `claim_handoff_events`, `complete_handoff`, `store_generated_email`.
Views: `email_outbox` (ready emails only), `m3_event_info`, `m3_registrations`.

Security: Row Level Security on all tables with no public policies; anonymous and authenticated roles hold no rights. Role `m3_email_reader`: SELECT on the three views; SELECT and INSERT on `notification_log` (INSERT limited by policy to status `sent`, `failed`, `alerted`); no UPDATE or DELETE; no rights on Member 1's tables.

Run order for a fresh project: `member1/sql/01` to `05`, then `07_email_generation_setup.sql`, `07_verify_email_setup.sql`, then Member 3's `01_notification_log.sql`, then the integration SQL (`09`, `09b`, `09c`) once each. Never rerun `09`. Read each file before running it.
