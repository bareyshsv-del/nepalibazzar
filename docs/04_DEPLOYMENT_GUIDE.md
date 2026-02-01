# Nepali Bazzar - Deployment & Infrastructure Guide

## Overview

This guide walks through deploying Nepali Bazzar to Google Cloud Platform (GCP) with full production-grade setup including CI/CD, monitoring, and security best practices.

---

## 1. GCP Project Setup

### 1.1 Create GCP Project

```bash
# Set project variables
export PROJECT_ID="nepali-bazzar-prod"
export PROJECT_NUMBER=$(gcloud projects describe $PROJECT_ID --format='value(projectNumber)')
export REGION="us-central1"  # or asia-south1 for Nepal proximity
export ZONE="us-central1-a"

# Create project
gcloud projects create $PROJECT_ID --name="Nepali Bazzar"

# Set as current project
gcloud config set project $PROJECT_ID
```

### 1.2 Enable Required APIs

```bash
gcloud services enable \
  run.googleapis.com \
  cloudbuild.googleapis.com \
  cloudsql.googleapis.com \
  storage-api.googleapis.com \
  secretmanager.googleapis.com \
  cloudlogging.googleapis.com \
  cloudmonitoring.googleapis.com \
  firebase.googleapis.com \
  compute.googleapis.com \
  servicenetworking.googleapis.com
```

### 1.3 Create Service Accounts

```bash
# Cloud Run service account
gcloud iam service-accounts create nepali-bazzar-cloudrun \
  --display-name="Cloud Run service account"

# Cloud SQL service account
gcloud iam service-accounts create nepali-bazzar-cloudsql \
  --display-name="Cloud SQL service account"

# Grant permissions
gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member=serviceAccount:nepali-bazzar-cloudrun@$PROJECT_ID.iam.gserviceaccount.com \
  --role=roles/cloudsql.client

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member=serviceAccount:nepali-bazzar-cloudrun@$PROJECT_ID.iam.gserviceaccount.com \
  --role=roles/storage.objectUser
```

---

## 2. Database Setup (Cloud SQL)

### 2.1 Create Cloud SQL Instance

```bash
export INSTANCE_NAME="nepali-bazzar-db"
export DB_PASSWORD=$(openssl rand -base64 32)

# Create PostgreSQL 15 instance
gcloud sql instances create $INSTANCE_NAME \
  --database-version=POSTGRES_15 \
  --tier=db-custom-2-8192 \
  --region=$REGION \
  --backup \
  --enable-bin-log \
  --retained-backups-count=7 \
  --transaction-log-retention-days=7 \
  --availability-type=REGIONAL \
  --storage-type=PD_SSD \
  --storage-size=100GB \
  --storage-auto-increase \
  --storage-auto-increase-limit=500

# Create database
gcloud sql databases create nepalibazzar-yorleek \
  --instance=$INSTANCE_NAME

# Create main user
gcloud sql users create nbapp \
  --instance=$INSTANCE_NAME \
  --password=$DB_PASSWORD

# Save connection string to Secret Manager
echo "postgres://nbapp:${DB_PASSWORD}@/nepalibazzar-yorleek?host=/cloudsql/$PROJECT_ID:$REGION:$INSTANCE_NAME" \
  | gcloud secrets create database-url --data-file=-
```

### 2.2 Create Private IP Connectivity

```bash
# Reserve private IP range
gcloud compute addresses create google-managed-services-$PROJECT_ID \
  --global \
  --purpose=VPC_PEERING \
  --prefix-length=16 \
  --network=default

# Create private connection
gcloud services vpc-peerings connect \
  --service=servicenetworking.googleapis.com \
  --ranges=google-managed-services-$PROJECT_ID \
  --network=default
```

### 2.3 Run Database Migrations

