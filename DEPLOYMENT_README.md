# Deployment Guide - Nepali Bazzar

This guide covers deploying the full Nepali Bazzar application stack to Firebase and Google Cloud Platform.

## Prerequisites

1. **Google Cloud SDK**
   ```bash
   # Install gcloud CLI
   curl https://sdk.cloud.google.com | bash
   exec -l $SHELL
   gcloud init
   ```

2. **Firebase CLI**
   ```bash
   npm install -g firebase-tools
   firebase login
   ```

3. **Flutter SDK**
   ```bash
   # Install Flutter (follow official guide)
   flutter doctor
   ```

4. **Docker**
   ```bash
   # Install Docker Desktop or Docker Engine
   docker --version
   ```

## Quick Deployment

### Full Stack Deployment (Recommended)

Deploy everything with a single command:

```bash
# Make scripts executable
chmod +x deploy_full_stack.sh
chmod +x seed_database.sh

# Deploy everything
./deploy_full_stack.sh
```

### Custom Deployment Options

```bash
# Deploy only backend
./deploy_full_stack.sh --skip-frontend --skip-migrations

# Deploy only frontend  
./deploy_full_stack.sh --skip-backend --skip-migrations --skip-seed

# Skip database seeding
./deploy_full_stack.sh --skip-seed

# Use different project
./deploy_full_stack.sh --project my-project-id --region us-central1
```

## Step-by-Step Deployment

### 1. Setup Google Cloud Project

```bash
# Create new project (optional)
gcloud projects create nepalibazzar-yorleek --name="Nepali Bazzar"

# Set project
gcloud config set project nepalibazzar-yorleek
firebase use nepalibazzar-yorleek
```

### 2. Enable Required APIs

```bash
# Enable required Google Cloud APIs
gcloud services enable cloudbuild.googleapis.com
gcloud services enable run.googleapis.com
gcloud services enable containerregistry.googleapis.com
gcloud services enable firestore.googleapis.com
```

### 3. Deploy Backend

```bash
cd backend

# Build and push Docker image
docker build -t gcr.io/nepalibazzar-yorleek/nepalibazzar-yorleek-api:latest .
docker push gcr.io/nepalibazzar-yorleek/nepalibazzar-yorleek-api:latest

# Deploy to Cloud Run
gcloud run deploy nepalibazzar-yorleek-api \
  --image gcr.io/nepalibazzar-yorleek/nepalibazzar-yorleek-api:latest \
  --platform managed \
  --region asia-south1 \
  --allow-unauthenticated \
  --memory 512Mi
```

### 4. Setup Database

```bash
# Enable Firestore
gcloud firestore databases create --region=asia-south1

# Deploy security rules
firebase deploy --only firestore:rules

# Seed database
./seed_database.sh --api-url https://your-backend-url.run.app/api/v1
```

### 5. Deploy Frontend

```bash
cd frontend/admin_app

# Build Flutter web app
flutter pub get
flutter build web --release

# Deploy to Firebase Hosting
firebase deploy --only hosting:admin-app
```

## Environment Configuration

### Backend Environment Variables

Create `.env` file in `/backend`:

```env
# Server Configuration
PORT=8080
ENVIRONMENT=production
PROJECT_ID=nepalibazzar-yorleek
REGION=asia-south1

# Database
DATABASE_URL=your-database-url

# CORS
CORS_ALLOWED_ORIGINS=https://your-frontend-url.web.app

# Security
JWT_SECRET=your-jwt-secret
```

### Frontend API Configuration

Update `/frontend/admin_app/lib/config/api_config.dart`:

```dart
static const String baseUrl = 'https://your-backend-url.run.app/api/v1';
```

## Monitoring and Maintenance

### View Logs

```bash
# Backend logs (Cloud Run)
gcloud logs read --service=nepalibazzar-yorleek-api --region=asia-south1

# Frontend logs (Firebase)
firebase functions:log
```

### Update Deployment

```bash
# Redeploy with latest changes
git pull
./deploy_full_stack.sh
```

### Rollback

```bash
# Rollback backend to previous version
gcloud run services update-traffic nepalibazzar-yorleek-api \
  --to-revisions=REVISION_NAME=100 \
  --region=asia-south1
```

## Troubleshooting

### Common Issues

1. **Authentication Errors**
   ```bash
   gcloud auth login
   firebase login
   ```

2. **Permission Denied**
   ```bash
   # Grant necessary roles
   gcloud projects add-iam-policy-binding PROJECT_ID \
     --member="user:your-email@gmail.com" \
     --role="roles/editor"
   ```

3. **Docker Build Fails**
   ```bash
   # Configure Docker for gcloud
   gcloud auth configure-docker
   ```

4. **Flutter Build Fails**
   ```bash
   # Clean and rebuild
   flutter clean
   flutter pub get
   flutter build web --release
   ```

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `PROJECT_ID` | Google Cloud Project ID | `nepalibazzar-yorleek` |
| `REGION` | Deployment region | `asia-south1` |
| `DEPLOY_BACKEND` | Deploy backend | `true` |
| `DEPLOY_FRONTEND` | Deploy frontend | `true` |
| `RUN_MIGRATIONS` | Run database migrations | `true` |
| `SEED_DATABASE` | Seed database | `true` |

## Security Considerations

1. **Firestore Security Rules**: Review and customize `firestore.rules`
2. **CORS Configuration**: Limit allowed origins in production
3. **API Authentication**: Ensure proper JWT token validation
4. **Environment Variables**: Use Secret Manager for sensitive data

## Performance Optimization

1. **Cloud Run**: Adjust memory and CPU based on usage
2. **Frontend Caching**: Configure CDN and browser caching
3. **Database Indexing**: Review Firestore indexes for queries
4. **Image Optimization**: Use Cloud Storage for static assets

## Support

For deployment issues:
1. Check logs in Google Cloud Console
2. Review Firebase Console for frontend issues
3. Verify environment configuration
4. Test API endpoints manually

---

**Next Steps After Deployment:**
1. Test all functionality
2. Set up monitoring and alerts
3. Configure custom domains
4. Set up CI/CD pipeline
5. Review security settings