# GCP Cloud SQL - Quick Setup Guide

## ⚡ 5-Minute Setup (Using Helper Script)

### 1. Run Setup Script

```bash
cd /path/to/nepalibazzar

# Make script executable
chmod +x setup_gcp_cloudsql.sh

# Run automated setup
./setup_gcp_cloudsql.sh
```

**What it does**:
- ✅ Enables required GCP APIs
- ✅ Creates Cloud SQL PostgreSQL instance
- ✅ Creates database user (`nepalibazzar_user`)
- ✅ Creates database (`nepalibazzar_db`)
- ✅ Generates secure password
- ✅ Creates `.env.gcp` configuration file
- ✅ Saves credentials to `gcp_db_credentials.txt`

**Output**:
```
========================================
Nepali Bazzar - GCP Cloud SQL Setup
========================================

✓ Project ID: your-project-id
✓ APIs enabled
✓ Cloud SQL instance created
✓ Database user created
✓ Database created
✓ Configuration file created
✓ Credentials saved securely

Next Steps:
1. Install Cloud SQL Proxy
2. Start Cloud SQL Proxy
3. Configure Backend
4. Run Backend
5. Test Admin Setup
```

---

## 🚀 Manual Setup (Step by Step)

### Step 1: Enable GCP APIs

```bash
# Set project
gcloud config set project your-project-id

# Enable Cloud SQL API
gcloud services enable sqladmin.googleapis.com
gcloud services enable compute.googleapis.com
```

### Step 2: Create Cloud SQL Instance

```bash
# Create PostgreSQL instance
gcloud sql instances create nepalibazzar-postgres \
    --database-version=POSTGRES_14 \
    --tier=db-f1-micro \
    --region=us-central1 \
    --no-assign-ip \
    --network=default

# Wait for creation (3-5 minutes)
```

### Step 3: Create Database User

```bash
# Generate secure password
PASSWORD=$(openssl rand -base64 32)
echo $PASSWORD

# Create user
gcloud sql users create nepalibazzar_user \
    --instance=nepalibazzar-postgres \
    --password=$PASSWORD
```

### Step 4: Create Database

```bash
gcloud sql databases create nepalibazzar_db \
    --instance=nepalibazzar-postgres
```

### Step 5: Install Cloud SQL Proxy

```bash
# macOS
brew install cloud-sql-proxy

# Linux
curl -o cloud-sql-proxy https://dl.google.com/cloudsql/cloud_sql_proxy.linux.amd64
chmod +x cloud-sql-proxy
sudo mv cloud-sql-proxy /usr/local/bin/

# Windows (PowerShell as Admin)
choco install cloud-sql-proxy
```

### Step 6: Start Cloud SQL Proxy

```bash
# Terminal 1: Start proxy
cloud-sql-proxy "your-project-id:us-central1:nepalibazzar-postgres" \
    --port=5432

# Output:
# Ready to accept connections on 127.0.0.1:5432
```

### Step 7: Configure Backend

```bash
cd backend

# Create .env file
cat > .env << EOF
DB_USER=nepalibazzar_user
DB_PASSWORD=YOUR_PASSWORD_HERE
DB_HOST=127.0.0.1
DB_PORT=5432
DB_NAME=nepalibazzar_db
DB_SSL_MODE=disable
JWT_SECRET=$(openssl rand -base64 32)
PORT=8080
EOF

# Or load pre-made config
source .env.gcp
```

### Step 8: Run Backend

```bash
# Terminal 2: Run backend (with .env loaded)
cd backend
go run cmd/server/main.go
```

**Expected Output**:
```
Working directory set to: /path/to/backend

Initializing database...
📍 Database host: 127.0.0.1
📊 Database name: nepalibazzar_db
👤 Database user: nepalibazzar_user
📱 SSL mode: disable (local development)

✅ Database connection established successfully
   • Max open connections: 25
   • Max idle connections: 5

🔄 Running database migrations...
  📄 migrations/001_initial_schema.sql
     ✓ Applied
  📄 migrations/002_category_system.sql
     ✓ Applied
  📄 migrations/002_admin_management.sql
     ✓ Applied
  📄 migrations/005_seed_categories.sql
     ✓ Applied

✅ Migrations completed (4/4 files processed)
Server starting on :8080
```

