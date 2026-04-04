# Database Seeding Script for Nepali Bazzar
# This script populates the database with initial data

#!/bin/bash

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Configuration
API_BASE_URL="${API_BASE_URL:-http://localhost:8081/api/v1}"
ADMIN_EMAIL="${ADMIN_EMAIL:-admin@nepalibazzar.com}"
ADMIN_PASSWORD="${ADMIN_PASSWORD:-AdminPassword123!}"
ADMIN_NAME="${ADMIN_NAME:-Super Admin}"

print_step() {
    echo -e "${GREEN}>>> $1${NC}"
}

print_substep() {
    echo -e "    → $1"
}

print_error() {
    echo -e "${RED}ERROR: $1${NC}"
    exit 1
}

print_warning() {
    echo -e "${YELLOW}WARNING: $1${NC}"
}

# Function to create super admin
create_super_admin() {
    print_step "Creating super admin account..."
    
    response=$(curl -s -w "%{http_code}" -X POST "$API_BASE_URL/auth/admin/setup-super-admin" \
        -H "Content-Type: application/json" \
        -d "{
            \"email\": \"$ADMIN_EMAIL\",
            \"password\": \"$ADMIN_PASSWORD\", 
            \"fullName\": \"$ADMIN_NAME\"
        }" -o /tmp/admin_response.json)
    
    http_code="${response: -3}"
    
    if [ "$http_code" = "201" ] || [ "$http_code" = "200" ]; then
        print_substep "Super admin created successfully ✓"
        cat /tmp/admin_response.json | grep -o '"token":"[^"]*"' | cut -d'"' -f4 > /tmp/admin_token.txt
    elif [ "$http_code" = "400" ]; then
        print_warning "Super admin may already exist"
        # Try to login instead
        login_admin
    else
        print_error "Failed to create super admin. HTTP Code: $http_code"
    fi
}

# Function to login admin and get token
login_admin() {
    print_step "Logging in admin..."
    
    response=$(curl -s -w "%{http_code}" -X POST "$API_BASE_URL/auth/admin/login" \
        -H "Content-Type: application/json" \
        -d "{
            \"email\": \"$ADMIN_EMAIL\",
            \"password\": \"$ADMIN_PASSWORD\"
        }" -o /tmp/login_response.json)
    
    http_code="${response: -3}"
    
    if [ "$http_code" = "200" ]; then
        print_substep "Admin login successful ✓"
        cat /tmp/login_response.json | grep -o '"token":"[^"]*"' | cut -d'"' -f4 > /tmp/admin_token.txt
    else
        print_error "Failed to login admin. HTTP Code: $http_code"
    fi
}

# Function to get auth token
get_auth_token() {
    if [ -f /tmp/admin_token.txt ]; then
        cat /tmp/admin_token.txt
    else
        print_error "No auth token found. Admin creation/login may have failed."
    fi
}

# Function to seed categories
seed_categories() {
    print_step "Seeding categories..."
    
    if [ ! -f "seeds/categories_seed.json" ]; then
        print_warning "No categories seed file found, creating basic categories..."
        
        # Create basic categories JSON
        cat > seeds/categories_seed.json << 'EOF'
[
  {
    "name": "Electronics",
    "description": "Electronic devices and accessories",
    "slug": "electronics",
    "parent_id": null,
    "is_active": true,
    "display_order": 1
  },
  {
    "name": "Clothing",
    "description": "Fashion and apparel",
    "slug": "clothing", 
    "parent_id": null,
    "is_active": true,
    "display_order": 2
  },
  {
    "name": "Home & Garden",
    "description": "Home improvement and gardening",
    "slug": "home-garden",
    "parent_id": null,
    "is_active": true,
    "display_order": 3
  },
  {
    "name": "Books & Media",
    "description": "Books, movies, and media",
    "slug": "books-media",
    "parent_id": null,
    "is_active": true,
    "display_order": 4
  },
  {
    "name": "Sports & Outdoors",
    "description": "Sports equipment and outdoor gear",
    "slug": "sports-outdoors", 
    "parent_id": null,
    "is_active": true,
    "display_order": 5
  }
]
EOF
    fi
    
    TOKEN=$(get_auth_token)
    
    # Read and process categories
    while IFS= read -r category; do
        if [ -n "$category" ] && [ "$category" != "[]" ]; then
            response=$(curl -s -w "%{http_code}" -X POST "$API_BASE_URL/admin/categories" \
                -H "Content-Type: application/json" \
                -H "Authorization: Bearer $TOKEN" \
                -d "$category" -o /tmp/category_response.json)
            
            http_code="${response: -3}"
            
            if [ "$http_code" = "201" ] || [ "$http_code" = "200" ]; then
                name=$(echo "$category" | grep -o '"name":"[^"]*"' | cut -d'"' -f4)
                print_substep "Created category: $name ✓"
            else
                print_warning "Failed to create category. HTTP Code: $http_code"
            fi
        fi
    done < <(cat seeds/categories_seed.json | jq -c '.[]' 2>/dev/null || echo '[]')
}

