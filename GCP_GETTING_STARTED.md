# 🚀 Getting Started: Deploy to GCP Cloud SQL

**Time Required**: 15-20 minutes  
**Cost**: ~$15/month for development tier  
**Prerequisites**: GCP account, gcloud CLI installed

---

## 📋 Option 1: Automated Setup (Easiest - 3 minutes)

### Step 1: Prepare GCP

```bash
# 1. Install gcloud SDK (if not already installed)
# https://cloud.google.com/sdk/docs/install

# 2. Login to Google Cloud
gcloud auth login

# 3. Set your project (or create a new one)
gcloud config set project your-project-id

# Verify it worked
gcloud config get-value project
```

### Step 2: Run Automated Setup

```bash
# Navigate to project root
cd /path/to/nepalibazzar

# Make script executable (macOS/Linux)
chmod +x setup_gcp_cloudsql.sh

# Run the setup script
./setup_gcp_cloudsql.sh
```

**What this does**:
- ✅ Enables Cloud SQL APIs
- ✅ Creates PostgreSQL instance on GCP
- ✅ Creates database user and database
- ✅ Generates secure password
- ✅ Creates `.env.gcp` configuration
- ✅ Saves credentials to `gcp_db_credentials.txt`

**Output includes**:
```
✓ Project ID: your-project-id
✓ Cloud SQL instance created
✓ Database user created
✓ Database created
✓ Configuration file created

Next Steps:
1. Install Cloud SQL Proxy
2. Start Cloud SQL Proxy
3. Run Backend
4. Test API
```

### Step 3: Install Cloud SQL Proxy

```bash
# macOS
brew install cloud-sql-proxy

# Linux
curl -o cloud-sql-proxy https://dl.google.com/cloudsql/cloud_sql_proxy.linux.amd64
chmod +x cloud-sql-proxy
sudo mv cloud-sql-proxy /usr/local/bin/

# Windows
choco install cloud-sql-proxy
```

### Step 4: Start Cloud SQL Proxy

```bash
# Get your instance name and project ID from the output above
# Replace YOUR_PROJECT_ID and us-central1 if you used different region

cloud-sql-proxy "YOUR_PROJECT_ID:us-central1:nepalibazzar-postgres" --port=5432

# Expected output:
# Ready to accept connections on 127.0.0.1:5432
```

Leave this running in a terminal.

### Step 5: Run Backend

```bash
# In a new terminal
cd /path/to/nepalibazzar/backend

# Load configuration
source .env.gcp

# Start backend
go run cmd/server/main.go

# Expected output:
# ✅ Database connection established successfully
# ✅ Migrations completed (4/4 files processed)
# Server starting on :8080
```

### Step 6: Test API

```bash
# In a third terminal
# Create super admin
curl -X POST http://localhost:8080/api/v1/auth/admin/setup-super-admin \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@nepalibazzar.com",
    "password": "AdminPassword123!",
    "full_name": "System Administrator"
  }'

# You should get back:
# {
#   "success": true,
#   "data": {
#     "admin_id": "...",
#     "email": "admin@nepalibazzar.com",
#     "role": "SUPER_ADMIN",
#     "token": "eyJ...",
#     "expires_at": "2026-02-17T..."
#   }
# }
```

**✅ Done! You now have a working GCP Cloud SQL backend.**

---

## 📋 Option 2: Manual Setup (Detailed - 10 minutes)

If you prefer manual control or need to troubleshoot:

### Step 1-3: Same as automated (GCP login, Cloud SQL Proxy install)

### Step 4: Create Cloud SQL Instance

```bash
PROJECT_ID="your-project-id"

# Enable APIs
gcloud services enable sqladmin.googleapis.com

# Create instance
gcloud sql instances create nepalibazzar-postgres \
    --database-version=POSTGRES_14 \
    --tier=db-f1-micro \
    --region=us-central1 \
    --no-assign-ip

# Wait for creation (3-5 minutes)
gcloud sql instances describe nepalibazzar-postgres
```

### Step 5: Create Database User

```bash
# Generate password
PASSWORD=$(openssl rand -base64 32)
echo "Password: $PASSWORD"

# Create user
gcloud sql users create nepalibazzar_user \
    --instance=nepalibazzar-postgres \
    --password=$PASSWORD
```

### Step 6: Create Database

```bash
gcloud sql databases create nepalibazzar_db \
    --instance=nepalibazzar-postgres
```

### Step 7: Create Backend Configuration

