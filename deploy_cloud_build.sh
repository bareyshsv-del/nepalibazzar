#!/bin/bash
# Cloud Build Deployment (No Local Docker Required)
# This version uses Google Cloud Build to build the Docker image

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

PROJECT_ID="${PROJECT_ID:-nepalibazzar-yorleek}"
REGION="${REGION:-asia-south1}"
BACKEND_SERVICE="nepalibazzar-yorleek-api"

echo -e "${BLUE}🚀 Nepali Bazzar Cloud Build Deployment${NC}"
echo "Project ID: $PROJECT_ID"
echo "Region: $REGION"
echo ""

# Check prerequisites (Docker not required)
echo -e "${GREEN}>>> Checking prerequisites...${NC}"
command -v gcloud >/dev/null 2>&1 || { echo "ERROR: gcloud CLI required"; exit 1; }
command -v firebase >/dev/null 2>&1 || { echo "ERROR: firebase CLI required"; exit 1; }
command -v flutter >/dev/null 2>&1 || { echo "ERROR: flutter required"; exit 1; }

echo "    All prerequisites met ✓"

# Set project context
echo -e "${GREEN}>>> Setting project context...${NC}"
gcloud config set project $PROJECT_ID
firebase use $PROJECT_ID

# Enable required APIs
echo -e "${GREEN}>>> Enabling required APIs...${NC}"
gcloud services enable cloudbuild.googleapis.com
gcloud services enable run.googleapis.com
gcloud services enable containerregistry.googleapis.com

# Deploy backend using Cloud Build
echo -e "${GREEN}>>> Building and deploying backend with Cloud Build...${NC}"
cd backend

# Submit to Cloud Build (no local Docker required)
echo "    Submitting to Cloud Build..."
gcloud builds submit \
    --tag gcr.io/$PROJECT_ID/$BACKEND_SERVICE:latest \
    --timeout=20m .

echo "    Deploying to Cloud Run..."
gcloud run deploy $BACKEND_SERVICE \
    --image gcr.io/$PROJECT_ID/$BACKEND_SERVICE:latest \
    --platform managed \
    --region $REGION \
    --allow-unauthenticated \
    --memory 512Mi \
    --cpu 1 \
    --timeout 300 \
    --max-instances 10 \
    --set-env-vars="ENVIRONMENT=production,PORT=8080,PROJECT_ID=$PROJECT_ID,REGION=$REGION" \
    --quiet

# Get backend URL
BACKEND_URL=$(gcloud run services describe $BACKEND_SERVICE --platform managed --region $REGION --format 'value(status.url)')
echo "    Backend deployed to: $BACKEND_URL"

cd ..

# Setup database
echo -e "${GREEN}>>> Setting up database...${NC}"
gcloud firestore databases create --region=$REGION --quiet || echo "Firestore may already exist"
firebase deploy --only firestore:rules --project $PROJECT_ID

# Deploy frontend
echo -e "${GREEN}>>> Building and deploying frontend...${NC}"
cd frontend/admin_app

flutter pub get
flutter build web --release

cd ../..

firebase deploy --only hosting:admin-app --project $PROJECT_ID

FRONTEND_URL="https://admin-app-$PROJECT_ID.web.app"
echo "    Frontend deployed to: $FRONTEND_URL"

# Configure CORS
echo -e "${GREEN}>>> Configuring CORS...${NC}"
gcloud run services update $BACKEND_SERVICE \
    --platform managed \
    --region $REGION \
    --set-env-vars="CORS_ALLOWED_ORIGINS=$FRONTEND_URL,http://localhost:3000" \
    --quiet

# Summary
echo ""
echo -e "${GREEN}>>> Deployment Summary${NC}"
echo "Backend URL: $BACKEND_URL"
echo "Frontend URL: $FRONTEND_URL"
echo "API Health: $BACKEND_URL/health"
echo ""
echo "Next steps:"
echo "1. Run: ./seed_database.sh --api-url $BACKEND_URL/api/v1"
echo "2. Visit: $FRONTEND_URL"
echo ""
echo -e "${GREEN}🎉 Deployment completed successfully!${NC}"