```bash
# Connect to Cloud SQL Proxy
cloud_sql_proxy -instances=$PROJECT_ID:$REGION:$INSTANCE_NAME=tcp:5432 &

# Run migrations
psql -h localhost -U nbapp -d nepalibazzar-yorleek < backend/migrations/001_initial_schema.sql
psql -h localhost -U nbapp -d nepalibazzar-yorleek < backend/migrations/002_add_indexes.sql
# ... run all migrations in sequence

# Kill proxy
kill %1
```

---

## 3. Storage Setup

### 3.1 Create Cloud Storage Buckets

```bash
# Product media bucket
gsutil mb -p $PROJECT_ID -l $REGION gs://$PROJECT_ID-products
gsutil lifecycle set - gs://$PROJECT_ID-products <<EOF
{
  "lifecycle": [
    {
      "action": {"type": "SetStorageClass", "storageClass": "NEARLINE"},
      "condition": {"age": 90}
    }
  ]
}
EOF

# User documents bucket (identity, business docs)
gsutil mb -p $PROJECT_ID -l $REGION gs://$PROJECT_ID-documents
gsutil versioning set on gs://$PROJECT_ID-documents

# Admin reports bucket (private)
gsutil mb -p $PROJECT_ID -l $REGION gs://$PROJECT_ID-admin-reports
gsutil versioning set on gs://$PROJECT_ID-admin-reports

# Set IAM permissions
gsutil iam ch serviceAccount:nepali-bazzar-cloudrun@$PROJECT_ID.iam.gserviceaccount.com:objectUser gs://$PROJECT_ID-products
gsutil iam ch serviceAccount:nepali-bazzar-cloudrun@$PROJECT_ID.iam.gserviceaccount.com:objectUser gs://$PROJECT_ID-documents
gsutil iam ch serviceAccount:nepali-bazzar-cloudrun@$PROJECT_ID.iam.gserviceaccount.com:objectUser gs://$PROJECT_ID-admin-reports
```

---

## 4. Secrets Management

### 4.1 Create Secrets in Secret Manager

```bash
# API signing key for JWT
openssl rand -base64 32 | gcloud secrets create jwt-secret --data-file=-

# Stripe API key (if using for payments)
echo "sk_live_YOUR_STRIPE_KEY" | gcloud secrets create stripe-api-key --data-file=-

# Firebase service account (for optional Firebase Auth)
cat firebase-service-account.json | gcloud secrets create firebase-sa --data-file=-

# Mailgun API key (for notifications)
echo "your_mailgun_api_key" | gcloud secrets create mailgun-api-key --data-file=-

# Grant service account access
gcloud secrets add-iam-policy-binding jwt-secret \
  --member=serviceAccount:nepali-bazzar-cloudrun@$PROJECT_ID.iam.gserviceaccount.com \
  --role=roles/secretmanager.secretAccessor

# ... repeat for all secrets
```

---

## 5. Redis Cache Setup

### 5.1 Create Memorystore Instance

```bash
gcloud redis instances create nepali-bazzar-cache \
  --size=2 \
  --region=$REGION \
  --redis-version=7.2 \
  --display-name="Nepali Bazzar Cache"

# Get connection string
gcloud redis instances describe nepali-bazzar-cache \
  --region=$REGION \
  --format='value(host)' > redis_host.txt

echo "6379" > redis_port.txt
```

---

## 6. Backend Deployment (Cloud Run)

### 6.1 Build & Push Docker Image

```bash
# Build image
docker build -t gcr.io/$PROJECT_ID/nepali-bazzar-api:latest \
  -f backend/Dockerfile \
  backend/

# Push to Container Registry
docker push gcr.io/$PROJECT_ID/nepali-bazzar-api:latest

# Or use Cloud Build directly
gcloud builds submit backend/ \
  --config=backend/cloudbuild.yaml \
  --substitutions=_SERVICE_NAME=nepali-bazzar-api,_REGION=$REGION
```

### 6.2 Deploy to Cloud Run

