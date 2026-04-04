#!/bin/bash

# Simple Backend Deployment for Nepali Bazzar
# This script focuses on just the essentials

set -e

PROJECT_ID="nepalibazzar-yorleek"
REGION="asia-south1" 
SERVICE_NAME="nepalibazzar-backend"

echo "🚀 Simple Backend Deployment"
echo "Project: $PROJECT_ID" 
echo "Region: $REGION"
echo ""

# Check if we're already authenticated
echo ">>> Checking authentication..."
if firebase projects:list > /dev/null 2>&1; then
    echo "    Firebase authenticated ✓"
else
    echo "    ERROR: Firebase not authenticated"
    exit 1
fi

# Enable required APIs using Firebase CLI
echo ">>> Enabling required APIs..." 
gcloud services enable cloudbuild.googleapis.com --project=$PROJECT_ID || echo "    API already enabled or permission issue"
gcloud services enable run.googleapis.com --project=$PROJECT_ID || echo "    API already enabled or permission issue"
gcloud services enable artifactregistry.googleapis.com --project=$PROJECT_ID || echo "    API already enabled or permission issue"

# Submit build to Google Cloud Build
echo ">>> Building backend with Cloud Build..."
cd backend
gcloud builds submit --tag gcr.io/$PROJECT_ID/$SERVICE_NAME --project=$PROJECT_ID || {
    echo "    Cloud Build failed. Trying alternative approach..."
    echo "    Please check Google Cloud Console for project permissions"
    exit 1
}

# Deploy to Cloud Run  
echo ">>> Deploying to Cloud Run..."
gcloud run deploy $SERVICE_NAME \
    --image gcr.io/$PROJECT_ID/$SERVICE_NAME \
    --platform managed \
    --region $REGION \
    --allow-unauthenticated \
    --project=$PROJECT_ID \
    --set-env-vars PROJECT_ID=$PROJECT_ID,REGION=$REGION || {
    echo "    Cloud Run deployment failed"
    echo "    The backend container is built but deployment needs manual setup"
    exit 1
}

echo ""
echo "🎉 Backend deployment completed!"
echo "Check Cloud Run service at: https://console.cloud.google.com/run"