# Testing status

Results below were run and reported by the team (one run each unless noted), against synthetic data. Evidence rules: nothing is marked PASS without a reported result; static review is not execution.

| Check | Result |
|---|---|
| Database setup checks | 89 PASS, 0 FAIL |
| Database behavior tests | 47 PASS, 0 FAIL |
| Concurrency tests | 3 PASS, 1 PARTIAL (lock waiting not observed) |
| Intake workflow live tests | 14 run: 12 PASS, 1 PASS with a documented status-code deviation (HTTP 422 instead of 400), 1 PARTIAL |
| Email generation, end to end | 11 HTTP checks PASS; 28 database checks PASS |
| Forged request body cannot change the recipient | PASS (one case, one run) |
| Anonymous and authenticated roles blocked (SQL, 14 checks) | PASS |
| Restricted role privilege check (10 checks) | PASS (privilege calculation only) |
| Integration SQL verifications | 09: 8/8 PASS; 09b: 8/8 PASS (after 09c); 09c: 7/7 PASS |
| Restricted-role login through an n8n Postgres credential (session pooler, port 5432, SSL) | Connection test succeeded (owner-reported) |
| Integrated WF-N3 (daily report) | Read 6 demo events through the restricted role; Gmail node returned SENT; the message arrived in the recipient Spam folder (owner-reported, screenshots reviewed) |
| Integrated WF-N2, WF-N4, WF-N5 | Executed manually on the empty-data path: nothing due, nothing sent (owner-reported, screenshots reviewed) |

## Not tested
- INSERT verification through the restricted role (a test workflow exists; no result yet)
- n8n queryReplacement behavior on INSERT
- Integrated WF-N1 (confirmation sender and cancellation/reschedule webhook)
- Real reminder and follow-up emails with data
- Inbox placement (a test message landed in Spam)
- Real mail clients and dark mode (only one browser view of the generated email was checked)
- Independent review of the Bangla wording (author review only)
- Hosted-domain CORS, error-workflow behavior on a real crash, load behavior

## Notes
- Privilege and policy checks are calculations, not proof of every write path.
- Integrated workflows were executed manually (not activated). One separate inactive test workflow JSON export is included in this repository. Production workflow JSON exports are not published.
- A test message sent through Gmail arrived in the recipient's Spam folder; inbox delivery is not demonstrated.
