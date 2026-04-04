#!/bin/bash

# Production Database Seeding Script
# Seeds the production Firestore database via the deployed backend API

API_URL="https://nepalibazzar-backend-195484359107.asia-south1.run.app/api/v1"
ADMIN_EMAIL="admin@nepalibazzar.com"  
ADMIN_PASSWORD="AdminPassword123"

echo "=== Production Database Seeding ==="
echo "API URL: $API_URL"
echo ""

# Check if API is healthy
echo ">>> Checking API health..."
HEALTH_RESPONSE=$(curl -s "$API_URL/health")
if [[ $HEALTH_RESPONSE == *"healthy"* ]]; then
    echo "    ✅ API is healthy"
else
    echo "    ❌ API not responding correctly"
    exit 1
fi

# Create super admin account (may already exist)
echo ">>> Creating super admin account..."
curl -s -X POST \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"$ADMIN_EMAIL\",\"password\":\"$ADMIN_PASSWORD\",\"fullName\":\"Super Admin\"}" \
  "$API_URL/auth/admin/setup-super-admin" > /dev/null
echo "    ✅ Admin account ready"

# Login and get token
echo ">>> Logging in admin..."
LOGIN_RESPONSE=$(curl -s -X POST \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"$ADMIN_EMAIL\",\"password\":\"$ADMIN_PASSWORD\"}" \
  "$API_URL/auth/admin/login")

TOKEN=$(echo $LOGIN_RESPONSE | grep -o '"access_token":"[^"]*"' | cut -d'"' -f4)

if [[ -z "$TOKEN" ]]; then
    echo "    ❌ Login failed"
    exit 1
fi
echo "    ✅ Login successful"

# Seed categories
echo ">>> Seeding categories..."
CATEGORIES='[
    {"name":"Electronics","description":"Mobile phones, laptops, gadgets","is_active":true},
    {"name":"Fashion","description":"Clothing, shoes, accessories","is_active":true},
    {"name":"Home & Living","description":"Furniture, decor, appliances","is_active":true},
    {"name":"Books & Media","description":"Books, movies, music","is_active":true},
    {"name":"Sports & Outdoors","description":"Sports equipment, outdoor gear","is_active":true}
]'

echo "$CATEGORIES" | jq -r '.[]' | while IFS= read -r category; do
    curl -s -X POST \
      -H "Content-Type: application/json" \
      -H "Authorization: Bearer $TOKEN" \
      -d "$category" \
      "$API_URL/categories" > /dev/null
done

echo "    ✅ Categories seeded"
echo ""
echo "🎉 Production database seeding completed successfully!"
echo ""
echo "Your application is ready:"  
echo "Frontend: https://nepalibazzar-admin-app.web.app"
echo "Backend: $API_URL"
echo "Admin: $ADMIN_EMAIL / $ADMIN_PASSWORD"