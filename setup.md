# Setup and Deployment Limitations

## Repository Purpose

This repository is published as a project documentation and portfolio showcase.

It is intended to help reviewers understand the system's architecture, workflow responsibilities, database design and historical testing evidence.

It is not a ready-to-deploy application package.

## Why This Repository Cannot Be Deployed

The complete implementation artifacts are intentionally not included.

In particular, this repository does not provide:

- SQL source files or database migrations.
- Database function definitions.
- Production n8n workflow JSON exports (one inactive test workflow JSON is included for reference).
- The complete production-ready registration form integration and its backend dependencies.
- Production credentials, API keys or private configuration.

The documentation therefore cannot be followed as a complete installation procedure.

## Technologies Referenced

The project documentation describes an architecture involving:

- **n8n:** Workflow orchestration.
- **Supabase / PostgreSQL:** Database and data-access layer.
- **Gmail:** Email delivery.

These technologies describe the project's documented design. Their mention does not imply that a working hosted deployment is currently available.

## Configuration and Security Considerations

The historical project design discusses configuration values, webhook authentication, restricted database access and credential separation.

No real credentials, API keys, access tokens or private connection details should be published in this repository.

The documentation is not a substitute for the original implementation's configuration instructions or a security review.

## Testing and Demonstration

The project includes a demonstration video and documentation of historical team-reported testing.

- [Project Demo](https://youtu.be/Jk00cKLT918)
- [Testing Status and Evidence](testing-status.md)
- [System Architecture](architecture.md)
- [Workflow Design](workflows.md)
- [Database Design](database.md)

A demonstration or historical test report should not be interpreted as proof of a current production deployment.

## Deployment Status

This was developed as an academic course project. It has not been presented as a production service deployed for real users.

The public repository is intended for portfolio review and technical discussion, not direct installation, reuse or operation of the complete system.
