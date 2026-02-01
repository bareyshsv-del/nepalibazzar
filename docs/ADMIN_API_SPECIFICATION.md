# Admin API Endpoints - Multi-Vendor Marketplace

**Base URL**: `https://api.nepalibazzar-yorleek.com/v1/admin`
**Authentication**: Bearer token (JWT) with ADMIN role
**Response Format**: JSON

---

## Product Management Endpoints

### POST /admin/products
Creates a new product (NB-owned).

**Authentication**: Admin only (PRODUCT_MANAGER, SUPER_ADMIN)

**Request Body**:
```json
{
  "title": "Handwoven Pashmina Shawl",
  "description": "Premium handwoven pashmina with traditional patterns",
  "sku": "NB-PASH-001",
  "base_price_npl": 5000,
  "primary_category_id": "uuid",
  "secondary_category_id": "uuid (optional)",
  "quantity_available": 10,
  "is_limited_edition": false,
  "tags": ["handmade", "wool", "traditional"],
  "customization_options": [
    {
      "name": "Color",
      "type": "SELECT",
      "allowed_values": ["Red", "Blue", "Natural"]
    }
  ],
  "status": "DRAFT|ACTIVE"
}
```

**Response** (201):
```json
{
  "id": "uuid",
  "title": "Handwoven Pashmina Shawl",
  "seller_id": "nb-brand-user-uuid",
  "ownership_type": "NB_OWNED",
  "admin_created_by": "admin-user-uuid",
  "admin_created_at": "2026-01-27T10:00:00Z",
  "status": "DRAFT",
  "created_at": "2026-01-27T10:00:00Z"
}
```

---

### GET /admin/products
Lists all products with filters and pagination.

**Authentication**: Admin only

**Query Parameters**:
```
page: 1 (1-indexed page number)
limit: 20 (10-100 items per page)
ownership_type: NB_OWNED|NB_REPRESENTED|SELLER_OWNED|ALL (default: ALL)
seller_id: uuid (optional, filter by specific seller)
category_id: uuid (optional)
status: DRAFT|ACTIVE|ARCHIVED|FLAGGED
search: string (full-text search in title/description)
sort: newest|popular|price_asc|price_desc (default: newest)
```

**Response** (200):
```json
{
  "total": 250,
  "page": 1,
  "limit": 20,
  "products": [
    {
      "id": "uuid",
      "title": "Handwoven Pashmina Shawl",
      "seller_id": "uuid",
      "seller_name": "Nepal Bazzar|Seller Name",
      "ownership_type": "NB_OWNED|NB_REPRESENTED|SELLER_OWNED",
      "admin_created_by": "uuid",
      "base_price_npl": 5000,
      "status": "DRAFT|ACTIVE",
      "quantity_available": 10,
      "view_count": 150,
      "order_count": 5,
      "created_at": "2026-01-27T10:00:00Z",
      "updated_at": "2026-01-27T10:00:00Z"
    }
  ]
}
```

---

### GET /admin/products/{product_id}
Gets detailed product information.

**Authentication**: Admin only

**Response** (200):
```json
{
  "id": "uuid",
  "title": "Handwoven Pashmina Shawl",
  "description": "Premium handwoven pashmina...",
  "seller_id": "uuid",
  "seller_name": "Nepal Bazzar",
  "seller_verified": true,
  "ownership_type": "NB_OWNED|NB_REPRESENTED|SELLER_OWNED",
  "sku": "NB-PASH-001",
  "base_price_npl": 5000,
  "primary_category_id": "uuid",
  "secondary_category_id": "uuid",
  "tags": ["handmade", "wool"],
  "quantity_available": 10,
  "is_limited_edition": false,
  "status": "DRAFT|ACTIVE|ARCHIVED|FLAGGED",
  "is_featured": false,
  "media": [
    {
      "id": "uuid",
      "type": "photo",
      "url": "https://...",
      "order": 1,
      "caption": "Product angle view"
    }
  ],
  "customization_options": [
    {
      "name": "Color",
      "type": "SELECT",
      "allowed_values": ["Red", "Blue"]
    }
  ],
  "admin_created_by": "uuid (if NB_OWNED/NB_REPRESENTED)",
  "admin_created_at": "2026-01-27T10:00:00Z",
  "admin_notes": "Premium collection item",
  "view_count": 150,
  "like_count": 25,
  "order_count": 5,
  "rating": 4.8,
  "review_count": 12,
  "created_at": "2026-01-27T10:00:00Z",
  "updated_at": "2026-01-27T10:00:00Z"
}
```

