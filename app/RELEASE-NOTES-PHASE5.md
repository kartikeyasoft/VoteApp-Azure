# Phase 5 release notes

This package is a source-level correction and UI refresh based on the uploaded `app.zip`.
The Spring Boot 2.6.5 / Java 17 architecture and `app-ver.jar` artifact name are retained.

Before production rollout:
- Back up the Azure MySQL database and review the migration SQL.
- Confirm actual table names and columns; the migration assumes `user` and `candidate`.
- Existing plaintext passwords are supported temporarily and upgraded to BCrypt on successful login. Plan to remove this compatibility fallback after migration.
- Create/promote a controlled administrator account; no default admin is created.
- Run Maven tests/build in your development environment. This review environment did not have Maven installed, so no successful Maven build is claimed.
- This is a demo voting application, not a certified election system.
