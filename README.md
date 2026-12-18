# Automatic Email Notification System

A registration-to-confirmation-email pipeline built with **n8n**, **Supabase (PostgreSQL)** and **Gmail**. A registration is validated and stored once; a single bilingual (English, then Bangla) confirmation email is generated from the stored data; a separate workflow sends it and keeps a log.

> **Status:** course project. Not deployed for clients. See [Testing status](docs/testing-status.md) for exactly what has and has not been verified.

![Architecture](docs/images/architecture_diagram.png)
*Generated diagram from the project files; not a screenshot.*

## Team
This is a **three-member team project** (Ostad course assignment).
- **Khalid Mostafiq Mahim (Member 1):** registration intake, email generation (workflow, table, view, read-only role), database functions, test plans and runners, integration coordination.
- **Member 3:** sending, reminders, follow-ups, failure alerts, daily report and the notification log. Member 3 gave permission to include their contribution; their name is not recorded in the project files, so add it with their consent: `[Member 3 name]`.
- **Member 2** left the team; email generation moved to Member 1.
No individual ownership of the whole project is claimed.

## What it does
1. A static HTML form posts a registration to the n8n intake workflow (**WF-1**).
2. A Supabase function applies repeat-request protection, per-email policy and seat capacity in one transaction.
3. **WF-5** reads the stored event, builds the email (every inserted value HTML-escaped) and stores it. The recipient is copied by the database from the stored registration, never from the request.
4. Only `ready` emails appear in the view `email_outbox`. A restricted role (`m3_email_reader`) reads that view.
5. Member 3's **WF-N1** confirmation sender, reminders (WF-N2), follow-ups (WF-N4), failure alerts (WF-N5) and daily report (WF-N3) work from that data.

## Repository layout
| Path | Content |
|---|---|
| `member1/` | SQL, workflows (WF-1, WF-2, WF-3, WF-5), form, test runners, sample email |
| `member3/` | Original workflows, integrated workflows (restricted role), SQL, rules |
| `integration/` | Integration guide, SQL 09/09b/09c with verification files and evidence, a test-only workflow |
| `docs/` | Architecture, workflows, database, setup, credentials, testing status, team |

## Safeguards
Row Level Security on all tables with no public policies; anonymous and authenticated roles hold no rights; functions use the invoker's rights with a fixed search path and are executable by the service role only; the service key stays in n8n credentials and is never shared with the sending module; a maximum of 4 handoff attempts is enforced by the database.

## Testing status (summary)
- INSERT verification through the restricted role (a test workflow exists; no result yet)
- n8n queryReplacement behavior on INSERT
- Integrated WF-N1 (confirmation sender and cancellation/reschedule webhook)
- Real reminder and follow-up emails with data
- Inbox placement (a test message landed in Spam)
- Real mail clients and dark mode (only one browser view of the generated email was checked)
- Independent review of the Bangla wording (author review only)
- Hosted-domain CORS, error-workflow behavior on a real crash, load behavior

Details and evidence: [docs/testing-status.md](docs/testing-status.md).



## Project Demo: https://youtu.be/Jk00cKLT918?si=Gsjp3zi2KuBfjXq6
## Setup
See [docs/setup.md](docs/setup.md) and [docs/credentials.md](docs/credentials.md). No secret is included in this repository; all workflow exports are inactive and use placeholders.

## License and ownership
**All rights reserved (provisional).** Public visibility does not grant a license to use, copy or redistribute beyond what GitHub's Terms of Service allow (viewing and forking). Team ownership and publication permissions are still being confirmed. See [NOTICE.md](NOTICE.md).

Development note: this project was prepared with AI assistance (Claude, by Anthropic) for drafting code, SQL and documentation. All tests were run and reported by the team; no result in this package was produced or confirmed by the AI.
