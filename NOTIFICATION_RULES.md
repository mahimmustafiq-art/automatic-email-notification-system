# NOTIFICATION_RULES.md

**Version:** v1.0. All values are configurable in each workflow's Settings node. The defaults are proposals, not team-approved.

| Rule | Default | Where |
|---|---|---|
| Reminder time | 24 hours before event start | WF-N2 `reminder_hours_before` |
| Reminder recipients | every registration with status `stored` and an email | WF-N2 |
| Follow-up time | 24 hours after event start, valid for 48 hours | WF-N4 `follow_up_hours_after` |
| Follow-up recipients | every `stored` registration (attendance unknown) | WF-N4 |
| Retry limit | 3 failed attempts per notification, 1 attempt per hour | `max_attempts` in WF-N2, N4, N5 |
| Permanent failure | reminder/follow-up with 3 failures and no `sent`; any other type with 1 failure | WF-N5 |
| Admin alert | one email per batch of new permanent failures, then rows marked `alerted` | WF-N5 |
| Daily report | 08:00 Asia/Dhaka, next 7 days of events | WF-N3 |
| Timezone | per event (`event_configurations.timezone`), fallback Asia/Dhaka | all |

Eligibility and edge cases:
- An event in the past, or with missing date/time/timezone, is skipped.
- A registration with `submission_status` other than `stored` is skipped.
- A reminder is not sent after the event has started.
- If an event time changes before the reminder is due, the next hourly run uses the new time. A reminder already sent is not sent again, even if the time changes later.
- Cancellation handling is limited to WF-N1 (cancel/reschedule events). Cancelled registrations are excluded from reminders and follow-ups because they are no longer `stored`.