---

### PATCH /admin/products/{product_id}
Updates product details.

**Authentication**: Admin only

**Request Body**: (any subset of fields)
```json
{
  "title": "Updated Title",
  "description": "Updated description",
  "base_price_npl": 5500,
  "quantity_available": 15,
  "status": "ACTIVE|DRAFT|ARCHIVED|FLAGGED",
  "is_featured": true,
  "admin_notes": "Updated notes"
}
```

**Response** (200): Updated product object

---

### DELETE /admin/products/{product_id}
Deletes a product (NB-owned or if admin has permission).

**Authentication**: Admin only

**Response** (204): No content

---

### POST /admin/products/{product_id}/media
Uploads product media (photo/video).

**Authentication**: Admin only

**Request Body**: multipart/form-data
```
media_type: photo|video
file: (binary file)
order: 1
caption: "Product description"
```

**Response** (201):
```json
{
  "id": "uuid",
  "media_type": "photo",
  "url": "https://cloud-storage.../product.jpg",
  "order": 1,
  "caption": "Product description"
}
```

---

### DELETE /admin/products/{product_id}/media/{media_id}
Deletes product media.

**Authentication**: Admin only

**Response** (204): No content

---

## Vendor Management Endpoints

### GET /admin/vendors
Lists all vendor partnerships.

**Authentication**: Admin only (VENDOR_MANAGER, SUPER_ADMIN)

**Query Parameters**:
```
page: 1
limit: 20
partnership_status: ACTIVE|PAUSED|TERMINATED|ALL
search: string (search by seller name/email)
sort: newest|alphabetical
```

**Response** (200):
```json
{
  "total": 25,
  "page": 1,
  "limit": 20,
  "vendors": [
    {
      "id": "partnership-uuid",
      "seller_id": "seller-uuid",
      "seller_name": "Traditional Crafts Nepal",
      "seller_email": "seller@example.com",
      "seller_verified": true,
      "partnership_status": "ACTIVE|PAUSED|TERMINATED",
      "commission_percentage": 15.00,
      "payment_frequency": "MONTHLY",
      "agreement_date": "2026-01-01T10:00:00Z",
      "total_products": 45,
      "ytd_sales_npl": 125000.00,
      "ytd_commission_npl": 18750.00,
      "admin_can_create_products": false,
      "admin_can_edit_products": true,
      "admin_can_delete_products": false,
      "admin_can_manage_prices": false,
      "created_at": "2026-01-01T10:00:00Z"
    }
  ]
}
```

---

### GET /admin/vendors/{seller_id}
Gets vendor partnership details.

**Authentication**: Admin only

**Response** (200):
```json
{
  "id": "partnership-uuid",
  "seller_id": "seller-uuid",
  "seller_profile": {
    "seller_id": "uuid",
    "business_name": "Traditional Crafts Nepal",
    "business_type": "INDIVIDUAL",
    "business_registration_number": "BRN12345",
    "business_region": "Kathmandu",
    "phone_number": "+977-1234567890",
    "onboarding_status": "FULLY_VERIFIED",
    "rating": 4.8,
    "verified_badge_enabled": true,
    "total_earnings_npl": 125000.00,
    "user_email": "seller@example.com"
  },
  "partnership": {
    "partnership_status": "ACTIVE|PAUSED|TERMINATED",
    "agreement_date": "2026-01-01T10:00:00Z",
    "commission_percentage": 15.00,
    "payment_frequency": "MONTHLY",
    "partnership_notes": "Premium seller - high-quality textiles",
    "admin_can_create_products": false,
    "admin_can_edit_products": true,
    "admin_can_delete_products": false,
    "admin_can_manage_prices": false
  },
  "metrics": {
    "total_products": 45,
    "active_products": 42,
    "ytd_sales_npl": 125000.00,
    "ytd_commission_npl": 18750.00,
    "total_orders": 320,
    "average_rating": 4.8,
    "total_reviews": 145,
    "last_order_date": "2026-01-25T15:30:00Z"
  }
}
```

