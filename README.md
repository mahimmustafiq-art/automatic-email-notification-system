# Automatic Email Notification System

A team-built event registration and automated email notification system using **n8n**, **Supabase (PostgreSQL)** and **Gmail**. The project demonstrates database-controlled processing, bilingual email generation, restricted data access and notification tracking.

> **Project status:** Academic course project. Not deployed for clients or presented as a production-ready package. See [Testing Status](testing-status.md) for reported results and outstanding verification.

## Project Demo

[Watch the Project Demo](https://youtu.be/Jk00cKLT918?si=Gsjp3zi2KuBfjXq6)

## Architecture

![System Architecture](architecture_diagram.png)

The documented processing flow:

1. A static HTML registration form submits data to the n8n intake workflow (**WF-1**).
2. Supabase/PostgreSQL applies repeat-request protection, per-email policy and seat-capacity decisions.
3. **WF-5** reads stored registration data, generates a bilingual English and Bangla confirmation email, and stores it.
4. Eligible messages are exposed through the `email_outbox` view to a restricted reader role.
5. Notification workflows cover confirmation delivery (**WF-N1**), reminders (**WF-N2**), daily reporting (**WF-N3**), follow-ups (**WF-N4**) and failure alerts (**WF-N5**).

![Workflow Overview](workflow_diagram.png)

These points describe the documented design and reported implementation. They do not imply that every workflow or production scenario has been independently verified.

## Technical Highlights

- n8n workflow orchestration.
- Supabase and PostgreSQL integration.
- Database-side registration validation and capacity rules.
- Bilingual confirmation email generation.
- Restricted database access for notification processing.
- Notification logging, reminders, follow-ups and operational reporting.
- Security controls and testing limitations documented for review.

## Repository Contents

This repository is intentionally published as a **documentation and portfolio showcase**. It contains selected documentation, diagrams, design references, reports, a sample email, the registration form and a test-only workflow export.

It does **not** contain:

- SQL source files, database migrations or database function definitions.
- Production n8n workflow JSON exports.
- Production credentials, API keys or private configuration.
- A complete deployable application package.

One inactive test workflow JSON is included for reference only. This repository is not sufficient to recreate, deploy or operate the complete system.

## Security and Access-Control Design

Documented controls include Row Level Security (RLS), restricted database access for notification processing, separation of registration and notification responsibilities, database-controlled recipient selection, credential separation and retry-related safeguards.

These are documented design and implementation claims, not a guarantee of independent security certification or production readiness.

See [Security Audit Report](SECURITY_AUDIT_REPORT.md) and [Security Policy](SECURITY.md).

## Testing and Verification

Historical team-reported test evidence is preserved in the repository. It is not equivalent to a fresh independent test run.

Areas with incomplete or outstanding verification include restricted-role INSERT behavior, n8n query replacement behavior, integrated notification workflows, real reminder and follow-up delivery, inbox placement, email-client rendering, independent Bangla copy review, hosted-domain CORS, real-crash error handling and load behavior.

See [Testing Status and Evidence](testing-status.md).

## Project Documentation

| Document | Description |
|---|---|
| [Architecture](architecture.md) | System architecture and data flow |
| [Workflow Design](workflows.md) | Workflow responsibilities |
| [Database Design](database.md) | Database structure and responsibilities |
| [Setup Overview](setup.md) | Setup context and limitations |
| [Credentials Policy](credentials.md) | Credential handling principles |
| [Testing Status](testing-status.md) | Reported evidence and outstanding checks |
| [Integration Guide](INTEGRATION_GUIDE_FINAL.md) | Integration design and historical guidance |
| [Notification Rules](NOTIFICATION_RULES.md) | Notification-related rules |
| [Email Table Design](E-2_EMAIL_TABLE_DESIGN.md) | Email table design reference |
| [Email Content Proposal](EMAIL_CONTENT_PROPOSAL.md) | Email content reference |
| [Team and Contributions](team-and-contributions.md) | Team context |
| [Project Notice](NOTICE.md) | Copyright and usage notice |

## Team and Contributions

This was developed as a **three-member Ostad course assignment**.

- **Khalid Mostafiq Mahim (Member 1):** registration intake, email generation, database functions, test plans and runners, and integration coordination.
- **Member 3:** sending, reminders, follow-ups, failure alerts, daily reporting and notification logging. Their name is not recorded in the project files and should only be added with their consent.
- **Member 2** left the team; email generation moved to Member 1.

No individual ownership of the entire project is claimed.

## Usage and Licensing

**All rights reserved. No open-source license is granted by this repository.** Public visibility is for portfolio presentation, technical review and demonstration purposes. It does not grant permission to reuse, reproduce, modify, redistribute, deploy or commercially exploit the project materials.

See [NOTICE.md](NOTICE.md).

## Development Disclosure

AI-assisted tools were used during parts of development and documentation. Project materials and testing history should be evaluated according to their documented scope; this disclosure does not imply independent verification.
