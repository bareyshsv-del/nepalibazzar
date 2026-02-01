#!/bin/bash
# Firebase Setup and Deployment Script
# This script automates Firebase project creation and app integration

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

PROJECT_NAME="nepalibazzar-yorleek"
REGION="asia-south1"

echo -e "${YELLOW}=== Firebase & Google Cloud Setup ===${NC}"

# Check prerequisites
echo -e "${GREEN}>>> Checking prerequisites...${NC}"
command -v firebase &> /dev/null || { echo -e "${RED}Firebase CLI not found. Install with: npm install -g firebase-tools${NC}"; exit 1; }
command -v gcloud &> /dev/null || { echo -e "${RED}gcloud CLI not found. Please install Google Cloud SDK${NC}"; exit 1; }
command -v flutter &> /dev/null || { echo -e "${RED}Flutter not found${NC}"; exit 1; }

# Login to Firebase
echo -e "${GREEN}>>> Logging in to Firebase...${NC}"
firebase login

# Create Firebase project
echo -e "${GREEN}>>> Creating Firebase project...${NC}"
firebase projects:create $PROJECT_NAME --display-name="Nepali Bazzar Admin"

# Set project
echo -e "${GREEN}>>> Setting Firebase project...${NC}"
firebase use --add $PROJECT_NAME

# Enable Firestore
echo -e "${GREEN}>>> Enabling Firestore...${NC}"
gcloud firestore databases create --region=$REGION --type=firestore-native

# Create Firestore collections
echo -e "${GREEN}>>> Creating Firestore collections...${NC}"

# This would normally be done via Firebase Admin SDK
# For now, create via CLI if possible, or manually in console

# Initialize Firebase in Flutter app
echo -e "${GREEN}>>> Initializing Firebase in admin app...${NC}"
cd frontend/admin_app

# Install Firebase CLI plugin (flutterfire)
dart pub global activate flutterfire_cli

# Configure Firebase for Flutter
flutterfire configure \
  --project=$PROJECT_NAME \
  --platforms=web \
  --android=no \
  --ios=no \
  --macos=no \
  --windows=no \
  --linux=no

# Get dependencies
flutter pub get

cd ../..

# Build Flutter web
echo -e "${GREEN}>>> Building Flutter web...${NC}"
cd frontend/admin_app
flutter build web --release
cd ../..

# Deploy to Firebase Hosting
echo -e "${GREEN}>>> Deploying to Firebase Hosting...${NC}"
firebase deploy --only hosting

# Display deployment info
echo -e "${GREEN}=== Deployment Complete ===${NC}"
echo "Admin app: https://${PROJECT_NAME}.web.app"
echo "Firebase Console: https://console.firebase.google.com/project/$PROJECT_NAME"

echo -e "${YELLOW}Next steps:${NC}"
echo "1. Add users in Firebase Console → Authentication"
echo "2. Create Firestore collections (craftsmen, companies, categories, products)"
echo "3. Configure security rules in Firestore → Rules"
echo "4. Test CRUD operations in the app"
echo "5. Configure custom domain (optional)"
