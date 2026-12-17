# Security Audit Report: GitHub package
Date: 2026-12-04. Scope: every file in `01_GitHub_Package/` (66 files, 0.77 MB).

## Method
- Automated pattern scan of all text files for: Supabase secret keys, JWT-like tokens, database connection strings with passwords, real Supabase project URLs, n8n cloud hosts, Gmail addresses, known private strings (earlier real addresses and credential IDs), phone numbers, long random tokens, and any email address that is not an `example.com` / test domain. UUIDs were excluded from the scan because they are synthetic identifiers.
- Image metadata (EXIF and embedded info) and PDF metadata check.
- Manual review of exclusions (below).

## Results
| Pattern | Matches | Verdict |
|---|---|---|
| Supabase secret key (sb_secret_) | 0 | none |
| JWT-like token (eyJ...) | 0 | none |
| DB connection string with password | 0 | none |
| Non-placeholder Supabase URL | 0 | none |
| n8n cloud host | 0 | none |
| Gmail address | 0 | none |
| Known private strings | 0 | none |
| Phone number | 6 | false positives, explained below |
| Long random token | 47 | false positives, explained below |
| Email address other than example/test domains | 0 | none |

- **Phone number pattern:** matches are synthetic sample numbers in test SQL/scripts and the form placeholder, and numeric IDs inside official help-page URLs. None is a real phone number. They are not real numbers.
- **Long random token pattern:** matches are separator lines made of dashes and long SQL identifier names (for example constraint names). No tokens.

**Real credentials, keys, tokens, real hosts, real personal emails or phone numbers found: 0.**

- 2 image file(s) checked: no EXIF or embedded metadata.
- No PDF files in this package.
- Workflow exports in this package (if any): all `"active": false`; credential IDs are `REPLACE_AFTER_IMPORT`; Supabase host is the placeholder `https://YOUR-PROJECT-REF.supabase.co`; admin addresses are `admin@example.com`; the form token and webhook URL in the form are placeholders.
- Registration data in the package is synthetic (example.com addresses, sample names, a sample email with a synthetic reference ID). No real registration records.

## Deliberately excluded
- Internal handoff and planning documents (they describe private working notes), the draft status file, and the Loom script and video.
- Screenshots taken during testing: they show a personal email address, the n8n instance URL and a dark, blurry display. They could not be sanitized reliably, so none were used. Diagrams are generated from the project files instead.
- Unsanitized raw workflow exports.

## Needs your attention
- **AI-assistance disclosure:** the following file(s) contain the sentence that the project was prepared with AI assistance (Claude): SECURITY_AUDIT_REPORT.md, repository/README.md, repository/integration/sql/09c_revoke_anon_authenticated_notification_log.sql, repository/integration/sql/09b_m3_notification_log_policies.sql, repository/integration/sql/SQL_09_EVIDENCE.md, repository/docs/team-and-contributions.md, repository/docs/architecture.md. Keep, move or reword it at your discretion after reading the platform's current rules.
- `integration/tests/TEST_m3_insert_rls_check.json` (GitHub package only) writes one synthetic row to `notification_log` if run; it is inactive and has no result yet.
- The uploaded integrated WF-N1 file was cut off at its start; only its header (name and webhook node) was restored from Member 3's original WF-N1. This is noted in the project history; the repaired file is inactive and unchanged otherwise.
- Automated scans cannot prove a file is free of every sensitive value. Read each file once before publishing.
