# GCP Cloud SQL PostgreSQL Setup Guide

## 🎯 Objective
Set up a production-ready PostgreSQL database on Google Cloud Platform using Cloud SQL for the Nepali Bazzar backend.

---

## 📋 Prerequisites

1. **GCP Account** - [Create one here](https://cloud.google.com/free)
2. **gcloud CLI** - [Install gcloud SDK](https://cloud.google.com/sdk/docs/install)
3. **Cloud SQL Admin API** - Enabled in GCP Console
4. **Firebase Project** (Optional) - If using Firebase for other services

---

## 🚀 Step 1: Create GCP Project

If you don't have a GCP project yet:

```bash
# Set your project name
PROJECT_NAME="nepalibazzar"
PROJECT_ID="nepalibazzar-$(date +%s)"

# Create project
gcloud projects create $PROJECT_ID --name=$PROJECT_NAME

# Set as default
gcloud config set project $PROJECT_ID

# Enable required APIs
gcloud services enable sqladmin.googleapis.com
gcloud services enable compute.googleapis.com
gcloud services enable cloudresourcemanager.googleapis.com

echo "Project ID: $PROJECT_ID"
```

**Or manually**:
1. Go to [GCP Console](https://console.cloud.google.com/)
2. Create new project: "nepalibazzar"
3. Enable APIs → Search "Cloud SQL Admin API" → Enable

---

## 🛢️ Step 2: Create Cloud SQL PostgreSQL Instance

### Option A: Using gcloud CLI (Recommended)

```bash
# Set variables
PROJECT_ID="your-project-id"
INSTANCE_NAME="nepalibazzar-postgres"
DB_VERSION="POSTGRES_14"  # or POSTGRES_15, POSTGRES_16
REGION="us-central1"      # Change to your preferred region
TIER="db-f1-micro"        # Smallest tier ($6-8/month), scale up for production

# Create Cloud SQL instance
gcloud sql instances create $INSTANCE_NAME \
    --project=$PROJECT_ID \
    --database-version=$DB_VERSION \
    --tier=$TIER \
    --region=$REGION \
    --availability-type=ZONAL \
    --backup-start-time=02:00 \
    --enable-bin-log \
    --no-assign-ip \
    --network=default

# Wait for instance to be ready (3-5 minutes)
echo "Instance creation in progress. Waiting..."
sleep 180

# Check status
gcloud sql instances describe $INSTANCE_NAME \
    --project=$PROJECT_ID

echo "✓ Cloud SQL instance created: $INSTANCE_NAME"
```

### Option B: Using GCP Console

1. Go to [Cloud SQL Instances](https://console.cloud.google.com/sql/instances)
2. Click "Create Instance" → Choose PostgreSQL
3. **Instance ID**: `nepalibazzar-postgres`
4. **PostgreSQL Version**: 14 or higher
5. **Region**: us-central1 (or your preferred)
6. **Zonal availability**: Single zone (development), Multi-zone (production)
7. **Machine type**: db-f1-micro (smallest for testing)
8. **Storage**: 100 GB, automatic increase enabled
9. Click "Create Instance"

---

## 🔐 Step 3: Create Database User & Database

### Using gcloud CLI

```bash
PROJECT_ID="your-project-id"
INSTANCE_NAME="nepalibazzar-postgres"
DB_USER="nepalibazzar_user"
DB_PASSWORD="$(openssl rand -base64 32)"  # Generate secure password
DB_NAME="nepalibazzar_db"

# Create database user
gcloud sql users create $DB_USER \
    --instance=$INSTANCE_NAME \
    --project=$PROJECT_ID \
    --password=$DB_PASSWORD

# Create database
gcloud sql databases create $DB_NAME \
    --instance=$INSTANCE_NAME \
    --project=$PROJECT_ID

# Save credentials securely
echo "Database Credentials:" > db_credentials.txt
echo "USERNAME: $DB_USER" >> db_credentials.txt
echo "PASSWORD: $DB_PASSWORD" >> db_credentials.txt
echo "DATABASE: $DB_NAME" >> db_credentials.txt
echo "INSTANCE: $INSTANCE_NAME" >> db_credentials.txt

echo "✓ Database user and database created"
echo "Credentials saved to db_credentials.txt"
cat db_credentials.txt
```

### Using GCP Console

1. Click on your instance in Cloud SQL console
2. Go to **Users** tab
3. Create User:
   - **User name**: `nepalibazzar_user`
   - **Password**: Generate a strong password (save it!)
   - Click "Create"
4. Go to **Databases** tab
5. Create Database:
   - **Database name**: `nepalibazzar_db`
   - Click "Create"

---

## 🌐 Step 4: Configure Network Access

### For Development (Cloud SQL Proxy)

This is the **recommended** approach. Cloud SQL Proxy handles authentication securely.

#### Install Cloud SQL Proxy

```bash
# macOS
brew install cloud-sql-proxy

# Linux
curl -o cloud-sql-proxy https://dl.google.com/cloudsql/cloud_sql_proxy.linux.amd64
chmod +x cloud-sql-proxy
sudo mv cloud-sql-proxy /usr/local/bin/

# Windows (PowerShell as Admin)
choco install cloud-sql-proxy

# Or download manually from: https://cloud.google.com/sql/docs/postgres/sql-proxy
```

#### Start Cloud SQL Proxy

```bash
PROJECT_ID="your-project-id"
INSTANCE_NAME="nepalibazzar-postgres"

# Start proxy in background
cloud-sql-proxy "$PROJECT_ID:us-central1:$INSTANCE_NAME" \
    --port=5432 &

# Verify connection
psql "host=127.0.0.1 user=nepalibazzar_user password=YOUR_PASSWORD dbname=nepalibazzar_db sslmode=disable"
```

The proxy creates a local socket (`127.0.0.1:5432`) that forwards connections to Cloud SQL securely.

### For Production (Private IP)

For production, use **Private IP** for secure, private networking:

1. In Cloud SQL instance → **Connectivity** tab
2. Under **Private IP**: Enable Private IP
   - Select **default** VPC network
   - Click "Set up Connection"
3. The instance gets a private IP (e.g., `10.0.0.2`)

Then:
- Deploy backend in same VPC (e.g., Cloud Run, Compute Engine)
- Connect using private IP directly (no proxy needed for internal connections)

### For Local Development (Public IP)

**Not recommended for production**, but works for local dev:

1. In Cloud SQL instance → **Connectivity** tab
2. Under **Public IP**: Add your IP
   - Click "Add Network"
   - Name: `My Computer`
   - IP: Your public IP (find with `curl ifconfig.me`)
   - Click "Save"
3. Use public IP connection string

---

## 🔗 Step 5: Get Connection String

### For Cloud SQL Proxy (Recommended)

```bash
# Connection string when proxy is running
DATABASE_URL="postgres://nepalibazzar_user:PASSWORD@127.0.0.1:5432/nepalibazzar_db?sslmode=disable"

# Environment variables
DB_USER=nepalibazzar_user
DB_PASSWORD=your_password
DB_HOST=127.0.0.1
DB_PORT=5432
DB_NAME=nepalibazzar_db
```

### For Private IP (Production in Cloud Run/Compute Engine)

```bash
# Get the private IP from Cloud SQL console
PRIVATE_IP=$(gcloud sql instances describe nepalibazzar-postgres \
    --project=$PROJECT_ID \
    --format='value(ipAddresses[0].ipAddress)')

# Connection string
DATABASE_URL="postgres://nepalibazzar_user:PASSWORD@${PRIVATE_IP}:5432/nepalibazzar_db?sslmode=disable"
```

### For Public IP (Development only)

```bash
# Get the public IP from Cloud SQL console
PUBLIC_IP=$(gcloud sql instances describe nepalibazzar-postgres \
    --project=$PROJECT_ID \
    --format='value(ipAddresses[1].ipAddress)')

# Connection string
DATABASE_URL="postgres://nepalibazzar_user:PASSWORD@${PUBLIC_IP}:5432/nepalibazzar_db?sslmode=disable"
```

---

## 💻 Step 6: Configure Backend

### Option 1: Cloud SQL Proxy (Recommended Development)

**In your terminal** (before starting the backend):

```bash
# Terminal 1: Start Cloud SQL Proxy
cloud-sql-proxy "your-project-id:us-central1:nepalibazzar-postgres" --port=5432

# Terminal 2: Set environment variables and run backend
cd /path/to/backend

export DB_USER=nepalibazzar_user
export DB_PASSWORD=your_password
export DB_HOST=127.0.0.1
export DB_PORT=5432
export DB_NAME=nepalibazzar_db
export JWT_SECRET=your-super-secret-key-min-32-chars

go run cmd/server/main.go
```

**Or use .env file**:

```bash
# backend/.env
DB_USER=nepalibazzar_user
DB_PASSWORD=your_password
DB_HOST=127.0.0.1
DB_PORT=5432
DB_NAME=nepalibazzar_db
JWT_SECRET=dev-secret-key
PORT=8080
```

Then load before running:
```bash
set -a
source .env
set +a
go run cmd/server/main.go
```

### Option 2: Direct Connection String

```bash
# Set single environment variable
export DATABASE_URL="postgres://nepalibazzar_user:PASSWORD@127.0.0.1:5432/nepalibazzar_db?sslmode=disable"

go run cmd/server/main.go
```

---

## 🧪 Step 7: Test Connection

### Test from Command Line

```bash
# Using psql
psql "host=127.0.0.1 user=nepalibazzar_user password=YOUR_PASSWORD dbname=nepalibazzar_db"

# Once connected, test with:
\dt  # List tables
SELECT 1;  # Simple query
\q   # Quit

# Or one-liner
psql -h 127.0.0.1 -U nepalibazzar_user -d nepalibazzar_db -c "SELECT 1;"
```

### Test from Backend

```bash
# Start the backend
go run cmd/server/main.go

# Expected output:
# Initializing database...
# ✓ Database connected: nepalibazzar_db
# ✓ Migrations executed (4 files processed)
# ✓ Tables created...
# Server starting on :8080
```

### Test API

```bash
# In another terminal
curl -X POST http://localhost:8080/api/v1/auth/admin/setup-super-admin \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@nepalibazzar.com",
    "password": "AdminPass123!",
    "full_name": "System Administrator"
  }'
```

---

## 🚚 Step 8: Deploy to Google Cloud (Optional)

### Deploy to Cloud Run

```bash
# 1. Build Docker image
cd /path/to/backend

cat > Dockerfile << 'EOF'
FROM golang:1.21 AS builder
WORKDIR /app
COPY . .
RUN go mod download
RUN CGO_ENABLED=0 GOOS=linux go build -o server cmd/server/main.go

FROM alpine:latest
RUN apk --no-cache add ca-certificates
WORKDIR /root/
COPY --from=builder /app/server .
COPY --from=builder /app/migrations ./migrations
COPY --from=builder /app/seeds ./seeds
EXPOSE 8080
CMD ["./server"]
EOF

# 2. Build and push to Container Registry
PROJECT_ID="your-project-id"
docker build -t gcr.io/$PROJECT_ID/nepalibazzar-backend .
docker push gcr.io/$PROJECT_ID/nepalibazzar-backend

# 3. Deploy to Cloud Run
gcloud run deploy nepalibazzar-backend \
    --image=gcr.io/$PROJECT_ID/nepalibazzar-backend \
    --platform=managed \
    --region=us-central1 \
    --set-env-vars="DB_HOST=10.0.0.2,DB_USER=nepalibazzar_user,DB_PASSWORD=YOUR_PASSWORD,DB_NAME=nepalibazzar_db,JWT_SECRET=production-secret-key" \
    --vpc-connector=default \
    --allow-unauthenticated \
    --memory=512Mi \
    --cpu=1 \
    --timeout=3600s \
    --max-instances=10
```

### Deploy to Compute Engine

```bash
# 1. Create a VM instance
gcloud compute instances create nepalibazzar-backend \
    --project=$PROJECT_ID \
    --zone=us-central1-a \
    --machine-type=n1-standard-1 \
    --image-family=debian-11 \
    --image-project=debian-cloud \
    --network-interface=network-tier=PREMIUM,subnet=default \
    --scopes=https://www.googleapis.com/auth/cloud-platform

# 2. SSH into instance
gcloud compute ssh nepalibazzar-backend --zone=us-central1-a

# 3. Inside VM - Install Go and dependencies
sudo apt-get update
sudo apt-get install -y golang-1.21 git

# 4. Clone repository and set up
git clone <your-repo-url> /home/nepalibazzar
cd /home/nepalibazzar/backend

# 5. Install Cloud SQL Proxy
curl -o cloud-sql-proxy https://dl.google.com/cloudsql/cloud_sql_proxy.linux.amd64
chmod +x cloud-sql-proxy
sudo mv cloud-sql-proxy /usr/local/bin/

# 6. Create systemd service for backend
sudo tee /etc/systemd/system/nepalibazzar-backend.service > /dev/null << EOF
[Unit]
Description=Nepali Bazzar Backend
After=network.target

[Service]
Type=simple
User=nepalibazzar
WorkingDirectory=/home/nepalibazzar/backend
ExecStart=/usr/local/go/bin/go run cmd/server/main.go
Restart=always
RestartSec=10
Environment="DB_USER=nepalibazzar_user"
Environment="DB_PASSWORD=YOUR_PASSWORD"
Environment="DB_HOST=127.0.0.1"
Environment="DB_PORT=5432"
Environment="DB_NAME=nepalibazzar_db"
Environment="JWT_SECRET=production-secret-key"
Environment="PORT=8080"

[Install]
WantedBy=multi-user.target
EOF

# 7. Start service
sudo systemctl daemon-reload
sudo systemctl enable nepalibazzar-backend
sudo systemctl start nepalibazzar-backend

# Check status
sudo systemctl status nepalibazzar-backend
```

---

## 📊 Monitoring & Management

### View Instance Details

```bash
gcloud sql instances describe nepalibazzar-postgres \
    --project=$PROJECT_ID
```

### Create Backup

```bash
gcloud sql backups create \
    --instance=nepalibazzar-postgres \
    --project=$PROJECT_ID
```

### Access Cloud SQL Console

1. Go to [Cloud SQL Instances](https://console.cloud.google.com/sql/instances)
2. Click on your instance name
3. View:
   - **Overview**: Instance status, IP addresses, storage
   - **Backups**: Automated and manual backups
   - **Users**: Database users and permissions
   - **Databases**: Created databases
   - **Metrics**: CPU, Memory, Connections, Queries

### SSH to Cloud SQL (psql)

```bash
# If Cloud SQL Proxy is running
psql -h 127.0.0.1 -U nepalibazzar_user -d nepalibazzar_db

# Inside psql
\l  # List databases
\dt # List tables
\du # List users
\d admin_users  # Describe table
SELECT COUNT(*) FROM admin_users;  # Check data
```

---

## 🔐 Security Best Practices

✅ **Recommended**:
- Use Cloud SQL Proxy for connections (handles authentication)
- Set strong passwords (use `openssl rand -base64 32`)
- Enable Private IP for internal connections
- Regularly backup database
- Enable automated backups (default: 7 days retention)
- Use IAM roles for access control
- Encrypt backups (automatic on GCP)
- Monitor activity logs

❌ **Avoid**:
- Exposing public IP to untrusted networks
- Storing passwords in code
- Using default passwords
- Disabling backups
- Running with root database user
- Allowing all IPs (`0.0.0.0/0`)

---

## 💰 Cost Estimation (Monthly)

| Component | Type | Cost |
|-----------|------|------|
| Cloud SQL | db-f1-micro (~3 vCPU hours) | $6-8 |
| Storage | 100 GB | $5 |
| IP Address | Floating static IP (if used) | $1 |
| Data Transfer | Outbound (if >1 GB/month) | ~$0.12/GB |
| **Total Minimum** | Development | ~$13-15/month |

**Production estimate** (db-custom-2-8):
- Cloud SQL: ~$200/month
- Storage: ~$50/month
- Network: ~$10/month
- **Total**: ~$260/month

---

## 🆘 Troubleshooting

### Issue: Connection Refused
```
Error: connection refused
```
**Solution**:
- Ensure Cloud SQL Proxy is running
- Check firewall rules if using public IP
- Verify credentials in environment variables
- Restart proxy: `cloud-sql-proxy <instance-name> --port=5432`

### Issue: Authentication Failed
```
Error: FATAL: password authentication failed
```
**Solution**:
- Double-check DB_PASSWORD environment variable
- Verify user was created in Cloud SQL
- Reset password in Cloud SQL console
- Use correct username (not email)

### Issue: Database Not Found
```
Error: database "nepalibazzar_db" does not exist
```
**Solution**:
- Database wasn't created
- Check Cloud SQL console → Databases tab
- Create database: `gcloud sql databases create nepalibazzar_db ...`

### Issue: Migrations Not Applied
```
Error: relation "admin_users" does not exist
```
**Solution**:
- Migrations failed silently
- Check server logs for migration errors
- Run migrations manually:
  ```bash
  psql -h 127.0.0.1 -U nepalibazzar_user -d nepalibazzar_db < migrations/002_admin_management.sql
  ```

---

## 📞 Support Resources

- **GCP Documentation**: https://cloud.google.com/sql/docs
- **Cloud SQL Pricing**: https://cloud.google.com/sql/pricing
- **PostgreSQL Documentation**: https://www.postgresql.org/docs
- **gcloud CLI Reference**: https://cloud.google.com/sdk/gcloud/reference/sql

---

## ✅ Checklist

- [ ] GCP project created
- [ ] Cloud SQL API enabled
- [ ] Cloud SQL instance created (PostgreSQL)
- [ ] Database user created (nepalibazzar_user)
- [ ] Database created (nepalibazzar_db)
- [ ] Cloud SQL Proxy installed locally
- [ ] Backend .env configured with credentials
- [ ] Migrations executed successfully
- [ ] Super admin created via API
- [ ] Admin login working
- [ ] Backups configured
- [ ] Monitoring dashboard set up

---

**Status**: Ready for production GCP deployment
**Last Updated**: 2026-02-16
**Recommended for**: Development, Staging, and Production environments