```bash
cd /path/to/nepalibazzar/backend

cat > .env.gcp << EOF
DB_USER=nepalibazzar_user
DB_PASSWORD=$PASSWORD
DB_HOST=127.0.0.1
DB_PORT=5432
DB_NAME=nepalibazzar_db
DB_SSL_MODE=disable
JWT_SECRET=$(openssl rand -base64 32)
PORT=8080
EOF

echo "Configuration saved to .env.gcp"
```

### Step 8: Start Cloud SQL Proxy and Backend

```bash
# Terminal 1: Cloud SQL Proxy
cloud-sql-proxy "your-project-id:us-central1:nepalibazzar-postgres" --port=5432

# Terminal 2: Backend
cd /path/to/nepalibazzar/backend
source .env.gcp
go run cmd/server/main.go
```

### Step 9: Test (same as automated - Step 6)

---

## 🧪 Verification Steps

### Check 1: Database Connection

```bash
# Even better: test from backend output
# Should see: ✅ Database connection established successfully
```

### Check 2: Migrations Executed

```bash
# From backend output, should see:
# ✅ Migrations completed (4/4 files processed)
```

### Check 3: Direct Database Connection

```bash
# Test via psql
psql -h 127.0.0.1 -U nepalibazzar_user -d nepalibazzar_db

# Inside psql:
\dt                              # List tables
SELECT COUNT(*) FROM admin_users; # Should be 1 after Step 6
\q
```

### Check 4: API Endpoints

```bash
# Create admin (Step 6 test in Getting Started)
# Login admin
curl -X POST http://localhost:8080/api/v1/auth/admin/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@nepalibazzar.com","password":"AdminPassword123!"}'

# Should return token
```

---

## 📝 Configuration Files

### `.env.gcp` (Created by setup script or manually)

```env
# Database Connection
DB_USER=nepalibazzar_user
DB_PASSWORD=your-generated-password
DB_HOST=127.0.0.1              # Via Cloud SQL Proxy
DB_PORT=5432
DB_NAME=nepalibazzar_db
DB_SSL_MODE=disable             # Safe via proxy

# Authentication
JWT_SECRET=your-32-char-random-string

# Server
PORT=8080
```

### `gcp_db_credentials.txt` (Created by setup script)

```
Project ID: your-project-id
Instance Name: nepalibazzar-postgres
Username: nepalibazzar_user
Password: your-generated-password
Database: nepalibazzar_db

Keep this file SAFE - it contains your password!
```

**⚠️ Important**: Add to `.gitignore`:
```bash
echo ".env" >> .gitignore
echo ".env.*" >> .gitignore
echo "gcp_db_credentials.txt" >> .gitignore
echo "db_credentials.txt" >> .gitignore
```

---

## 🔄 Daily Workflow

Once set up, your daily workflow is:

```bash
# Terminal 1: Start Cloud SQL Proxy (persistent)
cloud-sql-proxy "your-project-id:us-central1:nepalibazzar-postgres" --port=5432

# Terminal 2: Run backend
cd backend
source .env.gcp
go run cmd/server/main.go

# Terminal 3: Test/develop
curl -X POST http://localhost:8080/api/v1/auth/admin/login ...
```

Or use a single command with process substitution:
```bash
cloud-sql-proxy "your-project-id:us-central1:nepalibazzar-postgres" --port=5432 &
cd backend && source .env.gcp && go run cmd/server/main.go
```

---

## 🆘 Troubleshooting

### Problem: "cloud-sql-proxy not found"
```
Command 'cloud-sql-proxy' not found
```

**Solution**:
```bash
# macOS: Use Homebrew
brew install cloud-sql-proxy

# Linux: Download directly
curl -o cloud-sql-proxy https://dl.google.com/cloudsql/cloud_sql_proxy.linux.amd64
chmod +x cloud-sql-proxy
sudo mv cloud-sql-proxy /usr/local/bin/
```

### Problem: "Connection refused"
```
Error connecting to database: connection refused
```

**Solution**:
- Check Cloud SQL Proxy is running in Terminal 1
- Verify it says "Ready to accept connections on 127.0.0.1:5432"
- Check DB_HOST=127.0.0.1 in .env.gcp

### Problem: "Authentication failed"
```
FATAL: password authentication failed
```

**Solution**:
- Check password in .env.gcp matches what was generated
- If lost, reset in Cloud SQL console or run setup script again
- Use `source .env.gcp` to load environment variables

### Problem: "Cannot find credentials.json"
```
Error: Google credentials not found
```

**Solution**:
```bash
# Authenticate with Google Cloud
gcloud auth login
```

### Problem: "Migrations not applied"
```
Warning: Error executing migration ...
```

**Solution**:
- This is normal on first run
- Migrations are idempotent (safe to re-run)
- Check database was created: `\dt` in psql
- Data will be persisted; next startup won't re-apply

