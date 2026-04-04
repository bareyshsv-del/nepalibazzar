# Full Stack Deployment Guide - Updated for React Admin Frontend

This guide explains how to deploy the Nepali Bazzar full stack to Firebase and Google Cloud.

## Overview

The deployment consists of:
- **Backend**: Go REST API deployed to Google Cloud Run
- **Frontend**: React admin application deployed to Firebase Hosting
- **Database**: Cloud SQL PostgreSQL
- **Storage**: Google Cloud Storage
- **Messaging**: Gmail SMTP for email notifications

## Prerequisites

Before deploying, ensure you have:

1. **Google Cloud Account** with a project set up
   ```bash
   gcloud init
   gcloud auth login
   gcloud config set project nepalibazzar-yorleek
   ```

2. **Firebase CLI**
   ```bash
   npm install -g firebase-tools
   firebase login
   ```

3. **Docker** for building backend images
   ```bash
   docker --version
   ```

4. **Required credentials in .env files**
   - Backend: `backend/.env` or Cloud Run environment variables
   - Frontend: Environment variables for API endpoints

## Step 1: Backend Deployment to Cloud Run

### a. Build and Push Docker Image

```bash
cd backend

# Build Docker image
docker build -t gcr.io/nepalibazzar-yorleek/nepalibazzar-yorleek-api:latest .

# Push to Google Container Registry
docker push gcr.io/nepalibazzar-yorleek/nepalibazzar-yorleek-api:latest
```

### b. Deploy to Cloud Run

```bash
gcloud run deploy nepalibazzar-yorleek-api \
  --image gcr.io/nepalibazzar-yorleek/nepalibazzar-yorleek-api:latest \
  --platform managed \
  --region asia-south1 \
  --allow-unauthenticated \
  --memory 512Mi \
  --cpu 1 \
  --timeout 300 \
  --max-instances 10 \
  --set-env-vars="\
ENVIRONMENT=production,\
PORT=8080,\
PROJECT_ID=nepalibazzar-yorleek,\
REGION=asia-south1,\
LOG_LEVEL=info,\
LOG_FORMAT=json,\
JWT_SECRET=<your-jwt-secret>,\
DB_HOST=<cloud-sql-host>,\
DB_PORT=5432,\
DB_USER=<db-user>,\
DB_PASSWORD=<db-password>,\
DB_NAME=nepalibazzar_prod,\
GMAIL_FROM_EMAIL=<admin-email@gmail.com>,\
GMAIL_APP_PASSWORD=<app-password>,\
GMAIL_FROM_NAME='Nepal Bazaar Admin',\
ADMIN_APP_URL=https://admin-app-nepalibazzar-yorleek.web.app"
```

**Note**: Store sensitive values in Google Cloud Secret Manager and reference them, don't hardcode.

### c. Set Cloud Run Secrets (Recommended for Production)

```bash
# Create secrets in Google Cloud Secret Manager
gcloud secrets create jwt-secret --data-file=- <<< "your-jwt-secret"
gcloud secrets create db-password --data-file=- <<< "your-db-password"
gcloud secrets create gmail-app-password --data-file=- <<< "your-gmail-app-password"

# Grant Cloud Run service account access to secrets (see .env.production.example)
```

## Step 2: Frontend Deployment to Firebase Hosting

### a. Build React App

```bash
cd frontend/admin_react

# Install dependencies
npm install

# Build for production
npm run build
```

### b. Deploy to Firebase Hosting

```bash
# From project root
firebase deploy --only hosting:admin-app
```

The app will be available at: `https://admin-app-nepalibazzar-yorleek.web.app`

## Step 3: Configure CORS

Update Cloud Run environment variables to allow requests from the deployed frontend:

```bash
gcloud run services update nepalibazzar-yorleek-api \
  --region asia-south1 \
  --set-env-vars="CORS_ALLOWED_ORIGINS=https://admin-app-nepalibazzar-yorleek.web.app,http://localhost:3000,http://localhost:5173"
```

## Step 4: Updated Environment Configuration

