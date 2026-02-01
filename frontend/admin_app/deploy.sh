#!/bin/bash
# Firebase Deployment Script for nepalibazzar-yorleek Admin App

set -e

echo "🚀 Starting nepalibazzar-yorleek Admin App Firebase Deployment..."
echo "==========================================================="

# Step 1: Check Firebase CLI
echo "✓ Checking Firebase CLI..."
if ! command -v firebase &> /dev/null; then
    echo "❌ Firebase CLI not found. Installing..."
    npm install -g firebase-tools
fi

# Step 2: Build Flutter Web
echo "✓ Building Flutter web app..."
flutter clean
flutter pub get
flutter build web --release

# Step 3: Deploy to Firebase
echo "✓ Deploying to Firebase Hosting..."
firebase deploy --only hosting

echo ""
echo "✅ Deployment Complete!"
echo "==========================================================="
echo "Your app is now live at: https://nepalibazzar-yorleek-yorleek.web.app"
echo "==========================================================="
