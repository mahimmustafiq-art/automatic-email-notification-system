# E-2_EMAIL_TABLE_DESIGN.md

**Version:** v0.1, 2026-11-20. **Status:** DESIGN FOR OWNER APPROVAL. No SQL exists. Nothing here is executed. Existing tables, functions, grants, RLS and `DATA_CONTRACT.md` are **not changed** by this design.

Labels: **[EXISTING]** from project files, **[PROPOSED]** new, **[UNVERIFIED]** not checked on a live system.

---

## 1. Goal and principles

Store each generated email once, exactly as it will be sent, so that Member 3 can send it without calling my workflow, without touching registration tables, and without a service-role key.

Principles taken from the existing design [EXISTING]: store first; database function is the final authority; RLS on with no policies; no rights for `anon`/`authenticated`; only the server side writes; no personal data in logs; no secrets in files.

## 2. Alternatives considered

| Alternative | Why not |
|---|---|
| Put the email into `notification_events` | That table is the handoff record with an approved shape and CHECKs; adding bodies changes a shared structure and mixes two concerns |
| Store only template id + variables, render at send time | Cannot prove what was sent; every sender must re-implement templates |
| A separate `email_templates` table | Not needed for one baseline template; templates live in WF-5 (versioned) |
| Push only (webhook to Member 3), no table | Not durable if Member 3 is offline; no audit |
| **One new table + one write function + one read-only view** | Chosen |

## 3. Entity relationship [PROPOSED]

```mermaid
erDiagram
    submissions ||--o{ generated_emails : "has emails"
    notification_events ||--o| generated_emails : "confirmation of one event"
    generated_emails {
        uuid email_id PK
        uuid submission_id FK
        uuid event_id FK "nullable, unique"
        text template_id
        text template_version
        text language
        text recipient_email
        text subject
        text body_text
        text body_html
        text email_status "ready or invalid"
        jsonb validation_errors
        timestamptz send_not_before "nullable"
    }
```
Correlation chain: `submission_id` → `event_id` → `email_id`. Member 3 correlates on `email_id` (and may show `event_id`).

## 4. Table `generated_emails` [PROPOSED]

| Column | Type | Null | Default | Rules |
|---|---|---|---|---|
| `email_id` | uuid | NO | random UUID | **Primary key** |
| `submission_id` | uuid | NO | – | FK → `submissions`, no cascade |
| `event_id` | uuid | YES | – | FK → `notification_events`, no cascade. Set for the confirmation; NULL for emails not caused by an event (later reminders) |
| `template_id` | text | NO | – | Format check `^[a-z0-9_]{3,64}$`. The list of known ids is checked by the function (so adding a template needs no table change). Baseline: `registration_confirmation`. Reserved: `registration_reminder_24h`, `registration_followup` |
| `template_version` | text | NO | – | Format `major.minor`, e.g. `1.0` |
| `language` | text | NO | – | `en`, `bn` or `en-bn` (baseline: `en-bn`) |
| `recipient_email` | text | NO | – | Copied by the **function** from the stored submission, lowercase, ≤ 254. Not format-checked in the table, because an invalid address must still be storable as `invalid` (owner decision E-7) |
| `recipient_name` | text | NO | – | Copied from the submission, ≤ 100 |
| `subject` | text | YES | – | ≤ 500 for any row. For `ready`: 1-150 characters, no CR/LF |
| `body_text` | text | YES | – | ≤ 20,000. For `ready`: not empty |
| `body_html` | text | YES | – | ≤ 50,000. Optional |
| `email_status` | text | NO | – | `ready` or `invalid` (section 6) |
| `validation_errors` | jsonb | NO | `[]` | JSON array of short codes. `ready` ⇒ empty array; `invalid` ⇒ at least one code. Codes only, no content |
| `send_not_before` | timestamptz | YES | – | Earliest send time. NULL = send now. Lets reminders be pre-generated later without a schema change |
| `created_at` | timestamptz | NO | now() | |

**No `updated_at`, no sending columns.** Rows are immutable.