```bash
# Get secrets for environment
export JWT_SECRET=$(gcloud secrets versions access latest --secret=jwt-secret)
export DB_URL=$(gcloud secrets versions access latest --secret=database-url)

gcloud run deploy nepali-bazzar-api \
  --image=gcr.io/$PROJECT_ID/nepali-bazzar-api:latest \
  --region=$REGION \
  --memory=512Mi \
  --cpu=1 \
  --timeout=60 \
  --max-instances=100 \
  --min-instances=1 \
  --concurrency=80 \
  --no-allow-unauthenticated \
  --service-account=nepali-bazzar-cloudrun@$PROJECT_ID.iam.gserviceaccount.com \
  --set-env-vars=\
PORT=8080,\
ENVIRONMENT=production,\
PROJECT_ID=$PROJECT_ID,\
REGION=$REGION \
  --set-secrets=\
DATABASE_URL=database-url:latest,\
JWT_SECRET=jwt-secret:latest,\
STRIPE_API_KEY=stripe-api-key:latest,\
MAILGUN_API_KEY=mailgun-api-key:latest
```

### 6.3 Setup Load Balancer & SSL

```bash
# Create Global Static IP
gcloud compute addresses create nepali-bazzar-ip --global

export STATIC_IP=$(gcloud compute addresses describe nepali-bazzar-ip --global --format='value(address)')

# Create backend service
gcloud compute backend-services create nepali-bazzar-backend \
  --global \
  --protocol=HTTPS \
  --port-name=https \
  --health-checks=tcp-health-check

# Create instance group from Cloud Run
gcloud compute instance-groups managed create nepali-bazzar-ig \
  --base-instance-name=nepali-bazzar \
  --size=1 \
  --region=$REGION

# ... Additional load balancer configuration via Terraform or gcloud

# Create URL map
gcloud compute url-maps create nepali-bazzar-lb \
  --default-service=nepali-bazzar-backend

# Reserve SSL certificate (via Cloud Armor or Google-managed certificate)
gcloud compute ssl-certificates create nepali-bazzar-cert \
  --domains=api.nepalibazzar-yorleek.com

# Create HTTPS proxy
gcloud compute target-https-proxies create nepali-bazzar-https \
  --url-map=nepali-bazzar-lb \
  --ssl-certificates=nepali-bazzar-cert

# Create forwarding rule
gcloud compute forwarding-rules create nepali-bazzar-https-rule \
  --global \
  --target-https-proxy=nepali-bazzar-https \
  --address=nepali-bazzar-ip \
  --ports=443
```

---

## 7. Frontend Deployment (Flutter Web)

### 7.1 Build Flutter Web

```bash
cd frontend/flutter_app

# Get dependencies
flutter pub get

# Build release web
flutter build web --release

# Output is in build/web/
```

### 7.2 Deploy to Cloud Storage

```bash
# Upload to GCS
gsutil -m cp -r build/web/* gs://$PROJECT_ID-flutter-web/

# Configure for SPA routing (single-page app)
gsutil web set -m index.html -e 404.html gs://$PROJECT_ID-flutter-web

# Make public (if no authentication required)
gsutil iam ch allUsers:objectViewer gs://$PROJECT_ID-flutter-web
```

### 7.3 Setup Cloud CDN

```bash
# Create backend service for Cloud Storage
gcloud compute backend-buckets create nepali-bazzar-frontend \
  --gcs-bucket-name=$PROJECT_ID-flutter-web \
  --enable-cdn

# Create CDN policy
gcloud compute backend-buckets update nepali-bazzar-frontend \
  --cache-mode=CACHE_ALL_STATIC \
  --default-ttl=3600 \
  --max-ttl=31536000

# Create URL map for frontend
gcloud compute url-maps create nepali-bazzar-web \
  --default-service=nepali-bazzar-frontend

# Create SSL certificate for web domain
gcloud compute ssl-certificates create nepali-bazzar-web-cert \
  --domains=app.nepalibazzar-yorleek.com

# Create HTTPS proxy for frontend
gcloud compute target-https-proxies create nepali-bazzar-web-https \
  --url-map=nepali-bazzar-web \
  --ssl-certificates=nepali-bazzar-web-cert

# Create forwarding rule
gcloud compute forwarding-rules create nepali-bazzar-web-https \
  --global \
  --target-https-proxy=nepali-bazzar-web-https \
  --address=nepali-bazzar-web-ip \
  --ports=443
```

