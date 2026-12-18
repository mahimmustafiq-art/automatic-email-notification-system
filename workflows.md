# Workflow Design

![Workflow Overview](workflow_diagram.png)

## Documented Workflow Responsibilities

The following table summarizes the workflow responsibilities described in the project documentation.

| Workflow | Documented Owner | Trigger / Schedule | Responsibility |
|---|---|---|---|
| WF-1 Registration Intake | Member 1 | Webhook | Receive and process registration submissions |
| WF-2 Error Handler | Member 1 | Error trigger | Documented best-effort handling of workflow errors |
| WF-3 Handoff Retry | Member 1 | Scheduled / manual | Retry handling for pending handoffs; documented as inactive |
| WF-5 Email Generation | Member 1 | Webhook | Generate and store bilingual confirmation email content |
| WF-N1 Confirmation Delivery | Member 3 | Scheduled / webhook | Documented confirmation delivery and cancellation/rescheduling branches |
| WF-N2 Reminder Processing | Member 3 | Scheduled | Reminder processing |
| WF-N3 Daily Reporting | Member 3 | Daily | Daily notification reporting |
| WF-N4 Follow-up Processing | Member 3 | Scheduled | Follow-up processing |
| WF-N5 Failure Alerts | Member 3 | Scheduled | Notification failure alert handling |

The owners, triggers and responsibilities above are taken from the team's project documentation. They should not be interpreted as confirmation that every workflow is currently deployed or operational.

## Workflow Design Notes

- WF-1 handles registration intake and initiates the documented processing flow.
- WF-5 is responsible for preparing and storing confirmation email content.
- The documented notification handoff separates email generation from email delivery.
- The workflow node historically named `Send To Member 2` refers to the handoff to the email-generation process; the name is a legacy label.
- WF-3 is documented as an inactive retry workflow.
- Reminder, follow-up, reporting and failure-alert workflows have different responsibilities and schedules.

## Implementation Availability

This repository includes one inactive test workflow JSON export for reference. Production n8n workflow JSON exports and the complete implementation files are not published.

The workflow descriptions and diagrams are provided as design references for technical review. They are not importable workflows, deployment instructions or a complete runnable implementation.

## Verification Scope

Historical team-reported test results and outstanding verification items are documented in [Testing Status](testing-status.md). A workflow's inclusion in this design document does not establish that it has passed end-to-end testing or is production-ready.