### Backend Environment Variables

Key variables for production:

| Variable | Description | Example |
|----------|-------------|---------|
| `ENVIRONMENT` | Deployment environment | `production` |
| `PORT` | Server port | `8080` |
| `DATABASE_URL` | PostgreSQL connection | `postgresql://user:pass@host:5432/db` |
| `JWT_SECRET` | JWT signing key | Generated secret |
| `GMAIL_FROM_EMAIL` | Gmail sender email | `admin@example.com` |
| `GMAIL_APP_PASSWORD` | Gmail app password | 16-char password |
| `ADMIN_APP_URL` | Frontend URL for email links | `https://admin-app...web.app` |
| `CORS_ALLOWED_ORIGINS` | Allowed frontend origins | `https://admin-app...web.app,http://localhost:3000` |

### Frontend Environment Variables

The React app will automatically detect the backend URL from the environment:

```bash
# .env.production
VITE_API_BASE_URL=https://<backend-cloud-run-url>/api/v1
```

## Full Stack Deployment Script

Run the complete deployment with one command:

```bash
# Deploy everything
bash deploy_full_stack.sh

# Or with specific options
bash deploy_full_stack.sh --project nepalibazzar-yorleek --region asia-south1

# Skip frontend build (use existing compiled files)
bash deploy_full_stack.sh --skip-build

# Skip specific components
bash deploy_full_stack.sh --skip-migrations --skip-seed
```

### Script Options

| Option | Description |
|--------|-------------|
| `--skip-backend` | Skip backend deployment |
| `--skip-frontend` | Skip frontend deployment |
| `--skip-migrations` | Skip database migrations |
| `--skip-seed` | Skip database seeding |
| `--skip-build` | Skip frontend build (uses dist folder) |
| `--project PROJECT_ID` | Override Google Cloud project |
| `--region REGION` | Override deployment region |

## Monitoring Deployment

### View Backend Logs

```bash
gcloud run logs read nepalibazzar-yorleek-api --region asia-south1 --limit 50
```

### Check Backend Health

```bash
curl https://<cloud-run-url>/health
```

### View Frontend Deployment

```bash
firebase hosting:channel:list
```

## Troubleshooting

### Backend Issues

**Connection to Database Fails**
- Verify Cloud SQL instance is running
- Check firewall rules allow Cloud Run ↔ Cloud SQL
- Verify `DATABASE_URL` format

**Email Not Sending**
- Verify Gmail 2-Step Verification is enabled
- Verify App Password is correct (16 characters, no spaces)
- Check CORS if frontend can't reach email endpoints

### Frontend Issues

**API Requests Fail**
- Verify `VITE_API_BASE_URL` points to correct backend
- Check CORS settings on backend
- Verify backend is running and accessible

**Images/Assets Not Loading**
- Verify paths in production build
- Check Cloud Storage bucket permissions
- Clear browser cache

## Security Checklist

- [ ] JWT_SECRET is strong and unique
- [ ] Database passwords are stored in Cloud Secret Manager
- [ ] Email credentials stored in Secret Manager
- [ ] Cloud Run service account has minimal permissions
- [ ] CORS is restricted to known origins only
- [ ] SSL/TLS enabled (automatic with Firebase Hosting)
- [ ] Database backups are configured
- [ ] Monitoring and alerts configured

## Rollback

If you need to rollback to a previous version:

```bash
# List previous deployments
gcloud run revisions list --service=nepalibazzar-yorleek-api --region=asia-south1

# Deploy specific revision
gcloud run deploy nepalibazzar-yorleek-api \
  --image gcr.io/nepalibazzar-yorleek/nepalibazzar-yorleek-api:<previous-version> \
  --region asia-south1
```

## Next Steps

1. Set up monitoring with Cloud Logging
2. Configure Cloud Trace for performance monitoring
3. Set up error reporting with Cloud Error Reporting
4. Enable CI/CD pipeline with Cloud Build
5. Configure custom domain (optional)
6. Set up automated backups for database