### Constraints and indexes [PROPOSED]
| Object | Purpose |
|---|---|
| UNIQUE `(submission_id, template_id)` | One email per registration and template: **idempotency** |
| UNIQUE `(event_id)` where not null | One email per event (correlation, at-least-once delivery safe) |
| CHECK `ready` rules (subject 1-150, no CR/LF, body not empty, errors empty) | Never store a half-built "ready" email |
| CHECK `invalid` has ≥ 1 error code | Invalid is always explained |
| CHECK language, status, lowercase email, length caps, errors is an array | Data integrity |
| Partial index `(send_not_before, created_at)` where `email_status = 'ready'` | Fast outbox scan |
| FKs without cascade | Same style as existing tables; deletion order matters (section 9) |

Storage estimate: typical email < 10 KB; at 10,000 registrations about 100 MB, below the Free plan's 500 MB **[UNVERIFIED plan limits]**. Fine for assignment scale.

## 5. Write path: function `store_generated_email` [PROPOSED]

Same pattern as the three existing functions: `SECURITY INVOKER`, fixed `search_path = public, pg_temp`, typed parameters, execute only for `service_role`.

**Inputs:** `p_event_id`, `p_template_id`, `p_template_version`, `p_language`, `p_subject`, `p_body_text`, `p_body_html`, `p_validation_errors` (jsonb array), `p_send_not_before` (default NULL).

**What the function does (in this order):**
1. Looks up the event and its submission. Unknown event → rejected `EVENT_NOT_FOUND`.
2. **Takes recipient and name from the stored submission, not from the caller.** A workflow bug cannot send an email to a different person.
3. If a row for `(submission_id, template_id)` exists → returns it unchanged (`replay`).
4. Re-validates the content itself (subject length/no line break, body not empty, recipient format, template id known). The function is the **final authority**: any failure adds a code and the row is stored as `invalid`.
5. Inserts one row (`ready` or `invalid`) in one statement; a unique-key race is treated as `replay`.
6. Returns `{outcome: stored | replay | rejected, error_code, email_id, email_status}`. Never returns content, seat numbers or internals.

Unexpected errors are not swallowed: the call fails and WF-5 answers a 5xx (retry path).

## 6. Status management

Three separate layers. Only the first two are mine.

| Layer | Field | Values | Writer | Meaning |
|---|---|---|---|---|
| Handoff to generation [EXISTING] | `notification_events.event_status` | `created`, `retrying`, `sent_to_member2`, `failed` | Existing functions | `sent_to_member2` now only means **"the generation stage answered 2xx"**. It does **not** mean a valid email exists and does **not** mean an email was sent |
| Generation result [PROPOSED] | `generated_emails.email_status` | `ready`, `invalid` | `store_generated_email` | `ready` = may be sent. `invalid` = never to be sent, **never counted as delivered** |
| Sending and delivery | Member 3's own tables | Member 3 decides | Member 3 | Sent, failed, retrying, bounced |

Retry rules (owner decision E-7): deterministic failures (invalid content) are stored as `invalid` and answered 2xx, so no pointless retry. Recoverable failures (database/network) answer 5xx and use the existing claim/retry path with the **approved maximum of 4 attempts**. Sending retries are Member 3's; I recommend they also cap attempts and retry only temporary errors.

Reserved, not used now: a `cancelled` status (if registration cancellation is ever built).

## 7. Access control [PROPOSED]

| Principal | Table `generated_emails` | View `email_outbox` | Function `store_generated_email` |
|---|---|---|---|
| `anon`, `authenticated`, PUBLIC | nothing | nothing | no execute |
| `service_role` (my n8n only) | SELECT, INSERT | – | EXECUTE |
| `m3_email_reader` (new, for Member 3) | **nothing** | **SELECT only** | no execute |
| Table owner (SQL Editor) | all | all | all |

Details:
- RLS **on**, **no policies** (same as the four existing tables).
- Supabase gives new objects in `public` default rights to `anon`/`authenticated`/`service_role`. The SQL must therefore **explicitly revoke** and then grant only the rows above (this is what `03_security.sql` did for the existing tables). Execute on the new function is also revoked from PUBLIC first.
- No UPDATE or DELETE for any application role. Cleanup is done only by the owner in the SQL Editor.

### View `email_outbox` [PROPOSED]
Read-only, shows **only `ready` rows** and only the columns a sender needs: `email_id`, `event_id`, `submission_id`, `template_id`, `template_version`, `language`, `recipient_email`, `recipient_name`, `subject`, `body_text`, `body_html`, `send_not_before`, `created_at`. `invalid` rows and `validation_errors` are not visible to Member 3, so an invalid email cannot be picked up by mistake. The view runs with its owner's rights, so the reader role does not need any right on the table; RLS does not block the owner [UNVERIFIED until the verification script runs].

