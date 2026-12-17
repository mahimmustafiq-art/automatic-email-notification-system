# Setup (summary)

1. Create a Supabase project. Run the SQL files in the order given in `docs/database.md`, one file at a time in the SQL Editor. The editor shows only the last statement's result.
2. In n8n, create the credentials listed in `docs/credentials.md`.
3. Import the workflow JSON files you need. Imports are inactive.
4. In each workflow's `Config` node set `SUPABASE_URL` to `https://<your-project-ref>.supabase.co`. Pick the credential on every node that lists one.
5. Set the Error Workflow in each workflow's settings if you use one.
6. Keep `HANDOFF_ENABLED` at `false` until you intentionally test the chain. Save and publish after changes.
7. Edit the two constants in `member1/form/event_registration_form.html` (webhook URL and form token). The token is a light gate, visible in the page source.
8. Replace every `admin@example.com` placeholder with a test inbox before running Member 3's report or alert workflows.

Nothing in this repository was deployed for real users.