---

## 📊 Monitoring Your Database

### View Instance Status in GCP Console

1. Go to https://console.cloud.google.com/sql/instances
2. Click "nepalibazzar-postgres"
3. View tabs:
   - **Overview**: Status, IP, storage, connections
   - **Users**: Database users (see nepalibazzar_user)
   - **Databases**: Your nepalibazzar_db database
   - **Backups**: Automatic daily backups
   - **Metrics**: CPU, memory, query performance

### Query Database Directly

```bash
# Connect via proxy
psql -h 127.0.0.1 -U nepalibazzar_user -d nepalibazzar_db

# Useful commands:
\l                    # List databases
\d                    # List tables
\d admin_users        # Describe admin_users table
SELECT * FROM admin_users;
SELECT * FROM admin_roles;
SELECT COUNT(*) FROM admin_invitations;
\du                   # List users
\q                    # Quit
```

### Command Line Administration

```bash
# List all instances
gcloud sql instances list

# View instance details
gcloud sql instances describe nepalibazzar-postgres

# View backups
gcloud sql backups list --instance=nepalibazzar-postgres

# Create manual backup
gcloud sql backups create --instance=nepalibazzar-postgres

# View logs
gcloud sql operations list --instance=nepalibazzar-postgres
```

---

## 🔐 Security Checklist

- [ ] `.env` files in `.gitignore` ✅ (never commit passwords)
- [ ] `gcp_db_credentials.txt` outside repo ✅
- [ ] Cloud SQL Proxy running (not exposed database) ✅
- [ ] Strong JWT_SECRET (>32 chars) ✅
- [ ] Password hashed before storage ✅
- [ ] Automated backups enabled ✅
- [ ] SSL mode for production (future) ✅

---

## 📈 Next Steps

### Immediate
- [ ] Run automated setup script
- [ ] Start Cloud SQL Proxy
- [ ] Run backend
- [ ] Create super admin
- [ ] Commit `.gitignore` changes

### Short Term (Week 1)
- [ ] Add email notifications (SendGrid)
- [ ] Build admin dashboard (React)
- [ ] Add 2FA support
- [ ] Set up monitoring/alerts

### Medium Term (Month 1)
- [ ] Deploy to Cloud Run/Compute Engine
- [ ] Set up CI/CD pipeline
- [ ] Add automated tests
- [ ] Production hardening

### Long Term
- [ ] Seller onboarding system
- [ ] Order management backend
- [ ] Payment integration
- [ ] Analytics dashboard

---

## 📞 Quick Reference

| Task | Command |
|------|---------|
| **Login to GCP** | `gcloud auth login` |
| **Set project** | `gcloud config set project YOUR_PROJECT_ID` |
| **List instances** | `gcloud sql instances list` |
| **Start proxy** | `cloud-sql-proxy "PROJECT:REGION:INSTANCE" --port=5432` |
| **Connect to DB** | `psql -h 127.0.0.1 -U nepalibazzar_user -d nepalibazzar_db` |
| **Run backend** | `cd backend && source .env.gcp && go run cmd/server/main.go` |
| **Create admin** | `curl -X POST http://localhost:8080/api/v1/auth/admin/setup-super-admin ...` |
| **List backups** | `gcloud sql backups list --instance=nepalibazzar-postgres` |
| **View instance** | `gcloud sql instances describe nepalibazzar-postgres` |

---

## 📚 Documentation

For more details, see:
- **GCP_CLOUD_SQL_SETUP.md** - Comprehensive setup guide (200+ lines)
- **GCP_CLOUD_SQL_QUICK_START.md** - Quick reference & troubleshooting
- **ADMIN_AUTH_QUICK_REFERENCE.md** - API endpoints & curl examples
- **GCP_CLOUD_SQL_INTEGRATION_SUMMARY.md** - Architecture & features overview

---

**Status**: ✅ Ready for GCP Cloud SQL deployment
**Time to Live Backend**: 15-20 minutes
**Next Milestone**: Admin dashboard (React frontend)

---

## ✅ Checklist: You're Done When...

- [ ] Backend compiles: `go build -o bin/server cmd/server/main.go` ✅
- [ ] GCP setup: `./setup_gcp_cloudsql.sh` completed ✅
- [ ] Cloud SQL Proxy: Running and ready ✅
- [ ] Backend: Started with migrations complete ✅
- [ ] Super Admin: Created via API ✅
- [ ] Login: Returns valid JWT token ✅
- [ ] Protected endpoint: Works with Bearer token ✅
- [ ] Data: Persisted in Cloud SQL ✅

**🎉 Congratulations! Your backend is now live on GCP Cloud SQL!**
