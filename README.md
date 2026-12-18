# Automatic Email Notification System

A team-built event registration and automated email notification platform designed with **n8n**, **Supabase (PostgreSQL)** and **Gmail**.

The project demonstrates a structured registration-to-notification pipeline, database-controlled processing, bilingual email generation, restricted data access and notification tracking.

> **Project status:** Academic course project. Not deployed as a production service and not offered as a ready-to-use package.

## Project Demo

[Watch the Project Demo](https://youtu.be/Jk00cKLT918)

![System Architecture](architecture_diagram.png)

*Architecture overview. This diagram is provided for technical understanding; it is not an executable system.*

## Project Overview

The system was designed to manage event registrations and related email notifications through coordinated workflows and database operations.

Its documented processing flow includes:

1. **Registration intake:** A registration form submits data to the n8n intake workflow.
2. **Database validation:** Supabase database logic handles registration rules, repeat-request protection and capacity-related decisions.
3. **Email generation:** The email-generation process uses stored registration data to prepare a bilingual English and Bangla confirmation message.
4. **Controlled handoff:** A restricted database access pattern provides the email-sending component with eligible notification data.
5. **Notification processing:** The documented workflow design covers confirmation emails, reminders, follow-ups, failure alerts and daily reporting.
6. **Notification tracking:** Notification records provide a basis for tracking sending activity.

These points describe the documented project design and reported implementation. They should not be interpreted as a claim that every workflow or production scenario has been independently verified.

## Architecture

The project separates registration intake, database-side processing, email generation and notification delivery.

Key documented components include:

- **WF-1:** Registration intake.
- **WF-5:** Confirmation email generation.
- **WF-N1:** Confirmation email delivery.
- **WF-N2:** Reminder processing.
- **WF-N3:** Daily reporting.
- **WF-N4:** Follow-up processing.
- **WF-N5:** Failure alert handling.

See the [Architecture Documentation](architecture.md) and [Workflow Design](workflows.md) for further details.

![Workflow Overview](workflow_diagram.png)

## Technical Highlights

- n8n-based workflow orchestration.
- Supabase and PostgreSQL database integration.
- Database-side registration validation and processing rules.
- Bilingual email content generation.
- Restricted data-access design for notification processing.
- Notification logging and operational reporting.
- Documented security controls and testing considerations.

The [Database Design](database.md) describes the data model and database responsibilities at a documentation level. It does not provide executable SQL source files.

## Repository Contents

This repository is intentionally published as a **project documentation and portfolio showcase**.

It contains selected documentation, diagrams, design references, reports and demonstration materials.

It does **not** contain:

- SQL source files, migrations or database function definitions.
- Production n8n workflow JSON exports. One inactive test workflow JSON export is included for reference.
- A complete deployable application package.
- Production credentials, API keys or private configuration.

These implementation artifacts are intentionally excluded. The repository is therefore not sufficient to recreate, deploy or operate the complete system.

## Security and Access-Control Design

The project documentation describes security-oriented design considerations, including:

- Row Level Security (RLS).
- Restricted database access for notification processing.
- Separation of registration and notification responsibilities.
- Database-controlled recipient selection.
- Credential separation and secret-handling practices.
- Controlled handoff and retry-related logic.

These are documented design and implementation claims, not a guarantee of independent security certification or production readiness.

See the [Security Audit Report](SECURITY_AUDIT_REPORT.md) for its scope and limitations.

## Testing and Verification

Testing evidence was reported during the team's project development. The repository preserves documentation of reported test results and scenarios that remained incomplete or unverified.

Historical team-reported results are not equivalent to a fresh independent test run.

See [Testing Status and Evidence](testing-status.md) for the details, limitations and outstanding verification items.

## Project Documentation

| Document | Description |
|---|---|
| [Architecture](architecture.md) | System architecture and data flow |
| [Workflow Design](workflows.md) | Workflow responsibilities and processing design |
| [Database Design](database.md) | Database structure and responsibilities |
| [Setup Overview](setup.md) | High-level setup context and limitations |
| [Credentials Policy](credentials.md) | Credential types and handling principles |
| [Testing Status](testing-status.md) | Reported test evidence and outstanding checks |
| [Integration Guide](INTEGRATION_GUIDE_FINAL.md) | Integration design and historical guidance |
| [Notification Rules](NOTIFICATION_RULES.md) | Notification-related rules |
| [Email Table Design](E-2_EMAIL_TABLE_DESIGN.md) | Email table design reference |
| [Email Content Proposal](EMAIL_CONTENT_PROPOSAL.md) | Email content reference |
| [Team and Contributions](team-and-contributions.md) | Team context and contribution notes |
| [Project Notice](NOTICE.md) | Copyright and usage notice |

## Team and Contributions

This project was developed as a multi-member Ostad course assignment.

Contribution details and project ownership context are documented in [Team and Contributions](team-and-contributions.md).

No claim is made here that one contributor independently created every part of the project.

## Usage and Licensing

**All rights reserved. No open-source license is granted by this repository.**

This repository is publicly visible for portfolio presentation, technical review and demonstration purposes. Public visibility does not grant permission to reuse, reproduce, modify, redistribute, deploy or commercially exploit the project's documentation or implementation.

The underlying SQL source and n8n workflow exports are intentionally not published.

Please refer to [NOTICE.md](NOTICE.md) for the project's copyright and ownership notice.

## Development Disclosure

AI-assisted tools were used during parts of the project's development and documentation process. The project materials and testing history should be evaluated according to their documented scope; no independent verification is implied by this disclosure.
