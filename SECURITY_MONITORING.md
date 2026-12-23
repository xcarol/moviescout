# Security Monitoring & Telegram Alerting (Free Tier)

MovieScout uses a zero-cost security monitoring setup built on **Supabase Free** (`pg_cron`, `pg_net`, **Supabase Vault**, DDL event triggers, and anomaly triggers), **Telegram Bot API**, and **GitHub Actions**.

Implemented files:

- Migration: `supabase/migrations/20261219185000_security_audit_telegram.sql`
- Automated RLS tests: `supabase/tests/rls_tests.sql`
- CI workflow: `.github/workflows/rls-security-check.yml`

---

## 1. Initial Setup (One-Time)

### A. Enable `pg_net` and `pg_cron`

1. Open the **Supabase Dashboard** → **Database** → **Extensions**.
2. Enable **`pg_net`**.
3. Enable **`pg_cron`**.

> **Why is `supabase_vault` not listed in Extensions?**
> Supabase Vault is built in by default on hosted projects. You do not enable it from the Extensions list — manage secrets directly from **Project Settings → Vault** (or **Integrations → Vault**, depending on your dashboard version) or via SQL (`vault.create_secret(...)`).

### B. Store Telegram Credentials in Supabase Vault

Never commit your bot token or chat ID to Git.

Open **Project Settings → Vault** (or run this in the **SQL Editor** as `postgres`) and create two secrets with these **exact** names:

- `telegram_bot_token` — token from `@BotFather`
- `telegram_chat_id` — your personal chat ID or private group chat ID

Equivalent SQL (run once in Supabase **SQL Editor**, do **not** save to Git):

```sql
select vault.create_secret('<YOUR_BOT_TOKEN>', 'telegram_bot_token', 'MovieScout security alerts bot token');
select vault.create_secret('<YOUR_CHAT_ID>', 'telegram_chat_id', 'MovieScout security alerts destination chat');
```

### C. Apply the Migration

Apply `supabase/migrations/20261219185000_security_audit_telegram.sql`:

- **Option 1 (Recommended — Supabase CLI):** run `supabase db push` while connected as the `postgres` role (required for `supautils` to allow creating `EVENT TRIGGER`).
- **Option 2 (Dashboard):** copy the full contents of the SQL file and run it once in the **SQL Editor**.

### D. Verify Everything Works

Run these statements in the **SQL Editor**:

```sql
-- 1. Confirm Telegram delivery (you should receive a message immediately)
select security_audit.send_test_alert();

-- 2. Confirm the pg_cron watchdog job is scheduled (runs every 10 minutes)
select jobid, jobname, schedule, active from cron.job where jobname = 'moviescout-security-watchdog';

-- 3. Confirm DDL event triggers are active
select evtname, evtevent, evtenabled from pg_event_trigger where evtname like 'security_audit_%';

-- 4. Confirm recent audit events
select id, event_type, severity, table_name, summary, created_at
from security_audit.events
order by id desc
limit 20;
```

If `send_test_alert()` returns `false`, verify that:

1. Both secret names in `vault.secrets` match `telegram_bot_token` and `telegram_chat_id`.
2. `pg_net` is enabled.
3. You sent at least one message to your bot (or added it to the target group) before testing.

---

## 2. What Triggers Alerts

