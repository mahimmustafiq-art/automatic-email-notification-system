# Credentials

No secret is stored in this repository. Credentials exist only in n8n and Supabase.

| n8n credential | Type | Used by |
|---|---|---|
| `M1 - Form Token` | Header Auth (`X-Form-Token`) | WF-1 webhook |
| `M1 - Supabase (apikey)` | Header Auth (`apikey`) | Member 1 workflows only |
| `M3 - Postgres (m3_email_reader)` | Postgres (session pooler, port 5432, SSL require) | Integrated Member 3 workflows |
| `Gmail account` | Gmail OAuth2 | Sending workflows |

Rules
- Never give the Supabase service-role key to the sending module.
- The `m3_email_reader` password is set by the project owner in the Supabase SQL Editor and entered only in the n8n credential form.
- If a key or password is ever exposed, rotate it immediately.
- Do not commit screenshots of credential pages.
