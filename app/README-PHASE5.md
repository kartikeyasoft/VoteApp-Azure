# VoteSphere / VoteApp – corrected application (Phase 5)

## Preserved platform
- Spring Boot **2.6.5**
- Java **17**
- Spring Security 5 (the Spring Boot 2.6.5 managed version)
- Thymeleaf, Spring Data JPA, MySQL Connector/J
- Existing Maven artifact remains `target/app-ver.jar`
- Existing table names `user` and `candidate` are preserved.

## What changed
### Functionality
- Phone numbers are `String` values (`VARCHAR(15)`), not numeric values.
- Registration uses a validated form object; role and voting status are assigned server-side.
- Email is normalized to lowercase and checked for duplicates.
- Voting is performed in one database transaction. The voter row is locked before checking status; the candidate vote is incremented and voter status updated together.
- Candidate defaults are seeded only when a candidate name is missing. Existing candidate IDs and vote totals are not reset.
- Admin dashboard reads candidates dynamically instead of assuming exactly four rows.
- Broken relative redirect is corrected.
- Undefined `sessionUtilityBean` reference removed.
- CSRF protection remains enabled; logout is POST-only.
- Added a modern responsive interface for landing, registration, sign-in, voter dashboard and admin results.

### Security
- New registrations are stored using BCrypt (strength 12).
- Existing legacy plaintext passwords are accepted only for the next successful login and automatically upgraded to BCrypt using Spring Security's `UserDetailsPasswordService`.
- `User.toString()` excludes password.
- Admin credentials are no longer seeded or displayed in the UI.
- `/addcandidate` requires `ROLE_NORMAL`; `/admin/**` requires `ROLE_ADMIN`.
- Actuator exposure is restricted to health and info. Detailed health is hidden.
- `ddl-auto` defaults to `validate`; database changes are explicit.

## Important existing-password migration behavior
This release deliberately supports a rolling migration:
1. Existing plaintext password values remain in the database during rollout.
2. A user signs in with their existing password.
3. The compatibility encoder verifies that plaintext value.
4. Spring Security upgrades that account's stored password to BCrypt after successful authentication.
5. Subsequent sign-ins use BCrypt.
Do not pre-hash existing passwords with an unknown salt or replace them with a generic password. Do not switch to a BCrypt-only encoder until all active users have signed in and their records have been upgraded, or until you run a separately tested password-reset campaign.
The legacy comparison is temporary. Once the migration is complete, remove the plaintext fallback and use `BCryptPasswordEncoder` only. Back up and protect the database while legacy values remain.

## Database migration
1. Take a full Azure Database for MySQL backup / point-in-time recovery checkpoint.
2. Inspect the current schema:
   ```sql
   USE mydb;
   SHOW CREATE TABLE `user`;
   SHOW CREATE TABLE `candidate`;
   ```
3. Review `database/migrations/V1__voteapp_schema_compatibility.sql` against the actual schema. The migration assumes the existing default JPA table names are `user` and `candidate`. If your table names differ, adjust the SQL and entity `@Table` annotations together.
4. Run the migration with a privileged migration account. Example:
   ```bash
   mysql -h YOUR_MYSQL_FQDN -P 3306 -u YOUR_MIGRATION_USER -p mydb < database/migrations/V1__voteapp_schema_compatibility.sql
   ```
5. Verify:
   ```sql
   DESCRIBE `user`;
   DESCRIBE `candidate`;
   SELECT id,email,role,status,phone FROM `user`;
   SELECT id,candidate,votes FROM `candidate`;
   ```
6. Preserve the existing administrator account. Promote the intended account to `ROLE_ADMIN` only after confirming its email and secure BCrypt password. `V2` is a commented template, not a command to run blindly.

**Important:** If the existing DB has no `user` or `candidate` tables, stop and create/reconcile the schema deliberately; do not run this compatibility migration unchanged. If your current `phone` column contains values, changing INT to VARCHAR preserves those numeric values but cannot restore leading zeros that were already lost.

## Create / promote administrator
No default administrator is created. Register a normal account through the UI first. Generate a BCrypt hash using Spring's `BCryptPasswordEncoder` in a trusted local Java environment, then:
```sql
UPDATE `user`
SET `password`='PASTE_BCRYPT_HASH_HERE', `role`='ROLE_ADMIN'
WHERE `email`='your-admin-email@example.com';
```
Verify exactly one row was updated. Do not paste passwords or hashes into source control. Restrict access to this account and rotate credentials if the old `admin/admin` credentials were ever used.

## Build locally
From the `app` directory:
```bash
mvn clean package
```
Expected artifact: `target/app-ver.jar`. The context test uses an isolated in-memory H2 database and does not connect to Azure MySQL.

## Docker build and push
```bash
docker build -t voteapp:phase5 .
docker tag voteapp:phase5 YOUR_ACR.azurecr.io/voteapp:phase5
docker push YOUR_ACR.azurecr.io/voteapp:phase5
```

## Kubernetes deployment
The existing namespace and Secret can be retained. Update the image:
```bash
kubectl set image deployment/voteapp \
  voteapp=YOUR_ACR.azurecr.io/voteapp:phase5 -n voteapp
kubectl rollout status deployment/voteapp -n voteapp
kubectl get pods -n voteapp
kubectl logs deployment/voteapp -n voteapp --tail=100
```
Ensure the Deployment has these environment variables from a Kubernetes Secret:
- `DATABASE_URL` – e.g. `jdbc:mysql://YOUR_MYSQL_FQDN:3306/mydb?sslMode=REQUIRED&serverTimezone=UTC`
- `DATABASE_USERNAME`
- `DATABASE_PASSWORD`
- Optional `SPRING_JPA_DDL_AUTO=validate`

Do not put database passwords in Deployment YAML or Git. Kubernetes Secrets are base64-encoded; configure encryption at rest and prefer Azure Key Vault integration for production.

## Health check
Actuator health is available at `/actuator/health`. Use readiness/liveness probes on port 8080 after verifying the deployment:
```yaml
readinessProbe:
  httpGet:
    path: /actuator/health
    port: 8080
  initialDelaySeconds: 30
  periodSeconds: 10
livenessProbe:
  httpGet:
    path: /actuator/health
    port: 8080
  initialDelaySeconds: 60
  periodSeconds: 20
```

## Front-end notes
The new UI uses a remote Google Fonts stylesheet as a progressive enhancement. If the cluster has no outbound internet access, system sans-serif fonts are used as fallback. Candidate display labels currently remain Candidate 1–4 to match the existing app's candidate records. Update candidate names in the dashboard only if you also change the server-side candidate seed and existing database data.

## Limitations / production election warning
This is an improved demo application, not a certified election platform. It does not provide independently verifiable ballots, end-to-end cryptographic verifiability, audit trails, voter identity proofing, or tamper-evident election administration. Have the design independently security-reviewed before use for a real election.


## Revision R1 source corrections
- Fixed accidental literal `\\n` sequences in `UserController.java` so imports and catch blocks are on separate Java source lines.
- Removed the invalid/unused `org.springframework.data.domain.LockMode` import from `UserRepository.java`; the repository uses JPA `LockModeType.PESSIMISTIC_WRITE`.