| Signal | Trigger | Severity | Cooldown |
| --- | --- | --- | --- |
| DDL changes in `public` (tables, functions, triggers) | `security_audit_ddl_trigger` (`ddl_command_end`) | `warning` | 1 min |
| Policy / Event Trigger changes or `DISABLE ROW LEVEL SECURITY` | `security_audit_ddl_trigger` | `critical` | 1 min |
| `DROP TABLE / POLICY / FUNCTION / TRIGGER / EVENT TRIGGER` | `security_audit_drop_trigger` (`sql_drop`) | `critical` | 1 min |
| >= 3 private profiles flipped `is_public: false → true` in one statement | `security_audit_profiles_update` | `warning` (`critical` >= 10) | 2 min |
| >= 3 profiles deleted in one statement | `security_audit_profiles_delete` | `critical` | 2 min |
| `user_titles` / `user_episode_ratings` deleted across > 1 user (or >= 100 rows) | `security_audit_*_delete` | `critical` / `warning` | 2 min |
| `user_ai_settings` updated or deleted across > 1 user | `security_audit_ai_settings_*` | `critical` | 1 min |
| Public tables without RLS or overly permissive write/private policies | `run_watchdog()` (`pg_cron`, every 10 min) | `critical` | 15 min |
| RLS policy drift vs baseline | `run_watchdog()` | `critical` | Once per unique hash |
| Audit integrity record (`schema_state_meta`) tampered or missing | `run_watchdog()` | `critical` | 10 min |
| Event triggers missing or disabled | `run_watchdog()` | `warning` | 6 hours |
| Auth spikes (`user_deleted` >= 3, `user_signedup` >= 20, failed logins >= 15 in 15 min) | `run_watchdog()` | `critical` / `warning` | 15 min |

Old records in `security_audit.events` older than 30 days are automatically pruned by `run_watchdog()` to stay well within the Free tier 500 MB limit.

---

## 3. After Legitimate Schema / Policy Migrations

Because the monitor detects any DDL and RLS policy drift, **expected** migrations will send alerts and trigger `watchdog_policy_drift` **once** for that new policy hash (it will not spam repeatedly if you forget). The Telegram message includes the exact SQL command to acknowledge the change:

```sql
select security_audit.refresh_policy_baseline();
```

If another policy change happens later (producing a different hash), a new alert fires immediately.

---

## 4. Free-Tier Hardening & Blind Spots

PostgreSQL has **no `ON SELECT` triggers**, and Supabase Free does not include **Log Drains**. That means silent bulk `SELECT` scraping through PostgREST cannot trigger SQL alerts directly. Mitigate this at zero cost:

1. **Lower `max_rows`**: reduce `max_rows` in `supabase/config.toml` and **Dashboard → Settings → Data API** if the app does not require returning `1000` rows per request.
2. **External dead-man's switch (optional)**: if the database pauses (7 days inactivity) or goes down, `pg_cron` stops too. You can configure a free monitor (e.g., `cron-job.org` or UptimeRobot) to ping a public endpoint once per hour/day and alert Telegram if Supabase becomes unreachable.
3. **Run Security Advisor periodically**: check **Dashboard → Advisors → Security Advisor** after schema changes.
4. **CI protection**: `.github/workflows/rls-security-check.yml` runs `supabase/tests/rls_tests.sql` and a `gitleaks` secret scan on changes under `supabase/`.

---

## 5. Incident Response Checklist ("Kill Switch")

When a **CRITICAL** unexpected alert arrives on Telegram:

1. **Verify if it was you** (recent `db push`, migration, or SQL Editor change).
2. **Inspect the audit log** in Supabase SQL Editor:

   ```sql
   select * from security_audit.events order by id desc limit 50;
   ```

3. **Contain access immediately**:
   - **Dashboard → Database → Settings → Network Restrictions**: restrict or block external DB access.
   - **Dashboard → Database → Settings → Reset database password** (kills compromised direct Postgres credentials).
   - **Dashboard → Settings → API → Roll `service_role` key** (if exposed or suspected).
   - **Dashboard → Authentication → Settings → Reset JWT Secret** (immediately invalidates all active user sessions).
4. **Pause the project** (if active exfiltration is confirmed and you need immediate total stop): **Dashboard → Project Settings → General → Pause project**.
5. **Check backup integrity** (see `DATABASE BACKUP.md`) and restore only after rotating all secrets and fixing the root cause.
6. **Review existing migration notes**:
   - `20261022000000_user_following.sql` + `20261103193500_allow_followers_to_view_profile.sql`: verify whether any authenticated user should be allowed to follow a private (`is_public = false`) profile UUID and thereby view that profile row (`username`, `avatar_url`, `providers_string`).
   - `20261103193500_allow_followers_to_view_profile.sql`: consider adding `set search_path = public` to `public.is_following`.

---

## 6. Diagnostic & Anti-Bot SQL Queries