---

## 🧪 Test the Setup

### Test 1: Create Super Admin

```bash
curl -X POST http://localhost:8080/api/v1/auth/admin/setup-super-admin \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@nepalibazzar.com",
    "password": "AdminPassword123!",
    "full_name": "System Administrator"
  }' | jq .
```

**Expected Response** (201):
```json
{
  "success": true,
  "data": {
    "admin_id": "uuid-here",
    "email": "admin@nepalibazzar.com",
    "role": "SUPER_ADMIN",
    "token": "eyJhbGc...",
    "expires_at": "2026-02-17T20:45:00Z"
  }
}
```

### Test 2: Login as Admin

```bash
curl -X POST http://localhost:8080/api/v1/auth/admin/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@nepalibazzar.com",
    "password": "AdminPassword123!"
  }' | jq .
```

### Test 3: Verify Cloud SQL Persistence

```bash
# Connect to database
psql -h 127.0.0.1 -U nepalibazzar_user -d nepalibazzar_db

# Inside psql:
SELECT COUNT(*) FROM users;           -- Should show 1 (your admin)
SELECT COUNT(*) FROM admin_users;     -- Should show 1 (your admin)
SELECT * FROM admin_roles;            -- Should show 4 default roles
\q
```

---

## 🔐 Security Checklist

- [ ] Cloud SQL Proxy installed and running
- [ ] Password saved securely (not in git)
- [ ] `.env` file added to `.gitignore`
- [ ] Credentials file stored safely outside repo
- [ ] SSL mode enabled for production (set `DB_SSL_MODE=require`)
- [ ] Strong JWT_SECRET (>32 characters)
- [ ] Private IP configured for production
- [ ] Backups enabled (automatic)
- [ ] Firewall rules configured (if public IP)

---

## 📊 Architecture

```
┌─────────────────────────────────────────────────────────┐
│                     Your Local Machine                   │
│  ┌────────────────────────────────────────────────────┐  │
│  │  Backend (Go)                                       │  │
│  │  :8080                                               │  │
│  └─────────────────┬──────────────────────────────────┘  │
│                    │ DB query                             │
│  ┌────────────────▼──────────────────────────────────┐  │
│  │  Cloud SQL Proxy                                   │  │
│  │  127.0.0.1:5432                                     │  │
│  └─────────────────┬──────────────────────────────────┘  │
│                    │ Encrypted tunnel                     │
│                    │ over HTTPS                           │
└────────────────────┼──────────────────────────────────────┘
                     │
┌────────────────────▼──────────────────────────────────────┐
│              Google Cloud Platform                        │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  Cloud SQL Instance (PostgreSQL)                    │  │
│  │  nepalibazzar-postgres                              │  │
│  │  └─────────────────────────────────────────────────┼─┐│
│  │    Databases:                                       │ ││
│  │    • nepalibazzar_db                               │ ││
│  │                                                    │ ││
│  │    Tables:                                        │ ││
│  │    • users                                        │ ││
│  │    • admin_users                                  │ ││
│  │    • admin_roles                                  │ ││
│  │    • admin_invitations                            │ ││
│  │    • (11+ more tables)                            │ ││
│  └───────────────────────────────────────────────────┼─┘│
│                                                      │  │
│  Automated Backups (daily, 7-day retention)        │  │
│  Monitoring & Metrics Dashboard                    │  │
└──────────────────────────────────────────────────────────┘
```

---

## 💾 Environment Variables Reference

| Variable | Purpose | Example |
|----------|---------|---------|
| `DB_USER` | Database username | `nepalibazzar_user` |
| `DB_PASSWORD` | Database password | `secure-password-here` |
| `DB_HOST` | Database host | `127.0.0.1` (proxy) or IP |
| `DB_PORT` | Database port | `5432` |
| `DB_NAME` | Database name | `nepalibazzar_db` |
| `DB_SSL_MODE` | SSL mode | `disable` (local) or `require` (cloud) |
| `DATABASE_URL` | Full connection string | `postgres://user:pass@host/db` |
| `JWT_SECRET` | JWT signing secret | 32+ character random string |
| `PORT` | API server port | `8080` |

