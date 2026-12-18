# System Architecture

![Architecture](architecture_diagram.png)

## Documented Processing Flow

The documented registration-to-notification flow is:

Registration Form → WF-1 → `register_event_submission` → `notification_events` → WF-5 → `generated_emails` → `email_outbox` → WF-N1 → Gmail → `notification_log`.

This diagram and flow describe the project's architecture. They are provided for technical review and portfolio presentation, not as executable deployment instructions.

## Architectural Responsibilities

- **Registration intake (WF-1):** Receives registration submissions and initiates the registration process.
- **Database processing:** Handles documented registration rules, repeat-request protection and capacity-related decisions.
- **Email generation (WF-5):** Prepares and stores bilingual confirmation email content.
- **Notification handoff:** Uses a restricted database access pattern to identify eligible notification records.
- **Email delivery (WF-N1):** Represents the documented confirmation email delivery process.
- **Notification tracking:** Uses notification records to support delivery tracking and operational review.

## Design Considerations

The project documentation describes the following design decisions:

- The database is responsible for final registration and policy decisions.
- The email-generation process uses database-backed registration data.
- The documented handoff separates email generation from email delivery.
- A successful handoff response does not, by itself, prove that an email was delivered.
- Cancellation and rescheduling are documented as separate notification branches.

These descriptions reflect the documented design and team-reported implementation history. They are not a claim of independent verification or production readiness.

## Implementation Availability

This public repository is a documentation and portfolio showcase.

It does not include executable SQL source files, database migrations, database function definitions or n8n workflow JSON exports. The complete system cannot be recreated or deployed using this repository alone.

## Development Disclosure

AI-assisted tools, including Claude by Anthropic, were used during parts of the development and documentation process. The team is responsible for its testing activities and reported results. AI assistance should not be interpreted as independent test execution or verification.
