# Repository Maintenance Checklist

This checklist applies to the existing public GitHub repository:
`mahimmustafiq-art/automatic-email-notification-system`

## Repository status
- The repository is already public.
- Keep the repository public.
- Preserve all files already uploaded to GitHub.
- Do not delete, privatize, or silently replace existing project files.
- Do not upload unpublished SQL source files, database migrations, or production workflow JSON exports.

## Before proposing changes
- [ ] Review the complete diff and confirm no existing files were deleted.
- [ ] Confirm existing public files remain tracked.
- [ ] Check documentation for outdated or contradictory statements.
- [ ] Check that no real credentials, API keys, tokens, or private configuration have been introduced.
- [ ] Keep test data synthetic and clearly identified.
- [ ] Preserve attribution and contribution notes without inventing contributor identities or permissions.

## Quality checks
- [ ] Run `python3 scripts/validate_repo.py`.
- [ ] Run `git diff --check`.
- [ ] Review GitHub Actions workflow configuration.
- [ ] Confirm issue templates and pull request template are present.
- [ ] Review the security reporting instructions in `SECURITY.md`.
- [ ] Review the contribution instructions in `CONTRIBUTING.md`.

## Change management
- [ ] Work on a feature branch.
- [ ] Review changes before staging or committing.
- [ ] Do not commit, push, merge, or change repository visibility without explicit owner approval.
- [ ] Review the final GitHub diff after an approved push.
- [ ] Add the project demo URL to the README manually when ready.

## Publication and ownership notes
Public visibility is the owner's current repository decision. This checklist does not claim independent confirmation of course publication rules, institutional approval, or ownership of every team contribution. Preserve the existing compliance and attribution disclosures.
