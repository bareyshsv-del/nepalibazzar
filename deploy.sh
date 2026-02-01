#!/bin/bash
# Nepali Bazzar - Production Deployment Script
# This script automates the deployment to Google Cloud Platform

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
PROJECT_ID="${PROJECT_ID:-nepalibazzar-yorleek-prod}"
REGION="${REGION:-asia-south1}"
ENVIRONMENT="${ENVIRONMENT:-production}"

echo -e "${YELLOW}=== Nepali Bazzar Production Deployment ===${NC}"
echo "Project ID: $PROJECT_ID"
echo "Region: $REGION"
echo "Environment: $ENVIRONMENT"
echo ""

# Function to print colored messages
print_step() {
    echo -e "${GREEN}>>> $1${NC}"
}

print_error() {
    echo -e "${RED}ERROR: $1${NC}"
}

# Check prerequisites
print_step "Checking prerequisites..."
command -v gcloud &> /dev/null || { print_error "gcloud not found. Please install Google Cloud SDK."; exit 1; }
command -v docker &> /dev/null || { print_error "docker not found. Please install Docker."; exit 1; }

# Set GCP project
print_step "Setting GCP project to $PROJECT_ID..."
gcloud config set project $PROJECT_ID

# Build backend
print_step "Building backend Docker image..."
docker build -t gcr.io/$PROJECT_ID/nepalibazzar-yorleek-api:latest backend/

# Push to Container Registry
print_step "Pushing image to Google Container Registry..."
docker push gcr.io/$PROJECT_ID/nepalibazzar-yorleek-api:latest

# Deploy to Cloud Run
print_step "Deploying to Cloud Run..."
gcloud run deploy nepalibazzar-yorleek-api \
  --image=gcr.io/$PROJECT_ID/nepalibazzar-yorleek-api:latest \
  --region=$REGION \
  --memory=512Mi \
  --cpu=1 \
  --timeout=60 \
  --max-instances=10 \
  --allow-unauthenticated \
  --set-env-vars="PORT=8080,ENVIRONMENT=$ENVIRONMENT" \
  --set-secrets="DATABASE_URL=database-url:latest,JWT_SECRET=jwt-secret:latest" \
  --platform=managed

# Get API URL
print_step "Retrieving API URL..."
API_URL=$(gcloud run services describe nepalibazzar-yorleek-api \
  --region=$REGION \
  --format='value(status.url)')

echo -e "${GREEN}✓ Backend deployed successfully!${NC}"
echo "API URL: $API_URL"

# Build Flutter web
print_step "Building Flutter web app..."
cd frontend/admin_app
flutter pub get
flutter build web --release

# Upload to Cloud Storage
print_step "Uploading frontend to Cloud Storage..."
gsutil -m cp -r build/web/* gs://$PROJECT_ID-admin-app/

cd ../..

# Clear Cloud CDN cache
print_step "Clearing Cloud CDN cache..."
gsutil -m acl ch -u AllUsers:O gs://$PROJECT_ID-admin-app/ || true

echo -e "${GREEN}✓ Frontend deployed successfully!${NC}"

# Print deployment summary
echo ""
echo -e "${GREEN}=== Deployment Complete ===${NC}"
echo "Backend API: $API_URL"
echo "Admin App: https://admin.nepalibazzar-yorleek.com"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Verify API health: curl $API_URL/health"
echo "2. Check Cloud Run logs: gcloud run services logs read nepalibazzar-yorleek-api --region=$REGION"
echo "3. Verify admin app loads: https://admin.nepalibazzar-yorleek.com"
echo "4. Check Cloud Storage: gsutil ls gs://$PROJECT_ID-admin-app/"
