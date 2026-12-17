# Architecture

![Architecture](images/architecture_diagram.png)

Registration form -> **WF-1** (Member 1) -> `register_event_submission` -> `notification_events` -> **WF-5** (Member 1) -> `generated_emails` -> view `email_outbox` (ready only) -> **WF-N1** (Member 3) -> Gmail -> `notification_log`.

## Rules the design follows
- WF-5 is the only source of the confirmation email. Member 3 sends the stored `subject` and `body_html`.
- The database makes final decisions on repeat requests, policy and capacity.
- WF-5 trusts only the event ID in a header and reads everything else from the database.
- Invalid generated emails are stored with error codes, answered with HTTP 200 and never retried or exposed to the sender.
- The cancellation/reschedule webhook in WF-N1 is a separate branch. Member 1's workflow does not send events to it.
- Handoff state `sent_to_member2` only means WF-5 answered with a success status. It does not mean an email was sent.

Development note: this project was prepared with AI assistance (Claude, by Anthropic) for drafting code, SQL and documentation. All tests were run and reported by the team; no result in this package was produced or confirmed by the AI.
