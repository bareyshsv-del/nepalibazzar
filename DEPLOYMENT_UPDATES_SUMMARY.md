# Deployment Scripts Updated - Summary

## What Changed

The deployment infrastructure has been updated to reflect the new tech stack:

### Frontend Migration
- **Old**: Flutter admin app (`frontend/admin_app/build/web`)
- **New**: React admin app (`frontend/admin_react/dist`)

### Files Updated

#### 1. `deploy_full_stack.sh` - Main deployment script
- ✅ Updated `deploy_frontend()` function to build React app instead of Flutter
- ✅ Changed build process: `flutter build web` → `npm run build`
- ✅ Updated directory paths: `frontend/admin_app` → `frontend/admin_react`
- ✅ Changed output folder: `build/web` → `dist`
- ✅ Updated API configuration to use environment variables (VITE_API_BASE_URL)
- ✅ Updated CORS configuration to include localhost:5173 (Vite dev server)
- ✅ Enhanced backend environment variables for logging and production settings

#### 2. `firebase.json` - Firebase hosting configuration
- ✅ Updated `admin-app` target to point to React dist folder
- ✅ Enhanced caching headers for assets (.js, .css files cache for 1 year)
- ✅ Kept rewrites for React Router SPA

#### 3. `.firebaserc` - Firebase project configuration
- ✅ Verified project targets are properly configured

## Backend (No Changes Needed)
- Docker build continues to work as-is
- Cloud Run deployment is compatible
- All environment variables are properly documented

## Frontend Build Integration
The deployment now:
1. Installs npm dependencies
2. Exports VITE environment variables
3. Builds production React bundle
4. Deploys dist folder to Firebase Hosting

## Environment Configuration

### For Production Deployment

#### Backend (.env or Cloud Run variables)
```
ENVIRONMENT=production
PORT=8080
PROJECT_ID=nepalibazzar-yorleek
REGION=asia-south1
LOG_LEVEL=info
LOG_FORMAT=json
GMAIL_FROM_EMAIL=<admin-email>
GMAIL_APP_PASSWORD=<16-char-app-password>
ADMIN_APP_URL=https://admin-app-nepalibazzar-yorleek.web.app
CORS_ALLOWED_ORIGINS=https://admin-app-nepalibazzar-yorleek.web.app,http://localhost:3000,http://localhost:5173
JWT_SECRET=<your-secret>
DATABASE_URL=<cloud-sql-connection>
```

#### Frontend (React - auto-configured during build)
```
VITE_API_BASE_URL=<backend-cloud-run-url>/api/v1
```

## Deployment Verification

After deployment, verify:

1. **Backend is running**
   ```bash
   curl https://<backend-cloud-run-url>/health
   ```

2. **Frontend is reachable**
   ```
   https://admin-app-nepalibazzar-yorleek.web.app
   ```

3. **Frontend can reach backend**
   - Open admin app in browser
   - Check Network tab in DevTools
   - Verify API calls to backend are succeeding

## Usage

### Full automated deployment:
```bash
bash deploy_full_stack.sh
```

### Deploy only components:
```bash
# Backend only
bash deploy_full_stack.sh --skip-frontend

# Frontend only  
bash deploy_full_stack.sh --skip-backend

# Skip building (use existing dist)
bash deploy_full_stack.sh --skip-build
```

## Troubleshooting

**Frontend build fails** → Check Node.js version: `node --version` (should be 16+)

**CORS errors** → Verify `CORS_ALLOWED_ORIGINS` includes the frontend URL

**API not responding** → Check backend Cloud Run logs: `gcloud run logs read nepalibazzar-yorleek-api`

## Next Steps

1. Store sensitive values in Google Cloud Secret Manager
2. Set up Cloud Build for CI/CD automation
3. Configure custom domain names
4. Enable monitoring and alerting
5. Set up database backups

See `DEPLOYMENT_FIREBASE_UPDATED.md` for comprehensive deployment guide.