### Read-only role `m3_email_reader` [PROPOSED]
- LOGIN role, no inherited rights, not a member of any other role, `CONNECTION LIMIT` small (for example 3), short statement timeout.
- Rights: connect, usage on schema `public`, SELECT on the view. **Nothing else.**
- **The password is never in a file or chat.** The SQL file creates the role without a password; you set it yourself in the SQL Editor and give it to Member 3 privately. Rotation = set a new password; revoking access = `NOLOGIN`.

## 8. How Member 3 reads the data

**Primary path [PROPOSED]:** Member 3's n8n uses a **Postgres credential** with the role `m3_email_reader` (connection details from the Supabase "Connect" dialog; for custom roles on the shared pooler the user name has the form `role.project-ref`). Flow on Member 3's side: select rows from `email_outbox` that are not yet in Member 3's own send log (matched on `email_id`), oldest first, limited batch; send; record the result in **their** table with a unique `email_id`, so the same email can never be sent twice.

**Why this path:** no service-role key leaves n8n; read-only; works while either side is offline; auditable.

**What I verified:** official Supabase help pages say custom LOGIN roles are supported on direct connections and on the shared pooler, with the shared-pooler user name `[ROLE].[PROJECT-REF]`. Community reports show failures for custom roles through the shared pooler in some projects, and direct connections on the Free plan are IPv6-only, which n8n Cloud may not reach. **So this path is [UNVERIFIED] for our project and n8n Cloud and must be smoke-tested first** (a 5-minute check by Member 3: connect, `select` from the view, expect only `ready` rows).

**Fallbacks if the smoke test fails**
| Fallback | Effect |
|---|---|
| F1. WF-5 also pushes each `ready` email to a Member 3 webhook with its own Header Auth | Member 3 needs an endpoint and retry handling; the table stays the source of truth |
| F2. Supabase Auth user + policy | More setup, and open sign-up must be disabled [UNVERIFIED]; not recommended today |
| F3. Share the service-role key | **Rejected** by the owner |

## 9. Impact check before any change

| Area | Impact |
|---|---|
| Existing tables, functions, workflows, contract | **None changed** |
| `05_verify_setup.sql` | It reports "other functions/tables/views in `public`" as **WARN** (not FAIL) once the new objects exist. I will not edit `05`; a new separate verification script (new objects, grants, RLS, role rights) is part of the SQL step |
| `cleanup_test_data.sql` | It deletes `notification_events`, then `submissions`. With the new FKs it will **fail** if generated emails exist. A new cleanup order is needed: `generated_emails` first. The existing file stays as is |
| `06_behavior_tests.sql` / `06b` | Unaffected (they create no generated emails) |
| Security configuration | One new LOGIN role (password set by you), no change to service-role key, anon or authenticated rights |
| Supabase REST API exposure | Table and view sit in `public`, so the revoke step is essential; the verification script must prove `anon`/`authenticated` have no access |
| Personal data | New table stores names, emails and message text: same protection as `submissions`; logs stay free of it; delete old rows manually if needed |
| Data contract | `DATA_CONTRACT.md` DC-3/DC-4 (proposals for the departed Member 2 and for Member 3) become historical. A **new** `EMAIL_GENERATION_CONTRACT.md` will describe the new interface; nothing existing is edited without your approval |
| Plan limits | Connection count and storage on Free [UNVERIFIED] |

## 10. Test points for the SQL step (to be run by the owner, recorded honestly)
Write function: valid, invalid content, replay, unknown event, recipient taken from submission, unique race. Table rules: ready/invalid CHECKs, no UPDATE/DELETE for application roles. Access: `anon` and `authenticated` blocked on table and view; `m3_email_reader` sees only `ready` rows through the view and nothing from other tables. Connection smoke test for Member 3. None of this has been run.

## 11. Approval request
Please confirm (or change): table `generated_emails`; one email per `(submission_id, template_id)`; immutable rows; `invalid` rows hidden from Member 3; the function copies the recipient from the stored submission; view + read-only role as the primary path; fallback order F1 then F2; new files only (no change to existing SQL). After your approval I prepare the SQL files, still without running anything.
