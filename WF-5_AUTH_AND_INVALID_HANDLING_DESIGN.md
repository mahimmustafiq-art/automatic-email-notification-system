# WF-5_AUTH_AND_INVALID_HANDLING_DESIGN.md

**Version:** v0.1, 2026-11-20. **Status:** DESIGN FOR OWNER APPROVAL. No workflow JSON, no SQL. WF-1, WF-2, WF-3 are not changed by this design except one configuration **value** (section 2.3).

Labels: **[EXISTING]** from files, **[PROPOSED]**, **[UNVERIFIED]**.

---

## 1. Purpose and placement
WF-5 `M1 - Email Generation` receives the handoff that WF-1 (first attempt) and WF-3 (retries) already send, builds the bilingual confirmation email, stores it through `store_generated_email` (see `E-2_EMAIL_TABLE_DESIGN.md`) and answers 2xx or an error. It never sends email and never tracks delivery (Member 3).

Existing behaviour it relies on [EXISTING]: one POST per claim with header `X-Event-Id` and the stored event JSON, 10-second timeout, success = any 2xx, no automatic HTTP retry, maximum 4 attempts enforced by the database, retries by WF-3 every 6 hours or manually.

## 2. Authentication (owner decision E-9)

### 2.1 Facts and the conflict
The owner's rules: separate Header Auth, secret only in n8n credentials, **do not change WF-1/WF-3 for this**. But the `Send To Member 2` node in WF-1 and WF-3 sends no authentication header [EXISTING], so a Header-Auth-protected handoff entry would reject it. Both rules cannot hold on the handoff path (details and options A/B/C in `PHASE_1_EXPANDED_REQUIREMENT_ANALYSIS.md` §13a).

### 2.2 Final design (option A, security by design) [PROPOSED]

| Entry | Used by | Protection |
|---|---|---|
| **Entry 1: handoff** (webhook, POST) | WF-1 and WF-3 | No caller secret. Safe because WF-5 **trusts nothing from the caller** (rules below) |
| **Entry 2: on-demand** (webhook, POST) | Member 3 / manual tests / later reminders | **Header Auth**, credential `M1 - Email Gen Token` (header `X-Email-Gen-Token`), value only in n8n credentials. **Reserved: not built in today's baseline** unless time remains |

Rules that make Entry 1 safe without a secret:
1. The only input used is `event_id` from the `X-Event-Id` header. The body is parsed only to check that its `event_id` equals the header; **no content from the body is used**.
2. WF-5 **reads the stored event payload from the database** (`notification_events`, by `event_id`) and builds the email from that. A caller cannot inject a name, event or address.
3. The recipient is taken by the database function from the stored submission (not from WF-5, not from the caller).
4. One email per `(submission, template)`: repeated or forged calls return the existing result and create nothing new.
5. The response contains **no personal data and no email content**: only `status` and `email_status`.
6. Event must exist; unknown event → 404, nothing stored.

What an attacker who finds the URL can do: waste n8n executions (trial budget) and cause a correct confirmation email to be generated slightly early. They cannot read data, change data, or direct an email to another person. The URL is therefore **not treated as a secret**; no security depends on hiding it. (Execution-budget abuse is the same exposure as the existing form webhook [EXISTING, L-14].)

### 2.3 What must be changed in WF-1/WF-3
Only the Config **values** `MEMBER2_WEBHOOK_URL` (set to WF-5 Entry 1's production URL) and `HANDOFF_ENABLED` (set to `"true"` for the test), as `SETUP_GUIDE.md` already instructs. No node, connection or logic is edited. WF-3 stays inactive until the owner decides. Note: Config values are exported inside the workflow JSON; the production URL must be replaced by a placeholder in public copies (the sanitize script's rules need a small extension, a local-tool change, not a workflow change).

### 2.4 Option B (only if the owner approves editing WF-1/WF-3)
Attach a Header Auth credential to the two `Send To Member 2` nodes and require it on Entry 1. Stronger caller authentication, but two working workflows are edited and must be re-tested. Not done without explicit approval.

## 3. Node design for WF-5 Entry 1 [PROPOSED]

| # | Node (name) | Type | Behaviour |
|---|---|---|---|
| 1 | Receive Handoff | Webhook POST, response via "Respond to Webhook" | Entry 1 |
| 2 | Config | Set | `SUPABASE_URL`, `WORKFLOW_NAME = "M1 - Email Generation"`, template registry version. No secrets |
| 3 | Check Request | Code | Header `X-Event-Id` must be a UUID; body must be a JSON object; body `event_id` (if present) must equal the header. Else → 400 |
| 4 | Load Event | HTTP Request (GET, REST) | Reads `event_payload` and `event_type` for that `event_id`. Timeout 10 s; Retry On Fail off; On Error = continue |
| 5 | Check Event | Code | Not found → 404. `event_type` must be `registration_submitted`. Payload `schema_version` must be `1.0` |
| 6 | Build Email | Code | Selects template `registration_confirmation` v1.0; builds subject, text body, HTML body from the stored payload; HTML-escapes every inserted value; formats dates and digits per `EMAIL_CONTENT_PROPOSAL.md` |
| 7 | Validate Email | Code | Rules in section 5.2; produces a list of codes |
| 8 | Store Email (RPC) | HTTP Request | Calls `store_generated_email`. Credential: existing `M1 - Supabase (apikey)`. Timeout 15 s; Retry On Fail off; On Error = continue |
| 9 | Map Store Result | Code | `stored` / `replay` → ok; rejected → code; call failed → 500 |
| 10 | Build Response | Code | Single exit, HTTP status + minimal JSON |
| 11 | Respond To Handoff | Respond to Webhook | **After** the record is stored. On Error = continue |
| 12 | Build Log Row / Write Execution Log | Code + HTTP | One best-effort row, 3 s timeout, errors ignored |

