#!/bin/bash
# Deploy all three apps to Firebase Hosting

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}=== Nepali Bazzar Multi-App Deployment ===${NC}"

# Check prerequisites
command -v firebase &> /dev/null || { echo -e "${RED}Firebase CLI not found${NC}"; exit 1; }
command -v flutter &> /dev/null || { echo -e "${RED}Flutter not found${NC}"; exit 1; }

# Build Admin App
echo -e "${GREEN}>>> Building Admin App...${NC}"
cd frontend/admin_app
flutter pub get
flutter build web --release --no-wasm-dry-run
cd ../..

# Build Seller App
echo -e "${GREEN}>>> Building Seller App...${NC}"
cd frontend/seller_app
flutter pub get
flutter build web --release --no-wasm-dry-run
cd ../..

# Build Buyer App
echo -e "${GREEN}>>> Building Buyer App...${NC}"
cd frontend/buyer_app
flutter pub get
flutter build web --release --no-wasm-dry-run
cd ../..

# Deploy all apps
echo -e "${GREEN}>>> Deploying to Firebase Hosting...${NC}"
firebase deploy --project=nepalibazzar-yorleek

echo -e "${GREEN}=== Deployment Complete ===${NC}"
echo ""
echo -e "${YELLOW}Your apps are now live:${NC}"
echo "Admin: https://admin-app-nepalibazzar-yorleek.web.app"
echo "Seller: https://seller-app-nepalibazzar-yorleek.web.app"
echo "Buyer: https://buyer-app-nepalibazzar-yorleek.web.app"
echo ""
echo -e "${YELLOW}Or with custom domains:${NC}"
echo "Admin: https://admin.nepalibazzar-yorleek.com"
echo "Seller: https://seller.nepalibazzar-yorleek.com"
echo "Buyer: https://shop.nepalibazzar-yorleek.com"