---

## 8. Domain & DNS Setup

### 8.1 Configure DNS

In your domain registrar (e.g., GoDaddy, Route 53):

```
# For API
api.nepalibazzar-yorleek.com  A  <STATIC_IP_API>

# For Frontend
app.nepalibazzar-yorleek.com  A  <STATIC_IP_WEB>

# Or use Cloud DNS for management
gcloud dns managed-zones create nepalibazzar-yorleek \
  --dns-name=nepalibazzar-yorleek.com

gcloud dns record-sets transaction start --zone=nepalibazzar-yorleek

gcloud dns record-sets transaction add <STATIC_IP_API> \
  --name=api.nepalibazzar-yorleek.com \
  --ttl=300 \
  --type=A \
  --zone=nepalibazzar-yorleek

gcloud dns record-sets transaction add <STATIC_IP_WEB> \
  --name=app.nepalibazzar-yorleek.com \
  --ttl=300 \
  --type=A \
  --zone=nepalibazzar-yorleek

gcloud dns record-sets transaction execute --zone=nepalibazzar-yorleek
```

---

## 9. Monitoring & Logging

### 9.1 Setup Cloud Logging

```bash
# Create log sink for backend errors
gcloud logging sinks create error-logs-sink \
  logging.googleapis.com/projects/$PROJECT_ID/logs/error \
  --log-filter='resource.type="cloud_run_revision" AND severity>=ERROR'

# Create log sink for admin actions (audit trail)
gcloud logging sinks create audit-logs-sink \
  logging.googleapis.com/projects/$PROJECT_ID/logs/audit \
  --log-filter='labels.event_type=("SELLER_APPROVE"|"SELLER_REJECT"|"PAYOUT_RELEASE")'
```

### 9.2 Setup Cloud Monitoring Alerts

```bash
# Create uptime check for API
gcloud monitoring uptime create nepali-bazzar-api-check \
  --display-name="Nepali Bazzar API" \
  --resource-type=uptime-url \
  --monitored-resource=monitored_resource.type=uptime_url,monitored_resource.labels.host=api.nepalibazzar-yorleek.com

# Create alert policy for high error rate
gcloud alpha monitoring policies create \
  --notification-channels=CHANNEL_ID \
  --display-name="API Error Rate High" \
  --condition-display-name="Error rate > 5%" \
  --condition-threshold-value=5 \
  --condition-threshold-duration=300s
```

### 9.3 Setup Cloud Trace

```bash
# Enable Cloud Trace for request tracing
gcloud services enable cloudtrace.googleapis.com

# Configure SDK to export traces
# In Go backend, use cloud.google.com/go/trace
```

---

## 10. Backup & Disaster Recovery

### 10.1 Database Backups

```bash
# Backups are automatic with Cloud SQL
# Verify backup configuration
gcloud sql instances describe $INSTANCE_NAME \
  --format='value(backupConfiguration)'

# On-demand backup
gcloud sql backups create \
  --instance=$INSTANCE_NAME

# Setup backup schedule
gcloud sql instances patch $INSTANCE_NAME \
  --backup-start-time=03:00 \
  --retained-backups-count=7 \
  --transaction-log-retention-days=7
```

### 10.2 Storage Backups