# Function to seed vendors
seed_vendors() {
    print_step "Seeding vendors..."
    
    if [ ! -f "seeds/vendors_seed.json" ]; then
        print_warning "No vendors seed file found, creating sample vendors..."
        
        cat > seeds/vendors_seed.json << 'EOF'
[
  {
    "name": "Tech Solutions Nepal",
    "email": "contact@techsolutions.np",
    "phone": "+977-1-4444444",
    "address": "Kathmandu, Nepal",
    "description": "Leading electronics retailer in Nepal",
    "status": "active"
  },
  {
    "name": "Fashion Hub",
    "email": "info@fashionhub.np", 
    "phone": "+977-1-5555555",
    "address": "Pokhara, Nepal",
    "description": "Premium clothing and fashion accessories",
    "status": "active"
  },
  {
    "name": "Home Essentials",
    "email": "sales@homeessentials.np",
    "phone": "+977-1-6666666", 
    "address": "Lalitpur, Nepal",
    "description": "Home improvement and gardening supplies",
    "status": "active"
  }
]
EOF
    fi
    
    TOKEN=$(get_auth_token)
    
    # Note: This would require a vendors API endpoint in your backend
    print_substep "Vendor seeding prepared (requires vendors API endpoint)"
}

# Function to seed products
seed_products() {
    print_step "Seeding products..."
    
    if [ ! -f "seeds/products_seed.json" ]; then
        print_warning "No products seed file found, creating sample products..."
        
        cat > seeds/products_seed.json << 'EOF'
[
  {
    "name": "Smartphone XYZ",
    "description": "Latest smartphone with advanced features",
    "price": 35000,
    "category": "Electronics",
    "sku": "PHONE-001",
    "stock_quantity": 50,
    "is_active": true
  },
  {
    "name": "Cotton T-Shirt",
    "description": "Comfortable cotton t-shirt",
    "price": 800,
    "category": "Clothing",
    "sku": "SHIRT-001", 
    "stock_quantity": 100,
    "is_active": true
  },
  {
    "name": "Garden Tools Set",
    "description": "Complete set of gardening tools",
    "price": 2500,
    "category": "Home & Garden",
    "sku": "GARDEN-001",
    "stock_quantity": 25,
    "is_active": true
  }
]
EOF
    fi
    
    TOKEN=$(get_auth_token)
    
    # Process products
    while IFS= read -r product; do
        if [ -n "$product" ] && [ "$product" != "[]" ]; then
            response=$(curl -s -w "%{http_code}" -X POST "$API_BASE_URL/admin/products" \
                -H "Content-Type: application/json" \
                -H "Authorization: Bearer $TOKEN" \
                -d "$product" -o /tmp/product_response.json)
            
            http_code="${response: -3}"
            
            if [ "$http_code" = "201" ] || [ "$http_code" = "200" ]; then
                name=$(echo "$product" | grep -o '"name":"[^"]*"' | cut -d'"' -f4)
                print_substep "Created product: $name ✓"
            else
                print_warning "Failed to create product. HTTP Code: $http_code"
            fi
        fi
    done < <(cat seeds/products_seed.json | jq -c '.[]' 2>/dev/null || echo '[]')
}

# Main execution
main() {
    echo "=== Database Seeding ==="
    echo "API Base URL: $API_BASE_URL"
    echo ""
    
    # Change to backend directory
    cd backend 2>/dev/null || print_error "Backend directory not found"
    
    # Create seeds directory if it doesn't exist
    mkdir -p seeds
    
    # Check if API is accessible
    if ! curl -s "$API_BASE_URL/health" >/dev/null; then
        print_error "Backend API is not accessible at $API_BASE_URL"
    fi
    
    print_substep "Backend API is accessible ✓"
    
    # Seed data
    create_super_admin
    seed_categories
    seed_vendors
    seed_products
    
    # Cleanup
    rm -f /tmp/admin_response.json /tmp/login_response.json /tmp/category_response.json /tmp/product_response.json /tmp/admin_token.txt
    
    print_step "Database seeding completed! 🌱"
    echo ""
    echo "Admin Account:"
    echo "Email: $ADMIN_EMAIL"
    echo "Password: $ADMIN_PASSWORD"
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --api-url)
            API_BASE_URL="$2"
            shift 2
            ;;
        --admin-email)
            ADMIN_EMAIL="$2"
            shift 2
            ;;
        --admin-password)
            ADMIN_PASSWORD="$2"
            shift 2
            ;;
        --admin-name)
            ADMIN_NAME="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [options]"
            echo ""
            echo "Options:"
            echo "  --api-url URL           Backend API URL"
            echo "  --admin-email EMAIL     Admin email"
            echo "  --admin-password PASS   Admin password"
            echo "  --admin-name NAME       Admin full name"
            echo "  -h, --help              Show this help"
            exit 0
            ;;
        *)
            print_error "Unknown option: $1"
            ;;
    esac
done

main "$@"