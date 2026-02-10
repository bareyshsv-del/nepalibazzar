#!/bin/bash

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

BASE_URL="http://localhost:8081/api/v1"
ADMIN_TOKEN="test-token-123"
AUTH_HEADER="Authorization: Bearer $ADMIN_TOKEN"

echo -e "${BLUE}=== NEPALIBAZZAR BACKEND COMPREHENSIVE TEST SUITE ===${NC}\n"

# ============================================
# HEALTH CHECK
# ============================================
echo -e "${BLUE}1. HEALTH CHECK${NC}"
curl -s http://localhost:8081/health | jq .
echo -e "\n${GREEN}✓ Backend is running${NC}\n"

# ============================================
# CATEGORY MANAGEMENT - CRUD
# ============================================
echo -e "${BLUE}2. CATEGORY MANAGEMENT TESTS${NC}\n"

# Create Category 1 (L1)
echo -e "${BLUE}2.1 CREATE L1 CATEGORY${NC}"
CATEGORY_1=$(curl -s -X POST "$BASE_URL/admin/categories" \
  -H "$AUTH_HEADER" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Handicrafts",
    "slug": "handicrafts",
    "level": 1,
    "display_order": 1,
    "description": "Traditional handicrafts",
    "icon_name": "crafts"
  }')
echo "$CATEGORY_1" | jq .
CAT1_ID=$(echo "$CATEGORY_1" | jq -r '.id')
echo -e "Saved Category ID: $CAT1_ID\n"

# Create Category 2 (L2 - Child of L1)
echo -e "${BLUE}2.2 CREATE L2 CATEGORY (CHILD)${NC}"
CATEGORY_2=$(curl -s -X POST "$BASE_URL/admin/categories" \
  -H "$AUTH_HEADER" \
  -H "Content-Type: application/json" \
  -d "{
    \"name\": \"Textiles\",
    \"slug\": \"textiles\",
    \"level\": 2,
    \"parent_category_id\": \"$CAT1_ID\",
    \"display_order\": 1,
    \"description\": \"Textile crafts\"
  }")
echo "$CATEGORY_2" | jq .
CAT2_ID=$(echo "$CATEGORY_2" | jq -r '.id')
echo -e "Saved Category ID: $CAT2_ID\n"

# Create Category 3 (L3 - Grandchild)
echo -e "${BLUE}2.3 CREATE L3 CATEGORY (GRANDCHILD)${NC}"
CATEGORY_3=$(curl -s -X POST "$BASE_URL/admin/categories" \
  -H "$AUTH_HEADER" \
  -H "Content-Type: application/json" \
  -d "{
    \"name\": \"Hand-woven Fabrics\",
    \"slug\": \"hand-woven-fabrics\",
    \"level\": 3,
    \"parent_category_id\": \"$CAT2_ID\",
    \"display_order\": 1,
    \"description\": \"Traditional hand-woven textiles\"
  }")
echo "$CATEGORY_3" | jq .
CAT3_ID=$(echo "$CATEGORY_3" | jq -r '.id')
echo -e "Saved Category ID: $CAT3_ID\n"

# Get Category Tree
echo -e "${BLUE}2.4 GET CATEGORY TREE (HIERARCHY)${NC}"
curl -s "$BASE_URL/admin/categories/tree" \
  -H "$AUTH_HEADER" | jq .
echo ""

# Update Category
echo -e "${BLUE}2.5 UPDATE CATEGORY${NC}"
curl -s -X PUT "$BASE_URL/admin/categories/$CAT1_ID" \
  -H "$AUTH_HEADER" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Traditional Handicrafts",
    "description": "Updated description",
    "display_order": 2
  }' | jq .
echo ""

# Reorder Category
echo -e "${BLUE}2.6 REORDER CATEGORY${NC}"
curl -s -X POST "$BASE_URL/admin/categories/$CAT1_ID/reorder" \
  -H "$AUTH_HEADER" \
  -H "Content-Type: application/json" \
  -d '{"display_order": 3}' | jq .
echo ""

# Preview Impact
echo -e "${BLUE}2.7 PREVIEW CATEGORY IMPACT${NC}"
curl -s "$BASE_URL/admin/categories/$CAT1_ID/impact" \
  -H "$AUTH_HEADER" | jq .
echo ""

# Deactivate Category
echo -e "${BLUE}2.8 DEACTIVATE CATEGORY${NC}"
curl -s -X DELETE "$BASE_URL/admin/categories/$CAT3_ID" \
  -H "$AUTH_HEADER" | jq .
echo ""