```bash
# Enable versioning on critical buckets (already done above)
gsutil versioning set on gs://$PROJECT_ID-documents

# Create cross-region replication
gsutil rewrite -s MULTI_REGIONAL gs://$PROJECT_ID-products/\*
```

### 10.3 Disaster Recovery Plan

1. **Failover**: Keep secondary Cloud Run instance in different region ready
2. **Database**: Use Cloud SQL backup snapshots to restore
3. **RTO**: Target < 1 hour
4. **RPO**: Target < 15 minutes

---

## 11. Security Hardening

### 11.1 Network Security

```bash
# Create VPC for private connectivity
gcloud compute networks create nepali-bazzar-vpc \
  --subnet-mode=custom

# Create firewall rules
gcloud compute firewall-rules create allow-https \
  --network=nepali-bazzar-vpc \
  --allow=tcp:443 \
  --source-ranges=0.0.0.0/0

# Enable Cloud Armor for DDoS protection
gcloud compute security-policies create nepali-bazzar-policy \
  --description="DDoS protection and bot prevention"

gcloud compute security-policies rules create 1000 \
  --action=deny-403 \
  --security-policy=nepali-bazzar-policy \
  --expression="origin.region_code == 'CN'"  # Example: Block specific regions
```

### 11.2 IAM Best Practices

```bash
# Create custom role for application developers
gcloud iam roles create nepaliBazzarDeveloper \
  --project=$PROJECT_ID \
  --title="Nepali Bazzar Developer" \
  --permissions=\
run.routes.update,\
cloudsql.instances.connect,\
storage.objects.get,\
storage.objects.list

# Assign role to team members
gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member=user:dev@example.com \
  --role=projects/$PROJECT_ID/roles/nepaliBazzarDeveloper
```

### 11.3 Secret Rotation

```bash
# Enable automatic rotation (example for JWT key)
gcloud secrets add-iam-policy-binding jwt-secret \
  --member=serviceAccount:nepali-bazzar-cloudrun@$PROJECT_ID.iam.gserviceaccount.com \
  --role=roles/secretmanager.secretAccessor

# Manual rotation process documented in wiki
# Steps:
# 1. Create new secret version
# 2. Deploy backend with new key
# 3. After verification, delete old version
```

---

## 12. CI/CD Pipeline (Cloud Build)

### 12.1 Create Cloud Build Configuration

**File**: `cloudbuild.yaml` (root)

```yaml
steps:
  # Build backend
  - name: 'gcr.io/cloud-builders/docker'
    id: 'build-backend'
    args: ['build', '-t', 'gcr.io/$PROJECT_ID/nepali-bazzar-api:$SHORT_SHA', 
           '-f', 'backend/Dockerfile', 'backend/']

  # Push backend image
  - name: 'gcr.io/cloud-builders/docker'
    id: 'push-backend'
    args: ['push', 'gcr.io/$PROJECT_ID/nepali-bazzar-api:$SHORT_SHA']

  # Run backend tests
  - name: 'gcr.io/cloud-builders/go'
    id: 'test-backend'
    args: ['test', './...']
    env: ['GO111MODULE=on']
    dir: 'backend'

  # Build Flutter web
  - name: 'gcr.io/cloud-builders/gke-deploy'
    id: 'build-flutter'
    args: ['run', 'flutter build web --release']
    dir: 'frontend/flutter_app'

  # Deploy backend to Cloud Run
  - name: 'gcr.io/cloud-builders/gke-deploy'
    id: 'deploy-backend'
    args:
      - run
      - deploy
      - nepali-bazzar-api
      - --image=gcr.io/$PROJECT_ID/nepali-bazzar-api:$SHORT_SHA
      - --region=$REGION
      - --platform=managed

  # Deploy frontend to Cloud Storage
  - name: 'gcr.io/cloud-builders/gcs'
    id: 'deploy-frontend'
    args: ['cp', '-r', 'build/web/*', 'gs://$PROJECT_ID-flutter-web/']
    dir: 'frontend/flutter_app'

images:
  - 'gcr.io/$PROJECT_ID/nepali-bazzar-api:$SHORT_SHA'

options:
  machineType: 'N1_HIGHCPU_8'
  logging: CLOUD_LOGGING_ONLY

timeout: '1800s'
```