---

### POST /admin/vendors
Creates a new vendor partnership.

**Authentication**: Admin only

**Request Body**:
```json
{
  "seller_id": "existing-seller-uuid",
  "commission_percentage": 15.00,
  "payment_frequency": "MONTHLY",
  "admin_can_create_products": false,
  "admin_can_edit_products": true,
  "admin_can_delete_products": false,
  "admin_can_manage_prices": false,
  "partnership_notes": "Partnership notes here"
}
```

**Response** (201):
```json
{
  "id": "partnership-uuid",
  "seller_id": "seller-uuid",
  "partnership_status": "ACTIVE",
  "commission_percentage": 15.00,
  "payment_frequency": "MONTHLY",
  "created_at": "2026-01-27T10:00:00Z"
}
```

---

### PATCH /admin/vendors/{seller_id}
Updates vendor partnership.

**Authentication**: Admin only

**Request Body**:
```json
{
  "partnership_status": "ACTIVE|PAUSED|TERMINATED",
  "commission_percentage": 15.00,
  "payment_frequency": "MONTHLY",
  "admin_can_create_products": false,
  "admin_can_edit_products": true,
  "admin_can_delete_products": false,
  "admin_can_manage_prices": false,
  "partnership_notes": "Updated notes"
}
```

**Response** (200): Updated partnership object

---

### DELETE /admin/vendors/{seller_id}
Terminates vendor partnership.

**Authentication**: Admin only

**Response** (204): No content

---

### GET /admin/vendors/{seller_id}/products
Lists all products for a specific vendor.

**Authentication**: Admin only

**Query Parameters**:
```
page: 1
limit: 20
status: ACTIVE|DRAFT|ARCHIVED|ALL
search: string
sort: newest|popular
```

**Response** (200):
```json
{
  "total": 45,
  "page": 1,
  "limit": 20,
  "seller_name": "Traditional Crafts Nepal",
  "products": [
    {
      "id": "uuid",
      "title": "Handwoven Pashmina Shawl",
      "base_price_npl": 5000,
      "quantity_available": 10,
      "status": "ACTIVE",
      "created_at": "2026-01-20T10:00:00Z",
      "order_count": 5,
      "rating": 4.8
    }
  ]
}
```

---

### GET /admin/vendors/{seller_id}/sales
Gets sales metrics for vendor.

**Authentication**: Admin only

**Query Parameters**:
```
period: month|quarter|year
year: 2026
month: 1-12 (if period=month)
quarter: 1-4 (if period=quarter)
```

**Response** (200):
```json
{
  "seller_id": "seller-uuid",
  "seller_name": "Traditional Crafts Nepal",
  "period": "2026-01",
  "total_sales_npl": 15000.00,
  "total_orders": 12,
  "commission_rate": 15.00,
  "commission_amount_npl": 2250.00,
  "vendor_payout_npl": 12750.00,
  "average_order_value": 1250.00,
  "top_products": [
    {
      "product_id": "uuid",
      "title": "Pashmina Shawl",
      "sales_npl": 5000.00,
      "units_sold": 1
    }
  ]
}
```

---

### GET /admin/vendors/{seller_id}/analytics
Gets vendor dashboard analytics.

**Authentication**: Admin only