Settings: Retry On Fail **off** everywhere; no hidden retries; error workflow = `M1 - Error Handler` (as for WF-1/WF-3; WF-2 is currently inactive [EXISTING]); workflow timeout 30 s (generation is fast; the sender waits only 10 s) [PROPOSED, enforcement UNVERIFIED]; "save successful executions" off before demos (decision A3).

```mermaid
flowchart TD
    A["Receive Handoff"] --> B["Check Request"]
    B -- "bad" --> R400["400"]
    B --> C["Load Event from database"]
    C -- "call failed" --> R500["500: retry path"]
    C --> D{"Event found and valid type?"}
    D -- "no" --> R404["404 or 400"]
    D -- "yes" --> E["Build Email"]
    E --> F["Validate Email"]
    F --> G["Store Email (database function)"]
    G -- "call failed" --> R500
    G -- "stored / replay" --> OK["200 ok (ready or invalid)"]
    OK --> LOG["Best-effort log row"]
```

## 4. Responses and retry classification

| Situation | HTTP to the sender | Row stored? | Event after WF-1/WF-3 | Retried? |
|---|---|---|---|---|
| Email built and valid | 200 `ok`, `email_status: ready` | `ready` | `sent_to_member2` | no |
| Same event again (replay) | 200 `ok` | existing row | `sent_to_member2` | no |
| **Generated email invalid** (deterministic) | **200** `ok`, `email_status: invalid` | `invalid` + codes | `sent_to_member2` (means only "stage answered") | **no** (nothing to fix by retrying) |
| Header and body `event_id` differ / bad header | 400 | no | `failed` | only by a later claim; legitimate senders never cause it |
| Event not found | 404 | no | `failed` | n/a |
| Database read/write failure or timeout, unexpected error | 500 | no (or committed then answer lost: replay is safe) | `failed` | **yes**, by WF-3 / manual run, **within the approved 4 attempts** |

Because `event_status = sent_to_member2` cannot show "invalid", monitoring joins `notification_events` with `generated_emails` on `event_id`: events answered 2xx with no `ready` row, or with an `invalid` row, are the ones to review (owner-only query, to be written with the SQL step).

An invalid email is **never** counted as delivered: it is excluded from the view Member 3 reads, and no delivery state is created for it.

## 5. Invalid email handling (final design, owner decision E-7)

### 5.1 Principle
Deterministic failure → store as `invalid`, answer 2xx, log a warning. Recoverable failure → 5xx → existing retry path. Retry policy and the limit of 4 attempts are unchanged.

### 5.2 Validation rules (codes stored in `validation_errors`) [PROPOSED]
`RECIPIENT_INVALID` (email format, length ≤ 254, no whitespace/line breaks); `SUBJECT_EMPTY`; `SUBJECT_TOO_LONG` (> 150); `SUBJECT_HAS_NEWLINE`; `BODY_EMPTY`; `BODY_TOO_LARGE` (text > 20,000, HTML > 50,000); `PLACEHOLDER_UNRESOLVED` (leftover `{...}`, `undefined`, `null`); `TEMPLATE_UNKNOWN`; `REQUIRED_FIELD_MISSING` (event name, date, time, recipient name). WF-5 validates first; the **database function re-validates** and has the last word.

### 5.3 What is stored for an invalid email
A row with `email_status = invalid`, the codes, and whatever content could be built (subject/body may be empty), recipient copied from the stored submission. Never visible to Member 3's view. No personal data in logs.

### 5.4 Recovery
A later fix of a template does not automatically repair old `invalid` rows (rows are immutable, one per submission and template). Regeneration is a **manual owner action** (remove the invalid row in the SQL Editor, then replay the event). Documented as a limitation.

### 5.5 Logging [PROPOSED]
One `execution_logs` row per handled request, written last, 3 s timeout, errors ignored. `workflow_name` = `M1 - Email Generation`. Existing `stage` values only (`validate` for invalid content, `handoff` for stored, `structure` for bad requests): **no change to `execution_logs`**. `error_code` for invalid: `EMAIL_VALIDATION_FAILED` (free text column). `context` holds only event/email IDs, template id/version and the error codes. **No names, emails, subjects, bodies or payloads.**

## 6. Credentials and secrets
| Item | Where |
|---|---|
| `M1 - Supabase (apikey)` (existing) | n8n credential only; used by Load Event and Store Email |
| `M1 - Email Gen Token` (new, Header Auth, Entry 2 only) | n8n credential only |
| WF-5 production URL | Config values in WF-1/WF-3 and the n8n UI; replaced by a placeholder in public copies |
No secret appears in workflow JSON, documentation or public files.

## 7. Tests specific to this design (not run)
Entry 1 with correct `X-Event-Id` (ready); same event twice; header/body mismatch; unknown event; stored payload used even if the posted body is altered; database down during Load and during Store; forced invalid content (record stored, 2xx, not visible in the view); response lost then retry; log row contains no personal data; WF-1 end to end with `HANDOFF_ENABLED = "true"` on a demo event and cleanup afterwards; regression of T-3…T-5 and T-9.

## 8. Approval request
Confirm: option A for authentication (or choose B); WF-5 reads the stored payload by `event_id`; invalid = stored + 2xx + warning log; manual regeneration limitation; workflow name and node names above. After approval and after the E-2 design is approved, I prepare WF-5 as an importable JSON file (not before).
