# Pre-Deployment Checklist

Before running `bash deploy_full_stack.sh`, ensure you have all required configurations:

## 1. Google Cloud Setup ✅

- [ ] Google Cloud project created
- [ ] `gcloud` CLI installed and authenticated
  ```bash
  gcloud auth login
  gcloud config set project nepalibazzar-yorleek
  ```
- [ ] Firebase CLI installed and authenticated
  ```bash
  npm install -g firebase-tools
  firebase login
  ```
- [ ] Docker installed
  ```bash
  docker --version
  ```

## 2. Database Setup ✅

- [ ] Cloud SQL PostgreSQL instance created
- [ ] Database user created with proper permissions
- [ ] Migrations applied (or set RUN_MIGRATIONS=true)
- [ ] DATABASE_URL available, e.g.:
  ```
  postgresql://user:password@/nepalibazzar?host=/cloudsql/PROJECT:REGION:INSTANCE
  ```

### To create Cloud SQL instance:
```bash
gcloud sql instances create nepalibazzar-postgres \
  --database-version=POSTGRES_15 \
  --tier=db-f1-micro \
  --region=us-central1 \
  --enable-bin-log=true
```

## 3. Environment Variables Setup ✅

### Option A: Create .env.production file (Recommended)
```bash
cp .env.production.example .env.production
# Edit .env.production with your values
```

Required variables:
- `DATABASE_URL` - Cloud SQL connection string (REQUIRED)
- `JWT_SECRET` - Secure random key (REQUIRED)
- `GMAIL_FROM_EMAIL` - Your Gmail address (REQUIRED)
- `GMAIL_APP_PASSWORD` - Gmail app password (REQUIRED)

### Option B: Set environment variables
```bash
export DATABASE_URL="postgresql://..."
export JWT_SECRET="your-secret-key"
export GMAIL_FROM_EMAIL="admin@example.com"
export GMAIL_APP_PASSWORD="xxxx xxxx xxxx xxxx"
```

## 4. Gmail Configuration ✅

To set up email notifications:

1. Go to https://myaccount.google.com/security
2. Enable 2-Step Verification
3. Go to https://myaccount.google.com/apppasswords
4. Select "Mail" and "Windows Computer"
5. Copy the 16-character app password
6. Add to environment:
   ```bash
   GMAIL_FROM_EMAIL=your-email@gmail.com
   GMAIL_APP_PASSWORD=xxxxxxxxxxxx  # without spaces
   ```

## 5. Firebase Configuration ✅

- [ ] Firebase project linked to Google Cloud project
- [ ] `.firebaserc` configured with project ID
- [ ] `firebase.json` updated (already done in this project)

Verify:
```bash
firebase projects:list
firebase use nepalibazzar-yorleek
```

## 6. Backend Build Prerequisites ✅

The backend is already built, but for rebuilding:

- [ ] Go 1.21+ installed
  ```bash
  go version
  ```
- [ ] All Go dependencies available
  ```bash
  cd backend && go mod download
  ```

## 7. Frontend Build Prerequisites ✅

- [ ] Node.js 16+ installed
  ```bash
  node --version
  npm --version
  ```
- [ ] npm dependencies can be installed
  ```bash
  cd frontend/admin_react && npm install
  ```

## Deployment Commands

### Full automated deployment:
```bash
bash deploy_full_stack.sh
```

### Deployment with options:
```bash
# Backend only
DEPLOY_FRONTEND=false bash deploy_full_stack.sh

# Skip database operations
bash deploy_full_stack.sh --skip-migrations --skip-seed

# Custom region
REGION=us-central1 bash deploy_full_stack.sh
```

## Expected Outputs

After successful deployment:

1. **Backend URL** - Cloud Run service URL (e.g., https://nepalibazzar-yorleek-api-xxxxxxxxx.run.app)
2. **Frontend URL** - Firebase Hosting URL (https://admin-app-nepalibazzar-yorleek.web.app)
3. Both should be accessible in your browser

## Verification

### Test Backend
```bash
curl https://<backend-cloud-run-url>/health
```

### Test Frontend
```bash
# Open in browser
https://admin-app-nepalibazzar-yorleek.web.app
```

### Check Logs
```bash
# Backend logs
gcloud run logs read nepalibazzar-yorleek-api --region asia-south1 --limit 50

# Frontend deployment
firebase hosting:channel:list
```

## Troubleshooting

### Database Connection Error
- Verify `DATABASE_URL` is correct
- Check Cloud SQL instance is running
- Verify firewall allows Cloud Run ↔ Cloud SQL
- Check database user has proper permissions

### Email Not Sending
- Verify `GMAIL_FROM_EMAIL` matches the account that generated the app password
- Verify `GMAIL_APP_PASSWORD` is exactly 16 characters (no spaces)
- Build will warn if email config is missing

### CORS Errors in Frontend
- Backend CORS is auto-configured with frontend URL
- For additional origins (dev servers), manually update:
  ```bash
  CORS_ALLOWED_ORIGINS=<urls> gcloud run services update nepalibazzar-yorleek-api ...
  ```

### Build Failures
- Check Docker version: `docker --version`
- Check Node version: `node --version`
- Check Go version (for changes): `go version`
- Clear Docker cache if needed: `docker system prune`

## Security Notes

- ✅ Store JWT_SECRET securely (never hardcode)
- ✅ Use Google Cloud Secret Manager for secrets in production
- ✅ HTTPS/TLS enforced by Firebase Hosting and Cloud Run
- ✅ Database credentials in Cloud SQL Proxy
- ✅ Email credentials only in environment variables (not code)
- ✅ Don't commit `.env.production` to version control

## Support

For issues with:
- **Deployment script**: Review `DEPLOYMENT_FIREBASE_UPDATED.md`
- **Backend**: Check backend logs with `gcloud run logs read`
- **Frontend**: Check browser console and Firebase Hosting logs
- **Database**: Check Cloud SQL instance status and logs