---

## 🆘 Troubleshooting

### Issue: "Connection refused" on startup
```
❌ Error connecting to database: connection refused
```

**Solution**:
1. Start Cloud SQL Proxy: `cloud-sql-proxy "PROJECT:REGION:INSTANCE" --port=5432`
2. Verify proxy is running: Check terminal output for "Ready to accept connections"
3. Check host/port: Ensure DB_HOST=127.0.0.1 and DB_PORT=5432

### Issue: "Authentication failed"
```
❌ Error: FATAL: password authentication failed
```

**Solution**:
1. Verify password: Check `gcp_db_credentials.txt` or Cloud SQL console
2. Check username: Should be `nepalibazzar_user`, not email
3. Reset password in Cloud SQL console if needed

### Issue: "Database does not exist"
```
❌ Error: database "nepalibazzar_db" does not exist
```

**Solution**:
1. Create database: `gcloud sql databases create nepalibazzar_db --instance=nepalibazzar-postgres`
2. Verify in Cloud SQL console → Databases tab

### Issue: Migrations fail
```
⚠️  Error executing: relation "admin_users" does not exist
```

**Solution**:
1. Migrations are idempotent (safe to re-run)
2. Check server logs for details
3. Manually run migrations if needed:
   ```bash
   psql -h 127.0.0.1 -U nepalibazzar_user -d nepalibazzar_db < migrations/002_admin_management.sql
   ```

---

## 📈 Monitoring

### View Instance Status (GCP Console)
1. Go to [Cloud SQL Instances](https://console.cloud.google.com/sql/instances)
2. Click instance → **Overview** tab
3. View: CPU, Memory, Storage, Connections, Activity

### Query Database
```bash
# Connect via proxy
psql -h 127.0.0.1 -U nepalibazzar_user -d nepalibazzar_db

# Common queries
\dt                                  # List tables
SELECT * FROM admin_users;           # View admins
SELECT * FROM admin_roles;           # View roles
\d admin_users                       # Describe table
SELECT pg_size_pretty(pg_total_relation_size('admin_users')); # Table size
```

### Monitor Cloud SQL
```bash
# List instances
gcloud sql instances list

# View instance details
gcloud sql instances describe nepalibazzar-postgres

# View backups
gcloud sql backups list --instance=nepalibazzar-postgres

# Create manual backup
gcloud sql backups create --instance=nepalibazzar-postgres
```

---

## 💰 Estimated Costs

| Item | Cost | Notes |
|------|------|-------|
| Cloud SQL (db-f1-micro) | $6-8/month | Smallest tier |
| Storage (100 GB) | $5/month | Auto-scaled |
| Data transfer (outbound) | ~$0.12/GB | For external traffic |
| **Total (minimal)** | **~$12-15/month** | Great for MVP/testing |

**Production costs** (db-custom-2-8):
- Cloud SQL: ~$200/month
- Storage: ~$50/month
- **Total: ~$250/month**

---

## ✅ Checklist

- [ ] GCP project created
- [ ] Cloud SQL APIs enabled
- [ ] Cloud SQL instance created
- [ ] Database user created
- [ ] Database created
- [ ] Cloud SQL Proxy installed
- [ ] Cloud SQL Proxy running
- [ ] Backend configured with credentials
- [ ] Migrations executed
- [ ] Super admin created
- [ ] Admin login tested
- [ ] Credentials saved securely
- [ ] `.env` added to `.gitignore`

---

## 🔗 Useful Links

- **GCP Console**: https://console.cloud.google.com
- **Cloud SQL Instances**: https://console.cloud.google.com/sql/instances
- **Pricing Calculator**: https://cloud.google.com/products/calculator
- **PostgreSQL Docs**: https://www.postgresql.org/docs
- **Cloud SQL Docs**: https://cloud.google.com/sql/docs/postgres

---

**Status**: ✅ Real-time Cloud SQL database ready
**Last Updated**: 2026-02-16
**Environment**: Development, Staging, Production
