# Quick Deployment Guide - Backend to Firebase + Frontend

## 1. Quick Backend Deployment (Cloud Run)

```bash
# Build and push Docker image to Google Container Registry
cd backend
docker build -t gcr.io/nepalibazzar-yorleek/nepalibazzar-yorleek-api:latest .
docker push gcr.io/nepalibazzar-yorleek/nepalibazzar-yorleek-api:latest

# Deploy to Cloud Run
gcloud run deploy nepalibazzar-yorleek-api \
  --image gcr.io/nepalibazzar-yorleek/nepalibazzar-yorleek-api:latest \
  --platform managed \
  --region asia-south1 \
  --allow-unauthenticated \
  --memory 512Mi \
  --cpu 1

# Note: Backend will output its URL, save it for next step
```

## 2. Quick Frontend Deployment (Firebase Hosting)

```bash
# Build React app
cd frontend/admin_react
npm install
npm run build

# Deploy to Firebase
firebase deploy --only hosting:admin-app
```

## 3. Configure CORS

```bash
# Get your backend Cloud Run URL from step 1, then run:
gcloud run services update nepalibazzar-yorleek-api \
  --region asia-south1 \
  --set-env-vars="CORS_ALLOWED_ORIGINS=https://admin-app-nepalibazzar-yorleek.web.app,http://localhost:3000,http://localhost:5173"
```

## Done!

Your deployed apps:
- **Backend**: `https://<your-cloud-run-url>`
- **Frontend**: `https://admin-app-nepalibazzar-yorleek.web.app`

---

## Alternative: Full Stack in One Command

```bash
bash deploy_full_stack.sh
```

Make sure you have `.env` files configured with required variables:
- Backend credentials (Database, Email, etc.)
- Firebase/GCP credentials

See `DEPLOYMENT_FIREBASE_UPDATED.md` for detailed guide.