**Response** (200):
```json
{
  "seller_id": "seller-uuid",
  "seller_name": "Traditional Crafts Nepal",
  "overview": {
    "total_products": 45,
    "active_products": 42,
    "total_views": 5420,
    "total_likes": 340,
    "average_rating": 4.8,
    "total_orders": 320,
    "total_sales_npl": 125000.00
  },
  "recent_orders": [
    {
      "order_id": "uuid",
      "order_number": "ORD-2026-001",
      "amount_npl": 5000.00,
      "status": "DELIVERED",
      "created_at": "2026-01-25T15:30:00Z"
    }
  ],
  "sales_by_month": [
    {
      "month": "2026-01",
      "sales_npl": 15000.00,
      "orders": 12
    }
  ],
  "top_products": [
    {
      "product_id": "uuid",
      "title": "Pashmina Shawl",
      "sales_npl": 5000.00,
      "units_sold": 1,
      "rating": 4.9
    }
  ]
}
```

---

## Commission Management Endpoints

### GET /admin/commissions
Lists commission records.

**Authentication**: Admin only

**Query Parameters**:
```
page: 1
limit: 20
seller_id: uuid (optional)
period: 2026-01 (YYYY-MM format)
status: PENDING|CONFIRMED|PAID_OUT|FAILED
```

**Response** (200):
```json
{
  "total": 150,
  "page": 1,
  "limit": 20,
  "commissions": [
    {
      "id": "uuid",
      "seller_id": "uuid",
      "seller_name": "Traditional Crafts Nepal",
      "period": "2026-01",
      "total_sales_npl": 15000.00,
      "commission_rate": 15.00,
      "commission_amount_npl": 2250.00,
      "status": "CONFIRMED",
      "payout_date": "2026-02-05T10:00:00Z",
      "orders_count": 12
    }
  ]
}
```

---

### POST /admin/commissions/calculate
Calculates commissions for a period.

**Authentication**: Admin only

**Request Body**:
```json
{
  "period": "2026-01",
  "seller_id": "uuid (optional - if omitted, calculates for all sellers)",
  "recalculate": false
}
```

**Response** (200):
```json
{
  "period": "2026-01",
  "sellers_processed": 15,
  "total_commission_npl": 35000.00,
  "commissions_created": 15,
  "status": "COMPLETED",
  "created_at": "2026-01-27T10:00:00Z"
}
```

---

### POST /admin/commissions/{seller_id}/payout
Processes payout for seller.

**Authentication**: Admin only

**Request Body**:
```json
{
  "period": "2026-01",
  "amount_npl": 2250.00
}
```

**Response** (200):
```json
{
  "id": "uuid",
  "seller_id": "seller-uuid",
  "period": "2026-01",
  "amount_npl": 2250.00,
  "status": "PAID_OUT",
  "payout_date": "2026-02-05T10:00:00Z"
}
```

---

## Error Responses

All endpoints follow standard error format:

```json
{
  "error": {
    "code": "ERROR_CODE",
    "message": "Human readable error message",
    "details": {
      "field": ["validation error message"]
    }
  }
}
```

Common error codes:
- `UNAUTHORIZED`: User not authenticated or doesn't have admin role
- `FORBIDDEN`: Admin role exists but doesn't have permission for this action
- `NOT_FOUND`: Resource doesn't exist
- `VALIDATION_ERROR`: Request body validation failed
- `CONFLICT`: Duplicate resource or invalid state change
- `INTERNAL_ERROR`: Server error

---

## Role-Based Access Control

### SUPER_ADMIN
- Can perform all admin operations
- Can create/edit/delete products (NB-owned)
- Can manage all vendors
- Can manage commissions and payouts
- Can manage other admin users

### PRODUCT_MANAGER
- Can create NB-owned products
- Can edit all products (NB, NB_REPRESENTED, SELLER_OWNED)
- Can upload/manage media
- Can view vendor information
- Cannot manage vendors or commissions

### VENDOR_MANAGER
- Can create/edit vendor partnerships
- Can manage vendor permissions and commission rates
- Can view vendor products (read-only unless partnership allows)
- Can view commission data
- Cannot create products

### SUPPORT_ADMIN
- Read-only access to all data
- Can view orders, disputes, commission records
- Cannot make changes to any data

---

## Rate Limiting

Admin API endpoints are rate-limited to prevent abuse:
- 100 requests per minute per admin user
- Burst limit: 500 requests per minute

Rate limit headers:
```
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 95
X-RateLimit-Reset: 1643270400
```
