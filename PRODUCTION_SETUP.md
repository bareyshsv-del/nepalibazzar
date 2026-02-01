# Nepali Bazzar - Production Ready Setup

## Quick Start Guide

This guide covers getting the admin app production-ready with minimal setup.

### Prerequisites
- GCP Account with billing enabled
- gcloud CLI installed
- Docker installed
- PostgreSQL (local for testing, Cloud SQL for production)

---

## Phase 1: Local Development Setup

### 1.1 Database Setup

```bash
# Create local PostgreSQL database for testing
createdb nepalibazzar_dev

# Run migrations
psql -d nepalibazzar_dev -f backend/migrations/001_initial_schema.sql

# Verify schema created
psql -d nepalibazzar_dev -c "\dt"
```

### 1.2 Backend Configuration

Create `.env` file in `backend/`:

```env
# Server
PORT=8080
ENVIRONMENT=development
DATABASE_URL=postgres://user:password@localhost:5432/nepalibazzar_dev

# Security
JWT_SECRET=your-dev-secret-key-change-in-production
JWT_EXPIRY_HOURS=24

# Optional Services
STRIPE_API_KEY=sk_test_...
MAILGUN_API_KEY=your_key
MAILGUN_DOMAIN=mail.example.com

# File Storage (Firebase or GCS)
FIREBASE_PROJECT_ID=nepalibazzar-yorleek-dev
GCS_BUCKET=nepalibazzar-yorleek-dev-products
```

### 1.3 Start Backend Locally

```bash
cd backend/cmd/server
go run main.go
# Server runs on http://localhost:8080
```

### 1.4 Update Admin App Config

In `frontend/admin_app/lib/main.dart`, add API configuration:

```dart
const String apiBaseUrl = 'http://localhost:8080/v1';  // For local dev
// const String apiBaseUrl = 'https://api.nepalibazzar-yorleek.com/v1';  // For production
```

---

## Phase 2: Cloud Setup (Production)

### 2.1 GCP Project Setup

```bash
export PROJECT_ID="nepalibazzar-yorleek-prod"
export REGION="asia-south1"  # or us-central1

# Create and configure GCP project
gcloud projects create $PROJECT_ID

gcloud config set project $PROJECT_ID

# Enable required APIs
gcloud services enable \
  cloudsql.googleapis.com \
  compute.googleapis.com \
  run.googleapis.com \
  storage-api.googleapis.com \
  secretmanager.googleapis.com \
  cloudbuild.googleapis.com
```

### 2.2 Cloud SQL Database

```bash
# Create Cloud SQL instance
gcloud sql instances create nepalibazzar-yorleek-db \
  --database-version=POSTGRES_15 \
  --tier=db-f1-micro \
  --region=$REGION \
  --storage-type=PD_SSD \
  --storage-size=10GB

# Create database
gcloud sql databases create nepalibazzar-yorleek \
  --instance=nepalibazzar-yorleek-db

# Create database user
gcloud sql users create nbapp \
  --instance=nepalibazzar-yorleek-db \
  --password=$(openssl rand -base64 32)

# Get connection details
gcloud sql instances describe nepalibazzar-yorleek-db --format='value(connectionName)'
```

### 2.3 Run Migrations on Cloud SQL

```bash
# Get password
DB_PASS=$(gcloud sql users describe nbapp --instance=nepalibazzar-yorleek-db --format='value(password)')

# Connect via Cloud SQL Proxy (install if needed)
# https://cloud.google.com/sql/docs/postgres/sql-proxy

cloud_sql_proxy -instances=$PROJECT_ID:$REGION:nepalibazzar-yorleek-db=tcp:5432 &

# Run migrations
PGPASSWORD=$DB_PASS psql -h localhost -U nbapp -d nepalibazzar-yorleek \
  < backend/migrations/001_initial_schema.sql

# Kill proxy
kill %1
```

### 2.4 Create Secrets