### 12.2 Setup Cloud Build Trigger

```bash
# Connect GitHub repository
gcloud builds connect --repository-name=nepalibazzar-yorleek \
  --repository-owner=YOUR_ORG \
  --branch-pattern='^main$'

# Verify trigger created
gcloud builds triggers list
```

---

## 13. Scaling Considerations

### 13.1 Auto-Scaling Configuration

```bash
# Cloud Run auto-scales automatically, but configure limits
gcloud run services update nepali-bazzar-api \
  --region=$REGION \
  --min-instances=2 \
  --max-instances=100
```

### 13.2 Database Connection Pooling

```bash
# Use PgBouncer for connection pooling
gcloud compute instances create pgbouncer-instance \
  --zone=$ZONE \
  --machine-type=e2-medium \
  --image-family=debian-11 \
  --image-project=debian-cloud

# Install and configure PgBouncer on instance
# Config: /etc/pgbouncer/pgbouncer.ini
```

---

## 14. Cost Optimization

### 14.1 Estimate Monthly Costs

```
Backend (Cloud Run):
  - 100 instances × 512MB × $0.00002500 per hour ≈ $432/month
  - Requests: 1M/month × $0.40 per 1M ≈ $400/month

Database (Cloud SQL):
  - 2 vCPU, 8GB RAM ≈ $200/month
  - Storage: 100GB × $0.17 ≈ $17/month
  - Backups: $0.026/GB × 50GB ≈ $1.30/month

Storage (Cloud Storage):
  - Products: 1TB × $0.020 ≈ $20/month
  - Documents: 100GB × $0.020 ≈ $2/month
  - CDN: 10TB × $0.085 ≈ $850/month

Cache (Memorystore):
  - 2GB Redis ≈ $30/month

Total: ~$1,950/month for production baseline
```

### 14.2 Cost Reduction Tips

1. **Increase min instances** from 1 to 2 if acceptable for reliability
2. **Use committed use discounts** for predictable workloads
3. **Enable Cloud CDN** to reduce bandwidth costs (already done)
4. **Archive old admin reports** to Cloud Archive Storage after 90 days
5. **Schedule non-critical batch jobs** during off-peak hours

---

## 15. Monitoring Checklist

### Pre-Production Verification

- [ ] Database backups running on schedule
- [ ] SSL certificates valid and auto-renewing
- [ ] Logging configured and log retention set
- [ ] Monitoring alerts configured
- [ ] Secrets stored in Secret Manager
- [ ] IAM roles configured with least privilege
- [ ] Cloud Armor DDoS protection enabled
- [ ] Rate limiting configured on API
- [ ] CORS headers set correctly
- [ ] Health checks passing
- [ ] Load balancer traffic routed correctly
- [ ] Performance baseline established
- [ ] Incident response plan documented

### Post-Deployment

- [ ] Verify all endpoints responding (200 OK)
- [ ] Test auth flow end-to-end
- [ ] Verify database transactions
- [ ] Test file upload to Cloud Storage
- [ ] Check log aggregation
- [ ] Verify alerts trigger on test errors
- [ ] Monitor error rate (target: < 0.5%)
- [ ] Monitor P99 latency (target: < 500ms)
- [ ] Test database failover
- [ ] Document any deviations

---

## 16. Maintenance & Updates

### 16.1 Regular Maintenance

```bash
# Weekly: Check error logs
gcloud logging read 'severity>=ERROR' \
  --limit=100 \
  --format=json

# Monthly: Review and optimize slow queries
gcloud sql instances describe $INSTANCE_NAME \
  --format='value(settings.insightsConfig)'

# Quarterly: Update dependencies
go get -u ./...
flutter pub upgrade

# Quarterly: Review and update security policies
```

