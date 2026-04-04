#!/bin/bash

# Seed Categories Script
TOKEN="9tvKv7JxGW7y+bR5NhCEomUe+EPnceha+Lt4r3yuUuinExdcAARUDyn19Izj1fbWCK6dM4n1b4sikr9lxtKkzQ=="
API_URL="https://nepalibazzar-backend-195484359107.asia-south1.run.app/api/v1/admin/categories"

echo "Seeding categories..."

# Fashion
curl -s -X POST \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"name":"Fashion","description":"Clothing, shoes, accessories and fashion items","is_active":true}' \
  "$API_URL"
echo "Added Fashion"

# Home & Living  
curl -s -X POST \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"name":"Home & Living","description":"Furniture, home decor, kitchen appliances","is_active":true}' \
  "$API_URL"
echo "Added Home & Living"

# Books & Media
curl -s -X POST \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"name":"Books & Media","description":"Books, magazines, movies, music","is_active":true}' \
  "$API_URL"
echo "Added Books & Media"

# Sports & Outdoors
curl -s -X POST \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"name":"Sports & Outdoors","description":"Sports equipment, outdoor gear, fitness","is_active":true}' \
  "$API_URL"
echo "Added Sports & Outdoors"

echo "Categories seeded successfully!"