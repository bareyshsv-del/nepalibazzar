# Environment Variables Deployment Guide

## Overview

This project uses environment variables for configuration in different deployment environments. All sensitive values should be stored securely and never committed to version control.

## Files

### `.env.example` (Shared Template)
**Location:** `backend/.env.example`
- Shared across all environments
- Documents all required variables
- Updated when new configuration is needed
- **Safe to commit** (no secrets)

### `.env.local.example` (Local Development)
**Location:** `backend/.env.local.example`
- Template for developers to set up local environment
- Includes example values for local testing
- Instructions for generating secrets
- **Safe to commit** (no secrets)

### `.env.production.example` (Production Template)
**Location:** `backend/.env.production.example`
- Template for production deployments
- Includes Cloud SQL, GCS, and Cloud Secret Manager references
- Instructions for securing credentials
- **Safe to commit** (no secrets)

## Quick Start

### Local Development

1. **Copy the template:**
   ```bash
   cp backend/.env.local.example backend/.env
   ```

2. **Fill in your values:**
   ```bash
   # Edit backend/.env and replace YOUR_VALUES with actual values
   GMAIL_FROM_EMAIL=your-gmail@gmail.com
   GMAIL_APP_PASSWORD=xxxx xxxx xxxx xxxx  # From Google Account
   DB_PASSWORD=your-local-db-password
   ```

3. **Start the backend:**
   ```bash
   cd backend
   source .env  # Linux/Mac
   # or set variables from .env in your shell/IDE
   go run cmd/server/main.go
   ```

### Production Deployment (Google Cloud Run)

1. **Create secrets in Google Cloud Secret Manager:**
   ```bash
   gcloud secrets create gmail-app-password \
     --replication-policy="automatic" \
     --data-file=- <<< "xxxx xxxx xxxx xxxx"
   
   gcloud secrets create jwt-secret \
     --replication-policy="automatic" \
     --data-file=- <<< "your-generated-secret"
   
   gcloud secrets create db-password \
     --replication-policy="automatic" \
     --data-file=- <<< "your-database-password"
   ```

2. **Update Cloud Run service with secret references:**
   ```bash
   gcloud run deploy nepalibazzar-backend \
     --image=gcr.io/nepalibazzar-yorleek/server:latest \
     --set-env-vars="GMAIL_FROM_EMAIL=noreply@nepalibazzar.com" \
     --set-env-vars="GMAIL_FROM_NAME=Nepal Bazaar Admin" \
     --set-env-vars="ADMIN_APP_URL=https://admin.nepalibazzar.com" \
     --set-secrets="GMAIL_APP_PASSWORD=gmail-app-password:latest" \
     --set-secrets="JWT_SECRET=jwt-secret:latest" \
     --set-secrets="DB_PASSWORD=db-password:latest"
   ```

3. **Or use via Docker/Cloud Build:**
   ```bash
   # In your dockerfile or cloud-build.yaml
   gcloud builds run my-build \
     --config=cloudbuild.yaml \
     --substitutions=_GMAIL_APP_PASSWORD=$(gcloud secrets versions access latest --secret="gmail-app-password")
   ```

## Gmail SMTP Configuration

### Required for Email Invitations

1. **Gmail Account Setup (One-time):**
   - Go to https://myaccount.google.com/security
   - Enable 2-Step Verification
   - Go to https://myaccount.google.com/apppasswords
   - Select "Mail" and "Windows Computer" (or your OS)
   - Generate 16-character app password
   - Copy the password (format: `xxxx xxxx xxxx xxxx`)

2. **Set Environment Variables:**
   ```bash
   GMAIL_FROM_EMAIL=your-email@gmail.com
   GMAIL_APP_PASSWORD=xxxx xxxx xxxx xxxx  # The 16-char password
   GMAIL_FROM_NAME=Nepal Bazaar Admin      # Optional, defaults to this
   ADMIN_APP_URL=http://localhost:3000     # For invitation links
   ```

3. **Backend will initialize with:**
   ```
   ✅ Gmail SMTP email service initialized
      From: Nepal Bazaar Admin <your-email@gmail.com>
      SMTP: smtp.gmail.com:587
   ```

## Environment Variables Reference

### Critical Variables (Required)

| Variable | Purpose | Example |
|----------|---------|---------|
| `GMAIL_FROM_EMAIL` | Gmail account for sending invitations | `noreply@gmail.com` |
| `GMAIL_APP_PASSWORD` | App password from Google Account | `xxxx xxxx xxxx xxxx` |
| `DB_HOST` | Database server | `localhost` or Cloud SQL IP |
| `DB_USER` | Database username | `nepalibazzar_user` |
| `DB_PASSWORD` | Database password | `secure_password` |
| `JWT_SECRET` | Secret for signing JWT tokens | `generated_secret_key` |

### Optional Variables (Email)

| Variable | Purpose | Default |
|----------|---------|---------|
| `GMAIL_FROM_NAME` | Display name in emails | `Nepal Bazaar Admin` |
| `ADMIN_APP_URL` | Base URL for registration links | `http://localhost:3000` |

## Validation

###Backend will log on startup:

```
✅ Gmail SMTP email service initialized
   From: Nepal Bazaar Admin <your-email@gmail.com>
   SMTP: smtp.gmail.com:587
```

Or if disabled:

```
⚠️  GMAIL_FROM_EMAIL or GMAIL_APP_PASSWORD not set - email sending disabled
   To enable: set GMAIL_FROM_EMAIL and GMAIL_APP_PASSWORD environment variables
```

## Best Practices

### ✅ Do's
- Store secrets in Google Cloud Secret Manager
- Use environment-specific files (`.env.local`, `.env.production`)
- Document all variables with examples
- Use strong, generated secrets for production
- Rotate secrets periodically

### ❌ Don'ts
- Never commit actual secrets to version control
- Never hardcode secrets in code
- Never share `.env` or secret files
- Never use same secrets across environments
- Never log sensitive values

## Troubleshooting

### Email not sending?
```bash
# Check the backend logs for:
✅ Email service initialized message
⚠️  Email service disabled message
❌ Failed to send email message

# Common issues:
- GMAIL_FROM_EMAIL not set
- GMAIL_APP_PASSWORD incorrect or expired
- 2-Step Verification not enabled on Gmail
```

### Database connection fails?
```bash
# Verify:
- DB_HOST is correct (localhost for dev, Cloud SQL IP for prod)
- DB_USER and DB_PASSWORD are correct
- Database service is running
- Cloud SQL proxy is running (if using Cloud SQL)
```

## CI/CD Integration

### GitHub Actions Example
```yaml
- name: Deploy to Cloud Run
  run: |
    gcloud run deploy nepalibazzar-backend \
      --image=${{ env.IMAGE_URL }} \
      --project=${{ env.PROJECT_ID }} \
      --set-secrets="GMAIL_APP_PASSWORD=gmail-app-password:latest" \
      --set-secrets="DB_PASSWORD=db-password:latest" \
      --set-secrets="JWT_SECRET=jwt-secret:latest" \
      --set-env-vars="GMAIL_FROM_EMAIL=${{ env.GMAIL_EMAIL }}"
```

## Monitoring

### Check if email service is enabled:
```bash
# In startup logs, look for:
✅ Gmail SMTP email service initialized

# If you see this instead:
⚠️  Email service disabled

# Then check that environment variables are set correctly
```

## Support

For issues with:
- **Gmail Setup:** See [GMAIL_SMTP_SETUP.md](../GMAIL_SMTP_SETUP.md)
- **Deployment:** Check Google Cloud documentation
- **Database:** Verify Cloud SQL instance is running