### 16.2 Database Maintenance

```bash
# Analyze query performance
gcloud sql operations list --instance=$INSTANCE_NAME

# Vacuum database (remove dead rows)
# Run during low-traffic window
```

---

## 17. Troubleshooting

### Common Issues & Solutions

**Cloud Run deployment fails:**
```bash
# Check build logs
gcloud builds log $(gcloud builds list --limit=1 --format='value(id)')

# Verify image can run locally
docker run -p 8080:8080 gcr.io/$PROJECT_ID/nepali-bazzar-api:latest

# Check service account permissions
gcloud projects get-iam-policy $PROJECT_ID --flatten="bindings[].members" \
  --filter="bindings.members:nepali-bazzar-cloudrun*"
```

**Database connection timeout:**
```bash
# Verify Cloud SQL proxy running
ps aux | grep cloud_sql_proxy

# Check VPC peering
gcloud services vpc-peerings list --service=servicenetworking.googleapis.com

# Verify firewall allows Cloud Run IP range
gcloud compute firewall-rules list --filter="name:default-allow-sql"
```

**Flutter web not loading:**
```bash
# Check Cloud Storage bucket permissions
gsutil iam get gs://$PROJECT_ID-flutter-web

# Verify CDN cache is cleared
gsutil -m rm -r gs://$PROJECT_ID-flutter-web/*
gsutil -m cp -r frontend/flutter_app/build/web/* gs://$PROJECT_ID-flutter-web/
```

---

## 18. Rollback Procedure

### 18.1 Rollback Backend

```bash
# List recent Cloud Run revisions
gcloud run revisions list --service=nepali-bazzar-api --region=$REGION

# Rollback to previous revision
gcloud run services update nepali-bazzar-api \
  --region=$REGION \
  --to-revisions=<previous-revision-id>=100
```

### 18.2 Rollback Database

```bash
# List available backup snapshots
gcloud sql backups list --instance=$INSTANCE_NAME

# Restore from backup
gcloud sql backups restore <BACKUP_ID> \
  --backup-instance=$INSTANCE_NAME \
  --backup-configuration=default
```

### 18.3 Rollback Frontend

```bash
# Remove recent files from Cloud Storage
gsutil -m rm gs://$PROJECT_ID-flutter-web/*

# Restore from previous build
gsutil -m cp -r gs://backup-bucket/build-<date>/web/* gs://$PROJECT_ID-flutter-web/
```

---

## Appendix: Environment Variables

### Backend Environment Variables

```
# Server
PORT=8080
ENVIRONMENT=production
PROJECT_ID=nepali-bazzar-prod
REGION=us-central1

# Database
DATABASE_URL=postgres://user:pass@host/db

# Security
JWT_SECRET=<from Secret Manager>
JWT_EXPIRY_HOURS=24

# Services
STRIPE_API_KEY=<from Secret Manager>
MAILGUN_API_KEY=<from Secret Manager>
MAILGUN_DOMAIN=mail.nepalibazzar-yorleek.com

# File Storage
GCS_PRODUCT_BUCKET=$PROJECT_ID-products
GCS_DOCUMENT_BUCKET=$PROJECT_ID-documents
GCS_ADMIN_REPORTS_BUCKET=$PROJECT_ID-admin-reports

# Cache
REDIS_HOST=<Memorystore IP>
REDIS_PORT=6379

# Logging
LOG_LEVEL=info
```

### Flutter Environment Variables

```
API_BASE_URL=https://api.nepalibazzar-yorleek.com/v1
APP_ENV=production
ENABLE_ANALYTICS=true
```

---

**Last Updated**: January 2026
**Deployment Status**: Production Ready
**Next Steps**: Begin beta testing and gradually scale user base