Run these read-only queries in the **Supabase SQL Editor** to quickly spot bot activity, junk data, or storage spikes (Free tier limit: 500 MB).

### A. Table Sizes & Row Estimates

```sql
select
  schemaname,
  relname as table_name,
  n_live_tup as est_rows,
  pg_size_pretty(pg_total_relation_size(relid)) as total_size
from pg_stat_user_tables
where schemaname in ('public', 'auth', 'security_audit')
order by pg_total_relation_size(relid) desc;
```

### B. Signup Spikes by Hour (Last 7 Days)

```sql
select
  date_trunc('hour', created_at) as hour_utc,
  count(*) as new_users
from auth.users
where created_at >= now() - interval '7 days'
group by 1
order by 1 desc;
```

### C. Suspicious / Disposable Accounts (Most Recent 50)

```sql
select
  u.id,
  u.email,
  u.created_at,
  u.last_sign_in_at,
  p.username,
  p.is_public,
  (select count(*) from public.user_titles t where t.user_id = u.id) as titles_count,
  (select count(*) from public.user_comments c where c.user_id = u.id) as comments_count
from auth.users u
left join public.profiles p on p.id = u.id
order by u.created_at desc
limit 50;
```

### D. Top Writers / Hyperactive Accounts (Last 24 Hours)

```sql
select 'user_titles' as source, user_id, count(*) as rows_24h
from public.user_titles
where created_at >= now() - interval '24 hours'
group by user_id
union all
select 'user_episode_ratings', user_id, count(*)
from public.user_episode_ratings
where created_at >= now() - interval '24 hours'
group by user_id
union all
select 'user_comments', user_id, count(*)
from public.user_comments
where created_at >= now() - interval '24 hours'
group by user_id
union all
select 'user_follows', follower_id, count(*)
from public.user_follows
where created_at >= now() - interval '24 hours'
group by follower_id
order by rows_24h desc
limit 30;
```

### E. Spam, Links, or Oversized Comments

```sql
select
  id,
  user_id,
  media_type,
  tmdb_id,
  is_public,
  length(comment) as char_len,
  left(comment, 200) as preview,
  created_at
from public.user_comments
where length(comment) > 1000
   or comment ~* '(https?://|www\.|t\.me/|bit\.ly|discord\.gg)'
order by length(comment) desc, created_at desc
limit 50;
```

### F. Duplicate Comment Spam Across Different Users or Titles

```sql
select
  left(comment, 120) as comment_prefix,
  count(*) as occurrences,
  count(distinct user_id) as distinct_users,
  min(created_at) as first_seen,
  max(created_at) as last_seen
from public.user_comments
group by left(comment, 120)
having count(*) >= 3
order by occurrences desc
limit 30;
```

### G. Oversized `user_ai_settings` / `profiles` Payloads (Storage Abuse)

```sql
select
  user_id,
  pg_column_size(providers) as providers_bytes,
  updated_at
from public.user_ai_settings
order by providers_bytes desc
limit 20;

select
  id,
  length(coalesce(username, '')) as username_len,
  length(coalesce(avatar_url, '')) as avatar_len,
  length(coalesce(providers_string, '')) as providers_len,
  created_at
from public.profiles
where length(coalesce(username, '')) > 100
   or length(coalesce(avatar_url, '')) > 500
   or length(coalesce(providers_string, '')) > 500
order by created_at desc
limit 20;
```

### H. Safely Removing a Confirmed Bot Account (Cascade)

Always inspect the account first with query **C**. Deleting from `auth.users` cascades to `profiles`, `user_titles`, `user_episode_ratings`, `user_comments`, `user_follows`, and `user_ai_settings`.

```sql
-- 1. Preview first
select id, email, created_at from auth.users where id = '<BOT_USER_UUID>';

-- 2. Delete once confirmed
-- delete from auth.users where id = '<BOT_USER_UUID>';
```

### I. Recent Security Audit Events

```sql
select id, event_type, severity, table_name, db_user, actor_uid, summary, details, created_at
from security_audit.events
order by id desc
limit 50;
```
