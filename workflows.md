# Workflows

![Workflow chains](images/workflow_diagram.png)

| Workflow | Owner | Trigger | Purpose |
|---|---|---|---|
| WF-1 Registration Intake | Member 1 | Webhook (Header Auth) | Validate, register, respond, hand off |
| WF-2 Error Handler | Member 1 | Error trigger | Best-effort log of crashed executions |
| WF-3 Handoff Retry | Member 1 | Schedule / manual | Retry unsent handoffs (kept inactive) |
| WF-5 Email Generation | Member 1 | Webhook | Build and store the bilingual email |
| WF-N1 (integrated) | Member 3 | Every 5 min + webhook | Send ready confirmations; cancel/reschedule branch |
| WF-N2 / N4 / N5 / N3 | Member 3 | Hourly / hourly / hourly / daily | Reminders, follow-ups, failure alerts, report |

Every exported workflow in this repository is **inactive** and uses placeholders. Original Member 3 workflows (`member3/workflows/original`) use a Supabase node; the integrated versions (`member3/workflows/integrated`) use Postgres nodes with the restricted role.

The node named `Send To Member 2` in WF-1 is a legacy name: it delivers the stored event to WF-5.