```bash
# JWT Secret
openssl rand -base64 32 | gcloud secrets create jwt-secret --data-file=-

# Store database URL in Secret Manager
echo "postgresql://nbapp:${DB_PASS}@/nepalibazzar-yorleek?host=/cloudsql/${PROJECT_ID}:${REGION}:nepalibazzar-yorleek-db" \
  | gcloud secrets create database-url --data-file=-

# Grant Cloud Run service account access
gcloud secrets add-iam-policy-binding jwt-secret \
  --member=serviceAccount:${PROJECT_ID}@appspot.gserviceaccount.com \
  --role=roles/secretmanager.secretAccessor

gcloud secrets add-iam-policy-binding database-url \
  --member=serviceAccount:${PROJECT_ID}@appspot.gserviceaccount.com \
  --role=roles/secretmanager.secretAccessor
```

### 2.5 Cloud Storage for Files

```bash
# Create bucket for product images
gsutil mb -p $PROJECT_ID -l $REGION gs://$PROJECT_ID-products

# Set permissions
gsutil iam ch serviceAccount:${PROJECT_ID}@appspot.gserviceaccount.com:objectAdmin gs://$PROJECT_ID-products
```

---

## Phase 3: Backend Deployment

### 3.1 Create Dockerfile

Create `backend/Dockerfile`:

```dockerfile
FROM golang:1.21-alpine AS builder
WORKDIR /app
COPY . .
RUN go build -o server cmd/server/main.go

FROM alpine:3.18
RUN apk add --no-cache ca-certificates
WORKDIR /app
COPY --from=builder /app/server .
EXPOSE 8080
CMD ["./server"]
```

### 3.2 Build and Deploy to Cloud Run

```bash
# Build image
docker build -t gcr.io/$PROJECT_ID/nepalibazzar-yorleek-api:latest backend/

# Push to Container Registry
docker push gcr.io/$PROJECT_ID/nepalibazzar-yorleek-api:latest

# Deploy to Cloud Run
gcloud run deploy nepalibazzar-yorleek-api \
  --image=gcr.io/$PROJECT_ID/nepalibazzar-yorleek-api:latest \
  --region=$REGION \
  --memory=512Mi \
  --cpu=1 \
  --timeout=60 \
  --max-instances=10 \
  --allow-unauthenticated \
  --set-env-vars="PORT=8080,ENVIRONMENT=production" \
  --set-secrets="DATABASE_URL=database-url:latest,JWT_SECRET=jwt-secret:latest"

# Get API URL
gcloud run services describe nepalibazzar-yorleek-api \
  --region=$REGION \
  --format='value(status.url)'
```

---

## Phase 4: Frontend Deployment

### 4.1 Update API Configuration

Update `frontend/admin_app/lib/main.dart`:

```dart
// Get API URL from Cloud Run service
const String apiBaseUrl = 'https://nepalibazzar-yorleek-api-xxxxx.run.app/v1';
```

### 4.2 Build Flutter Web

```bash
cd frontend/admin_app

# Get dependencies
flutter pub get

# Build release
flutter build web --release

# Output in: build/web/
```

### 4.3 Deploy to Cloud Storage

```bash
# Create bucket
gsutil mb -p $PROJECT_ID -l $REGION gs://$PROJECT_ID-admin-app

# Upload files
gsutil -m cp -r frontend/admin_app/build/web/* gs://$PROJECT_ID-admin-app/

# Configure for SPA
gsutil web set -m index.html -e 404.html gs://$PROJECT_ID-admin-app

# Make public
gsutil iam ch allUsers:objectViewer gs://$PROJECT_ID-admin-app
```

### 4.4 Enable Cloud CDN

```bash
# Create backend service
gcloud compute backend-buckets create admin-app-backend \
  --gcs-bucket-name=$PROJECT_ID-admin-app \
  --enable-cdn

# Update cache settings
gcloud compute backend-buckets update admin-app-backend \
  --cache-mode=CACHE_ALL_STATIC \
  --default-ttl=3600

# Create URL map
gcloud compute url-maps create admin-app-lb \
  --default-service=admin-app-backend

# Create SSL certificate
gcloud compute ssl-certificates create admin-app-cert \
  --domains=admin.nepalibazzar-yorleek.com

# Create HTTPS proxy
gcloud compute target-https-proxies create admin-app-https \
  --url-map=admin-app-lb \
  --ssl-certificates=admin-app-cert

# Reserve static IP
gcloud compute addresses create admin-app-ip --global

# Get IP address
STATIC_IP=$(gcloud compute addresses describe admin-app-ip --global --format='value(address)')

# Create forwarding rule
gcloud compute forwarding-rules create admin-app-https-rule \
  --global \
  --target-https-proxy=admin-app-https \
  --address=admin-app-ip \
  --ports=443

echo "Admin app IP: $STATIC_IP"
```

