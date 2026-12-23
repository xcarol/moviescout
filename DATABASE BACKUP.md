# Supabase Database Backup (Docker-less / Native pg_dump)

This guide documents how to create a manual backup of the remote Supabase PostgreSQL database without depending on Docker Desktop or the Supabase CLI dump command.

---

## 1. Prerequisites

Ensure the native PostgreSQL client tools are installed on your system:

```bash
# Verify if pg_dump is available
pg_dump --version

# If not installed, install the client package (Ubuntu/Debian)
sudo apt update && sudo apt install -y postgresql-client
```

---

## 2. Connection Configuration & Credentials

### A. Project ID and Region

- You can locate them in: `Project Settings` > `General settings`.

### B. Database Password

- Supabase requires the dedicated database password (for the `postgres` role).
- Note: This is **not** your GitHub login password and **not** an API key (`anon` / `service_role`).
- If you don't know it, you can reset it by navigating to:
  `Database` > _Configuration_ `Settings` > `Database password` > `Reset database password`.
- Direct link format:
  `https://supabase.com/dashboard/project/<PROJECT_ID>/database/settings#database-password`

**_It may happen that options are moved around the Supabase dashboard, you can use the search bar at the top of the dashboard to find them._**

---

## 3. Creating the Backup

Replace `[PROJECT-ID]`, `[REGION]`, and `[PASSWORD]` with your project details:

### Full Backup (Schema & Data)

```bash
pg_dump "postgresql://postgres.[PROJECT-ID]:[PASSWORD]@aws-0-[REGION].pooler.supabase.com:5432/postgres" -f backup.sql
```

### Schema Only (DDL / Tables / Functions / Policies)

```bash
pg_dump --schema-only "postgresql://postgres.[PROJECT-ID]:[PASSWORD]@aws-0-[REGION].pooler.supabase.com:5432/postgres" -f schema.sql
```

### Data Only

```bash
pg_dump --data-only --inserts "postgresql://postgres.[PROJECT-ID]:[PASSWORD]@aws-0-[REGION].pooler.supabase.com:5432/postgres" -f data.sql
```

---

## 4. Verification

Verify that the backup was generated successfully and contains valid SQL statements:

```bash
ls -lh backup.sql
head -n 25 backup.sql
```

---

## 5. Automated Encrypted Backups (Cron + Asymmetric GPG)

To run unattended backups safely on a local machine without storing a decryption password in the script or on the cron host, use **asymmetric GPG encryption**:

- The **cron machine** only holds the **public key** (can encrypt, **cannot decrypt**).
- The **private key** stays **offline / in Bitwarden** (never on the cron machine).

Use [scripts/backup_supabase.sh](scripts/backup_supabase.sh). It streams `pg_dump | gzip | gpg --encrypt` so plaintext SQL never touches disk, creates **at most one backup per UTC day** (`YYYYMMDD`, skipping if today's backup already exists so an hourly cron gets 24 retries/day), keeps at most `MAX_BACKUPS` (default `30`), and removes files older than `MAX_AGE_DAYS` (default `30`).

### A. One-Time Key Setup (Generate on a Trusted Machine)

```bash
# 1. Generate a dedicated GPG keypair (save the passphrase in Bitwarden)
gpg --full-generate-key
# Prompts:
#   - Key type: ECC (sign and encrypt) (default; RSA 4096 also works)
#   - Elliptic curve: Curve 25519 (option 1, default)
#   - Expiration: 0 (does not expire, avoids silent cron failures)
#   - Real name: MovieScout Backup (must match GPG_RECIPIENT in backup.env)
#   - Email / Comment: optional (Enter to skip)
#   - Passphrase: strong passphrase stored in Bitwarden alongside the private key

# 2. Export the PRIVATE key and store it safely in Bitwarden, then remove it from the cron machine
gpg --armor --export-secret-keys "MovieScout Backup" > moviescout-backup-priv.asc

# 3. Export the PUBLIC key to import on the cron machine
gpg --armor --export "MovieScout Backup" > moviescout-backup-pub.asc
```

On the **cron machine**:

- If generated on a **separate** machine:

  ```bash
  gpg --import moviescout-backup-pub.asc
  ```

- If generated **directly on the cron machine**, delete the private key from the keyring (the public key stays intact) and remove the exported `.asc` files from disk once saved in Bitwarden:

  ```bash
  gpg --delete-secret-keys "MovieScout Backup"
  shred -u moviescout-backup-priv.asc 2>/dev/null || rm -f moviescout-backup-priv.asc
  rm -f moviescout-backup-pub.asc
  ```

Verify that **only the public key** remains on the cron machine:

```bash
gpg --list-keys "MovieScout Backup"        # must appear
gpg --list-secret-keys "MovieScout Backup" # must return nothing
```

### B. Create the Private Config File (Outside Git)

```bash
mkdir -p ~/.config/moviescout
cat <<'EOF' > ~/.config/moviescout/backup.env
SUPABASE_DB_URL="postgresql://postgres.[PROJECT-ID]:[PASSWORD]@aws-0-[REGION].pooler.supabase.com:5432/postgres"
GPG_RECIPIENT="MovieScout Backup"
EOF
chmod 600 ~/.config/moviescout/backup.env
```

Adjust `BACKUP_DIR`, `MAX_BACKUPS`, and `MAX_AGE_DAYS` at the top of `scripts/backup_supabase.sh` if needed.

### C. Test Manually & Add to Cron

```bash
chmod +x ./scripts/backup_supabase.sh
./scripts/backup_supabase.sh
```

Add to crontab (`crontab -e`) — note that cron requires **full absolute paths** (replace `<REPO_PATH>` and `<USER>` with the actual paths on your machine). Running hourly gives up to 24 retries per day while creating only one backup per UTC day:

```cron
0 * * * * <REPO_PATH>/scripts/backup_supabase.sh >> /home/<USER>/backups/moviescout/backup.log 2>&1
```

Note: verify restoration once using a separate machine that has the private key.

### D. Decrypting / Restoring a Backup

Because the cron machine only holds the public key, decrypting requires temporarily importing the **private key** from Bitwarden (ideally on a separate trusted machine):

```bash
# 1. Save the private key from Bitwarden to moviescout-backup-priv.asc and import it
gpg --import moviescout-backup-priv.asc

# 2. Decrypt and decompress (GPG will prompt for the passphrase stored in Bitwarden)
gpg --decrypt moviescout_backup_YYYYMMDD.sql.gz.gpg | gunzip > restore.sql

# 3. Inspect first, then restore carefully if needed
head -n 25 restore.sql

# 4. Clean up immediately after recovery
shred -u restore.sql 2>/dev/null || rm -f restore.sql
shred -u moviescout-backup-priv.asc 2>/dev/null || rm -f moviescout-backup-priv.asc
# If you restored on the cron machine, remove the private key from the keyring again:
gpg --delete-secret-keys "MovieScout Backup"
```

If a backup older than a user's deletion request is ever restored, remember to re-delete those accounts in accordance with `backend/static/privacy.html`.
