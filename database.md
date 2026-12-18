# Database Design

This document summarizes the database architecture described in the team's project documentation. It is intended for technical review and portfolio presentation.

It is not an executable database specification or deployment guide.

## Documented Data Model

The project documentation identifies the following database objects.

### Tables

**Registration and email-generation domain**

- `event_configurations`
- `submissions`
- `notification_events`
- `execution_logs`
- `generated_emails`

**Notification domain**

- `notification_log`

The documentation describes `notification_log` as tracking notification delivery activity, including email references and delivery statuses.

### Functions

The documented database functions include:

- `register_event_submission`
- `claim_handoff_events`
- `complete_handoff`
- `store_generated_email`

These functions represent database-side registration processing, handoff coordination and email storage responsibilities.

### Views

The documented views include:

- `email_outbox`
- `m3_event_info`
- `m3_registrations`

The project design describes `email_outbox` as exposing eligible email records for notification processing.

## Security and Access-Control Design

The project documentation describes the following database security decisions:

- Row Level Security (RLS) enabled on application tables.
- No public access policies intended for anonymous or authenticated users.
- A restricted database role named `m3_email_reader`.
- Read access to selected notification-related views.
- Restricted notification logging permissions.
- No intended direct access from the notification role to the registration domain's underlying tables.

The documented notification logging policy restricts permitted status values to `sent`, `failed` and `alerted`.

These are descriptions of the team's documented design and reported implementation. They are not a fresh database inspection, independent security assessment or guarantee of production security.

## Database Processing Responsibilities

The documented architecture separates responsibilities across the registration, email-generation and notification domains.

1. Registration processing validates incoming registration requests.
2. Database-side logic applies registration rules and coordinates event records.
3. Email-generation processing stores confirmation content.
4. A restricted access pattern exposes eligible notification data.
5. Notification processing records delivery activity.

See [System Architecture](architecture.md) for the broader processing flow.

## Implementation Availability

This public repository intentionally does not include:

- SQL source files.
- Database migrations.
- Function definitions.
- Executable schema creation scripts.
- Database credentials or private configuration.

Consequently, this document does not provide a runnable schema, SQL execution order or instructions for recreating the database.

The complete database implementation is not available from this repository.

## Verification

Historical team-reported database test results and outstanding verification items are described in [Testing Status](testing-status.md).

Those results should be interpreted within their documented test scope. They do not establish that the current database implementation is independently verified or production-ready.