---

## Phase 5: Domain & DNS

### 5.1 Setup Domain DNS

Point your domain registrar to the static IP:

```
admin.nepalibazzar-yorleek.com  A  <STATIC_IP_FROM_ABOVE>
api.nepalibazzar-yorleek.com    A  <CLOUD_RUN_IP>
```

Or use Cloud DNS:

```bash
# Create DNS zone
gcloud dns managed-zones create nepalibazzar-yorleek-zone \
  --dns-name=nepalibazzar-yorleek.com

# Add DNS records
gcloud dns record-sets transaction start --zone=nepalibazzar-yorleek-zone
gcloud dns record-sets transaction add $STATIC_IP \
  --name=admin.nepalibazzar-yorleek.com \
  --ttl=300 \
  --type=A \
  --zone=nepalibazzar-yorleek-zone
gcloud dns record-sets transaction execute --zone=nepalibazzar-yorleek-zone
```

---

## Phase 6: Monitoring & Logging

### 6.1 Setup Logging

```bash
# View Cloud Run logs
gcloud run services logs read nepalibazzar-yorleek-api \
  --region=$REGION \
  --limit=50

# Create error log sink
gcloud logging sinks create error-logs \
  logging.googleapis.com/projects/$PROJECT_ID/logs/error \
  --log-filter='resource.type="cloud_run_revision" AND severity>=ERROR'
```

### 6.2 Health Checks

```bash
# Test API health
curl https://api.nepalibazzar-yorleek.com/v1/health

# Should return: {"status":"healthy","version":"1.0.0"}
```

---

## Phase 7: Backup & Disaster Recovery

### 7.1 Database Backups

```bash
# Create automated backup
gcloud sql instances patch nepalibazzar-yorleek-db \
  --backup-start-time=03:00 \
  --retained-backups-count=7

# Create on-demand backup
gcloud sql backups create \
  --instance=nepalibazzar-yorleek-db
```

### 7.2 Verify Backups

```bash
# List backups
gcloud sql backups list --instance=nepalibazzar-yorleek-db
```

---

## Verification Checklist

### Pre-Production

- [ ] Database running and accessible
- [ ] Migrations applied successfully
- [ ] Secrets stored in Secret Manager
- [ ] Backend API deployed to Cloud Run
- [ ] Frontend built and deployed to Cloud Storage
- [ ] DNS configured
- [ ] SSL certificates valid
- [ ] Logging enabled
- [ ] Backups configured

### Post-Deployment

- [ ] API health check passing: `GET /health` → 200 OK
- [ ] Admin app loads: `https://admin.nepalibazzar-yorleek.com`
- [ ] Can login to admin app
- [ ] Create/read/update/delete operations work
- [ ] File uploads work
- [ ] Error logs captured in Cloud Logging
- [ ] Cold start time < 30 seconds
- [ ] No errors in browser console

---

## Cost Estimation

**Monthly Costs (Minimal Setup)**:
- Cloud SQL (db-f1-micro): ~$8
- Cloud Run (1GB requests): ~$5
- Cloud Storage (10GB): ~$0.30
- Cloud CDN (minimal traffic): ~$5
- DNS: Free

**Total**: ~$20/month for minimal setup

Scales up as traffic increases.

---

## Next Steps

1. Complete Phases 1-7 above
2. Migrate to buyer app (same process)
3. Set up CI/CD with Cloud Build
4. Configure monitoring alerts
5. Plan scaling strategy

For detailed GCP setup, see: `docs/04_DEPLOYMENT_GUIDE.md`