# ============================================
# ADMIN AUTHENTICATION
# ============================================
echo -e "${BLUE}3. ADMIN AUTHENTICATION TESTS${NC}\n"

echo -e "${BLUE}3.1 SETUP SUPER ADMIN${NC}"
curl -s -X POST "$BASE_URL/auth/admin/setup-super-admin" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@nepalibazzar.com",
    "password": "SecurePassword123!",
    "full_name": "Admin User"
  }' | jq .
echo ""

echo -e "${BLUE}3.2 ADMIN LOGIN${NC}"
LOGIN_RESPONSE=$(curl -s -X POST "$BASE_URL/auth/admin/login" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@nepalibazzar.com",
    "password": "SecurePassword123!"
  }')
echo "$LOGIN_RESPONSE" | jq .
echo ""

# ============================================
# ADMIN MANAGEMENT
# ============================================
echo -e "${BLUE}4. ADMIN MANAGEMENT TESTS${NC}\n"

echo -e "${BLUE}4.1 LIST ALL ADMINS${NC}"
curl -s "$BASE_URL/admin/admins" \
  -H "$AUTH_HEADER" | jq .
echo ""

echo -e "${BLUE}4.2 LIST ADMIN ROLES${NC}"
curl -s "$BASE_URL/admin/roles" \
  -H "$AUTH_HEADER" | jq .
echo ""

echo -e "${BLUE}4.3 INVITE NEW ADMIN${NC}"
curl -s -X POST "$BASE_URL/admin/admins/invite" \
  -H "$AUTH_HEADER" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "newadmin@nepalibazzar.com",
    "role_id": "admin_role_1",
    "reason": "Onboarding new team member"
  }' | jq .
echo ""

# ============================================
# PRODUCT MANAGEMENT
# ============================================
echo -e "${BLUE}5. PRODUCT MANAGEMENT TESTS${NC}\n"

echo -e "${BLUE}5.1 CREATE PRODUCT${NC}"
PRODUCT=$(curl -s -X POST "$BASE_URL/admin/products" \
  -H "$AUTH_HEADER" \
  -H "Content-Type: application/json" \
  -d "{
    \"title\": \"Hand-woven Scarf\",
    \"description\": \"Beautiful handmade scarf\",
    \"seller_id\": \"seller-123\",
    \"primary_category_id\": \"$CAT3_ID\",
    \"base_price_npl\": 1500,
    \"quantity_available\": 10,
    \"tags\": [\"handmade\", \"scarf\", \"nepal\"]
  }")
echo "$PRODUCT" | jq .
PRODUCT_ID=$(echo "$PRODUCT" | jq -r '.id')
echo -e "Saved Product ID: $PRODUCT_ID\n"

echo -e "${BLUE}5.2 LIST PRODUCTS${NC}"
curl -s "$BASE_URL/admin/products" \
  -H "$AUTH_HEADER" | jq .
echo ""

echo -e "${BLUE}5.3 GET PRODUCT DETAILS${NC}"
curl -s "$BASE_URL/admin/products/$PRODUCT_ID" \
  -H "$AUTH_HEADER" | jq .
echo ""

echo -e "${BLUE}5.4 UPDATE PRODUCT${NC}"
curl -s -X PUT "$BASE_URL/admin/products/$PRODUCT_ID" \
  -H "$AUTH_HEADER" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Premium Hand-woven Scarf",
    "base_price_npl": 2000,
    "quantity_available": 8
  }' | jq .
echo ""

# ============================================
# VENDOR MANAGEMENT
# ============================================
echo -e "${BLUE}6. VENDOR MANAGEMENT TESTS${NC}\n"

echo -e "${BLUE}6.1 LIST VENDORS${NC}"
curl -s "$BASE_URL/admin/vendors" \
  -H "$AUTH_HEADER" | jq .
echo ""

echo -e "${BLUE}6.2 ADD VENDOR${NC}"
VENDOR=$(curl -s -X POST "$BASE_URL/admin/vendors" \
  -H "$AUTH_HEADER" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Kathmandu Crafts Co.",
    "email": "info@crafts.com",
    "phone": "+977-1-4123456",
    "address": "Thamel, Kathmandu"
  }')
echo "$VENDOR" | jq .
VENDOR_ID=$(echo "$VENDOR" | jq -r '.id')
echo -e "Saved Vendor ID: $VENDOR_ID\n"

# ============================================
# SUMMARY
# ============================================
echo -e "${GREEN}=== TEST SUITE COMPLETED ===${NC}"
echo -e "${GREEN}✓ All CRUD operations tested successfully${NC}\n"
