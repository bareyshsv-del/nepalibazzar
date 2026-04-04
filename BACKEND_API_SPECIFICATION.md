# Nepali Bazzar - Backend API Specification v1.0
**All endpoints run on**: `https://api.nepalibazzar.com/api/v1`

---

## 📌 API Overview

### Base URL
```
Production: https://api.nepalibazzar.com/api/v1
Staging:    https://staging-api.nepalibazzar.com/api/v1
Local Dev:  http://localhost:8080/api/v1
```

### Authentication
All endpoints (except /auth/register, /auth/login, /auth/google/*) require:
```
Authorization: Bearer {JWT_TOKEN}
Content-Type: application/json
```

### Response Format
```json
{
  "success": true,
  "data": { },
  "error": null,
  "meta": { "timestamp": "2026-02-16T14:30:00Z", "request_id": "abc123" }
}
```

### Status Codes
- `200` - Success
- `201` - Created
- `400` - Bad Request (validation error)
- `401` - Unauthorized (invalid/missing token)
- `403` - Forbidden (insufficient permissions)
- `404` - Not Found
- `409` - Conflict (e.g., email already exists)
- `500` - Server Error

---

## 🔐 Authentication Endpoints

### POST /auth/register
**Description**: Create new user account

**Request**:
```json
{
  "email": "buyer@example.com",
  "password": "SecurePass123",
  "name": "John Doe",
  "role": "CONSUMER"
}
```

**Response** (201):
```json
{
  "success": true,
  "data": {
    "user_id": "550e8400-e29b-41d4-a716-446655440000",
    "email": "buyer@example.com",
    "name": "John Doe",
    "role": "CONSUMER",
    "token": "eyJhbGciOiJIUzI1NiIs...",
    "refresh_token": "eyJhbGciOiJIUzI1NiIs...",
    "created_at": "2026-02-16T14:30:00Z"
  }
}
```

**Status Codes**:
- `201` - User created successfully
- `400` - Email already exists / Invalid password
- `500` - Registration failed

---

### POST /auth/login
**Description**: Login with email/password

**Request**:
```json
{
  "email": "buyer@example.com",
  "password": "SecurePass123"
}
```

**Response** (200):
```json
{
  "success": true,
  "data": {
    "user_id": "550e8400-e29b-41d4-a716-446655440000",
    "email": "buyer@example.com",
    "name": "John Doe",
    "role": "CONSUMER",
    "token": "eyJhbGciOiJIUzI1NiIs...",
    "refresh_token": "eyJhbGciOiJIUzI1NiIs..."
  }
}
```

**Errors**:
```json
{
  "success": false,
  "error": "Invalid email or password",
  "data": null
}
```

---

### POST /auth/login/google
**Description**: Google OAuth login

**Request**:
```json
{
  "google_id_token": "eyJhbGciOiJSUzI1NiIsImtpZCI6IjJjNmZhNmY..."
}
```

**Response** (200):
```json
{
  "success": true,
  "data": {
    "user_id": "550e8400-e29b-41d4-a716-446655440000",
    "email": "user@gmail.com",
    "name": "John Google",
    "role": "CONSUMER",
    "token": "eyJhbGciOiJIUzI1NiIs...",
    "refresh_token": "eyJhbGciOiJIUzI1NiIs...",
    "is_new_user": true
  }
}
```

---

### POST /auth/refresh
**Description**: Refresh access token

**Request**:
```json
{
  "refresh_token": "eyJhbGciOiJIUzI1NiIs..."
}
```

**Response** (200):
```json
{
  "success": true,
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIs...",
    "refresh_token": "eyJhbGciOiJIUzI1NiIs..."
  }
}
```

---

### POST /auth/logout
**Description**: Logout (invalidate refresh token)

**Auth Required**: Yes

**Response** (200):
```json
{
  "success": true,
  "data": { "message": "Logged out successfully" }
}
```

---

## 👤 User Endpoints

### GET /users/me
**Description**: Get current user profile

**Auth Required**: Yes

**Response** (200):
```json
{
  "success": true,
  "data": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "email": "buyer@example.com",
    "name": "John Doe",
    "role": "CONSUMER",
    "status": "ACTIVE",
    "phone": "+1 (555) 123-4567",
    "avatar_url": "gs://nepalibazzar-products/avatars/user-123.jpg",
    "created_at": "2026-01-15T10:00:00Z",
    "updated_at": "2026-02-16T14:30:00Z"
  }
}
```

---

### PUT /users/me
**Description**: Update current user profile

**Auth Required**: Yes

**Request**:
```json
{
  "name": "John Updated",
  "phone": "+1 (555) 987-6543",
  "avatar_url": "gs://..."
}
```

**Response** (200):
```json
{
  "success": true,
  "data": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "name": "John Updated",
    "phone": "+1 (555) 987-6543",
    "updated_at": "2026-02-16T15:00:00Z"
  }
}
```

---

### POST /auth/change-password
**Description**: Change password

**Auth Required**: Yes

**Request**:
```json
{
  "old_password": "OldPass123",
  "new_password": "NewPass456"
}
```

**Response** (200):
```json
{
  "success": true,
  "data": { "message": "Password changed successfully" }
}
```

**Errors**:
- `400` - Old password incorrect
- `400` - New password too weak

---

## 🏪 Seller Endpoints

### POST /sellers/profile
**Description**: Create seller profile (convert CONSUMER to SELLER)

**Auth Required**: Yes, role must be **SELLER**

**Request**:
```json
{
  "business_name": "Himalayan Crafts Co.",
  "registration_number": "REG-12345",
  "tax_id": "TAX-98765",
  "location_country": "US",
  "location_state": "NY"
}
```

**Response** (201):
```json
{
  "success": true,
  "data": {
    "seller_id": "550e8400-e29b-41d4-a716-446655440000",
    "business_name": "Himalayan Crafts Co.",
    "verification_status": "PENDING",
    "milestone_status": {
      "milestone_1": "COMPLETED",
      "milestone_2": "PENDING",
      "milestone_3": "PENDING",
      "can_upload_products": false,
      "can_submit_bids": false
    },
    "created_at": "2026-02-16T14:30:00Z"
  }
}
```

---

### GET /sellers/me
**Description**: Get current seller profile

**Auth Required**: Yes, role must be **SELLER**

**Response** (200):
```json
{
  "success": true,
  "data": {
    "seller_id": "550e8400-e29b-41d4-a716-446655440000",
    "business_name": "Himalayan Crafts Co.",
    "email": "seller@himalayan.com",
    "registration_number": "REG-12345",
    "location_country": "US",
    "location_state": "NY",
    "stripe_connect_account_id": "acct_1234567890",
    "verification_status": "PENDING",
    "milestone_status": {
      "milestone_1_account_created_at": "2026-01-15T10:00:00Z",
      "milestone_2_profile_setup_at": "2026-01-20T15:30:00Z",
      "milestone_3_documents_uploaded_at": "2026-01-25T11:00:00Z",
      "milestone_4_product_proof_at": null,
      "milestone_5_provisional_approval_at": null,
      "milestone_6_payout_setup_at": null,
      "milestone_7_field_verification_at": null,
      "milestone_8_fully_verified_at": null
    },
    "kyc_documents": [
      {
        "id": "doc-123",
        "type": "PASSPORT",
        "uploaded_at": "2026-01-25T11:00:00Z",
        "verified_at": "2026-01-26T09:30:00Z"
      },
      {
        "id": "doc-456",
        "type": "BUSINESS_REGISTRATION",
        "uploaded_at": "2026-01-25T11:15:00Z",
        "verified_at": null
      }
    ],
    "created_at": "2026-01-15T10:00:00Z"
  }
}
```

---

### PUT /sellers/me
**Description**: Update seller profile

**Auth Required**: Yes, role must be **SELLER**

**Request**:
```json
{
  "business_name": "Updated Himalayan Crafts",
  "location_state": "CA"
}
```

**Response** (200):
```json
{
  "success": true,
  "data": {
    "seller_id": "550e8400-e29b-41d4-a716-446655440000",
    "business_name": "Updated Himalayan Crafts",
    "updated_at": "2026-02-16T15:00:00Z"
  }
}
```

---

### POST /sellers/kyc-documents
**Description**: Upload KYC document (PDF, JPG, PNG)

**Auth Required**: Yes, role must be **SELLER**

**Content-Type**: multipart/form-data

**Request Form**:
```
POST /sellers/kyc-documents
Content-Type: multipart/form-data; boundary=----WebKitFormBoundary

------WebKitFormBoundary
Content-Disposition: form-data; name="file"; filename="passport.pdf"
Content-Type: application/pdf

[binary PDF content]
------WebKitFormBoundary
Content-Disposition: form-data; name="document_type"

PASSPORT
------WebKitFormBoundary--
```

**Response** (201):
```json
{
  "success": true,
  "data": {
    "document_id": "doc-123",
    "document_type": "PASSPORT",
    "file_path": "gs://nepalibazzar-kyc/seller-123/1708089600_passport.pdf",
    "file_url": "https://storage.googleapis.com/nepalibazzar-kyc/seller-123/1708089600_passport.pdf",
    "uploaded_at": "2026-02-16T14:30:00Z",
    "verified_at": null
  }
}
```

**Status Codes**:
- `201` - Document uploaded
- `400` - Invalid file type (only PDF, JPG, PNG allowed)
- `413` - File too large (max 10MB)

---

### GET /sellers/kyc-documents
**Description**: List seller's KYC documents

**Auth Required**: Yes, role must be **SELLER**

**Response** (200):
```json
{
  "success": true,
  "data": [
    {
      "id": "doc-123",
      "type": "PASSPORT",
      "uploaded_at": "2026-01-25T11:00:00Z",
      "verified_at": "2026-01-26T09:30:00Z",
      "file_url": "https://storage.googleapis.com/nepalibazzar-kyc/..."
    },
    {
      "id": "doc-456",
      "type": "BUSINESS_REGISTRATION",
      "uploaded_at": "2026-01-25T11:15:00Z",
      "verified_at": null
    }
  ]
}
```

---

### DELETE /sellers/kyc-documents/:id
**Description**: Delete KYC document

**Auth Required**: Yes, role must be **SELLER**

**Response** (200):
```json
{
  "success": true,
  "data": { "message": "Document deleted" }
}
```

---

### POST /sellers/payment/setup
**Description**: Setup Stripe Connect account

**Auth Required**: Yes, role must be **SELLER**

**Request**:
```json
{
  "bank_account_number": "110000000",
  "routing_number": "021000021",
  "account_holder_name": "Himalayan Crafts Co.",
  "account_type": "individual"
}
```

**Response** (201):
```json
{
  "success": true,
  "data": {
    "stripe_account_id": "acct_1234567890",
    "onboarding_link": "https://connect.stripe.com/onboarding/acct_1234567890/initial",
    "status": "PENDING_SETUP"
  }
}
```

---

### GET /sellers/payment/status
**Description**: Check Stripe Connect account status

**Auth Required**: Yes, role must be **SELLER**

**Response** (200):
```json
{
  "success": true,
  "data": {
    "stripe_account_id": "acct_1234567890",
    "charges_enabled": false,
    "payouts_enabled": false,
    "requirements": [
      "individual.verification.document"
    ],
    "status": "PENDING_VERIFICATION"
  }
}
```

---

### GET /sellers/orders
**Description**: List orders requiring fulfillment

**Auth Required**: Yes, role must be **SELLER**

**Query Params**:
```
?page=1&limit=10&status=PENDING_SELLER
```

**Response** (200):
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "order_item_id": "oi-123",
        "order_id": "order-456",
        "product_id": "prod-789",
        "product_title": "Pashmina Shawl",
        "quantity": 2,
        "unit_price_usd": 150.00,
        "total_price_usd": 300.00,
        "customization_selections": {
          "color": "crimson",
          "size": "large"
        },
        "fulfillment_status": "PENDING_SELLER",
        "created_at": "2026-02-16T10:00:00Z",
        "buyer_name": "John Doe",
        "buyer_email": "buyer@example.com"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 15,
      "pages": 2
    }
  }
}
```

---

### GET /sellers/earnings
**Description**: Get seller earnings summary

**Auth Required**: Yes, role must be **SELLER**

**Response** (200):
```json
{
  "success": true,
  "data": {
    "total_earned_usd": 5000.00,
    "pending_payout_usd": 800.00,
    "available_payout_usd": 4200.00,
    "lifetime_sales_count": 42,
    "monthly_earnings": [
      {
        "month": "2026-01",
        "earnings_usd": 2500.00,
        "orders_count": 20
      },
      {
        "month": "2026-02",
        "earnings_usd": 2500.00,
        "orders_count": 22
      }
    ]
  }
}
```

---

### GET /sellers/payouts
**Description**: List seller payouts

**Auth Required**: Yes, role must be **SELLER**

**Query Params**:
```
?page=1&limit=10
```

**Response** (200):
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "payout_id": "payout-123",
        "gross_amount_usd": 500.00,
        "platform_fee_usd": 65.00,
        "net_amount_usd": 435.00,
        "status": "DELIVERED",
        "stripe_payout_id": "po_1234567890",
        "period_start_date": "2026-01-01",
        "period_end_date": "2026-01-31",
        "created_at": "2026-02-01T14:30:00Z",
        "delivered_at": "2026-02-03T09:15:00Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 5,
      "pages": 1
    }
  }
}
```

---

## 📦 Product Endpoints

### POST /sellers/products
**Description**: Create product

**Auth Required**: Yes, role must be **SELLER**

**Request**:
```json
{
  "title": "Premium Pashmina Shawl",
  "description": "Handwoven pure Pashmina from Kathmandu",
  "sku": "PASH-001",
  "category_id": "cat-789",
  "base_price_usd": 150.00,
  "quantity_in_stock": 10,
  "customization_supported": true,
  "customization_options": {
    "color": ["crimson", "blue", "gold"],
    "size": ["small", "medium", "large"]
  }
}
```

**Response** (201):
```json
{
  "success": true,
  "data": {
    "product_id": "prod-123",
    "title": "Premium Pashmina Shawl",
    "seller_id": "seller-456",
    "status": "DRAFT",
    "sku": "PASH-001",
    "base_price_usd": 150.00,
    "quantity_in_stock": 10,
    "created_at": "2026-02-16T14:30:00Z"
  }
}
```

---

### GET /sellers/products
**Description**: List seller's products

**Auth Required**: Yes, role must be **SELLER**

**Query Params**:
```
?page=1&limit=20&status=ACTIVE
```

**Response** (200):
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "product_id": "prod-123",
        "title": "Premium Pashmina Shawl",
        "sku": "PASH-001",
        "category_name": "Shawls",
        "base_price_usd": 150.00,
        "quantity_in_stock": 10,
        "image_primary": "gs://nepalibazzar-products/...",
        "status": "ACTIVE",
        "created_at": "2026-01-20T10:00:00Z"
      }
    ],
    "pagination": { "page": 1, "limit": 20, "total": 42 }
  }
}
```

---

### GET /sellers/products/:id
**Description**: Get product details (seller view)

**Auth Required**: Yes, role must be **SELLER**

**Response** (200):
```json
{
  "success": true,
  "data": {
    "product_id": "prod-123",
    "title": "Premium Pashmina Shawl",
    "description": "Handwoven pure Pashmina...",
    "sku": "PASH-001",
    "category_id": "cat-789",
    "base_price_usd": 150.00,
    "quantity_in_stock": 10,
    "reserved_quantity": 2,
    "image_primary": "gs://nepalibazzar-products/prod-123/primary.jpg",
    "images_secondary": [
      { "url": "gs://...", "alt_text": "Side view" }
    ],
    "customization_supported": true,
    "customization_options": { "color": [...], "size": [...] },
    "status": "ACTIVE",
    "sales_count": 15,
    "avg_rating": 4.8,
    "created_at": "2026-01-20T10:00:00Z"
  }
}
```

---

### PUT /sellers/products/:id
**Description**: Update product

**Auth Required**: Yes, role must be **SELLER**

**Request**:
```json
{
  "title": "Updated Title",
  "base_price_usd": 160.00,
  "quantity_in_stock": 8,
  "status": "ACTIVE"
}
```

**Response** (200):
```json
{
  "success": true,
  "data": {
    "product_id": "prod-123",
    "title": "Updated Title",
    "base_price_usd": 160.00,
    "updated_at": "2026-02-16T15:00:00Z"
  }
}
```

---

### DELETE /sellers/products/:id
**Description**: Delete/deactivate product

**Auth Required**: Yes, role must be **SELLER**

**Response** (200):
```json
{
  "success": true,
  "data": { "message": "Product deleted" }
}
```

---

### POST /sellers/products/:id/upload-image
**Description**: Upload product image

**Auth Required**: Yes, role must be **SELLER**

**Content-Type**: multipart/form-data

**Request Form**:
```
POST /sellers/products/prod-123/upload-image
Content-Type: multipart/form-data

file: [image binary data]
position: "primary" or "secondary"
```

**Response** (201):
```json
{
  "success": true,
  "data": {
    "image_id": "img-789",
    "image_url": "gs://nepalibazzar-products/prod-123/primary.jpg",
    "cdn_url": "https://cdn.nepalibazzar.com/products/prod-123/primary.jpg",
    "uploaded_at": "2026-02-16T14:30:00Z"
  }
}
```

---

### GET /products/:id
**Description**: Get public product details (buyer view)

**Auth Required**: No (public endpoint)

**Response** (200):
```json
{
  "success": true,
  "data": {
    "product_id": "prod-123",
    "title": "Premium Pashmina Shawl",
    "description": "Handwoven pure Pashmina...",
    "category_name": "Shawls",
    "category_id": "cat-789",
    "base_price_usd": 150.00,
    "image_primary": "https://cdn.nepalibazzar.com/products/prod-123/primary.jpg",
    "images_secondary": ["https://cdn...", "https://cdn..."],
    "customization_options": { "color": [...], "size": [...] },
    "seller": {
      "seller_id": "seller-456",
      "business_name": "Himalayan Crafts Co.",
      "avg_rating": 4.8,
      "review_count": 42,
      "followers_count": 150
    },
    "avg_rating": 4.8,
    "review_count": 15,
    "in_stock": true,
    "created_at": "2026-01-20T10:00:00Z"
  }
}
```

---

## 🛒 Cart Endpoints

### POST /cart/items
**Description**: Add item to cart

**Auth Required**: Yes, role can be **CONSUMER** or **SELLER** (marketplace is mutual)

**Request**:
```json
{
  "product_id": "prod-123",
  "quantity": 2,
  "customization_selections": {
    "color": "crimson",
    "size": "large"
  }
}
```

**Response** (201):
```json
{
  "success": true,
  "data": {
    "cart_item_id": "ci-123",
    "product_id": "prod-123",
    "quantity": 2,
    "unit_price_usd": 150.00,
    "subtotal_usd": 300.00,
    "cart_total_usd": 650.00
  }
}
```

---

### PUT /cart/items/:id
**Description**: Update cart item quantity

**Auth Required**: Yes

**Request**:
```json
{
  "quantity": 3
}
```

**Response** (200):
```json
{
  "success": true,
  "data": {
    "cart_item_id": "ci-123",
    "quantity": 3,
    "subtotal_usd": 450.00,
    "cart_total_usd": 750.00
  }
}
```

---

### DELETE /cart/items/:id
**Description**: Remove item from cart

**Auth Required**: Yes

**Response** (200):
```json
{
  "success": true,
  "data": { "message": "Item removed from cart" }
}
```

---

### GET /cart
**Description**: Get current cart

**Auth Required**: Yes

**Response** (200):
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "cart_item_id": "ci-123",
        "product_id": "prod-123",
        "seller_id": "seller-456",
        "product_title": "Premium Pashmina Shawl",
        "quantity": 2,
        "unit_price_usd": 150.00,
        "subtotal_usd": 300.00,
        "customization_selections": { "color": "crimson" }
      },
      {
        "cart_item_id": "ci-456",
        "product_id": "prod-789",
        "seller_id": "seller-789",
        "product_title": "Silk Dupatta",
        "quantity": 1,
        "unit_price_usd": 100.00,
        "subtotal_usd": 100.00
      }
    ],
    "totals": {
      "subtotal_usd": 400.00,
      "shipping_usd": 10.00,
      "tax_usd": 36.00,
      "platform_fee_usd": 52.00,
      "total_usd": 498.00
    },
    "sellers_count": 2,
    "items_count": 3
  }
}
```

---

## 💳 Order Endpoints

### POST /orders
**Description**: Create order (checkout)

**Auth Required**: Yes, role must be **CONSUMER**

**Request**:
```json
{
  "shipping_address_id": "addr-123",
  "coupon_code": "WELCOME10"
}
```

**Response** (201):
```json
{
  "success": true,
  "data": {
    "order_id": "order-123",
    "order_number": "NB-2026-0001",
    "status": "PENDING_PAYMENT",
    "total_usd": 498.00,
    "stripe_payment_intent_id": "pi_1234567890",
    "client_secret": "pi_1234567890_secret_abcdefgh",
    "items_count": 3,
    "sellers_count": 2
  }
}
```

**Errors**:
- `400` - Cart empty
- `400` - Inventory insufficient
- `400` - Invalid coupon
- `500` - Payment intent creation failed

---

### GET /orders/:id
**Description**: Get order details

**Auth Required**: Yes

**Response** (200):
```json
{
  "success": true,
  "data": {
    "order_id": "order-123",
    "order_number": "NB-2026-0001",
    "buyer_id": "user-123",
    "buyer_name": "John Doe",
    "status": "DELIVERED",
    "payment_status": "SUCCEEDED",
    "items": [
      {
        "order_item_id": "oi-123",
        "product_id": "prod-123",
        "seller_id": "seller-456",
        "product_title": "Premium Pashmina Shawl",
        "quantity": 2,
        "unit_price_usd": 150.00,
        "total_price_usd": 300.00,
        "fulfillment_status": "DELIVERED",
        "customization_selections": { "color": "crimson" }
      }
    ],
    "totals": {
      "subtotal_usd": 400.00,
      "shipping_usd": 10.00,
      "tax_usd": 36.00,
      "platform_fee_usd": 52.00,
      "total_usd": 498.00
    },
    "shipping_address": {
      "full_name": "John Doe",
      "street_address": "123 Main St",
      "city": "New York",
      "state_province": "NY",
      "postal_code": "10001",
      "country_code": "US"
    },
    "shipment_tracking_number": "1Z999AA10123456784",
    "shipping_carrier": "UPS",
    "created_at": "2026-01-20T10:00:00Z",
    "shipped_at": "2026-01-22T14:30:00Z",
    "delivered_at": "2026-01-25T16:45:00Z"
  }
}
```

---

### GET /orders
**Description**: List user orders

**Auth Required**: Yes, role must be **CONSUMER**

**Query Params**:
```
?page=1&limit=10&status=DELIVERED
```

**Response** (200):
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "order_id": "order-123",
        "order_number": "NB-2026-0001",
        "status": "DELIVERED",
        "total_usd": 498.00,
        "items_count": 3,
        "delivered_at": "2026-01-25T16:45:00Z",
        "created_at": "2026-01-20T10:00:00Z"
      }
    ],
    "pagination": { "page": 1, "limit": 10, "total": 5 }
  }
}
```

---

## 📝 Review Endpoints

### POST /reviews
**Description**: Create product review

**Auth Required**: Yes, role must be **CONSUMER**

**Request**:
```json
{
  "order_id": "order-123",
  "rating": 5,
  "title": "Excellent quality!",
  "content": "The shawl arrived in perfect condition and the quality is amazing!",
  "review_type": "PRODUCT_QUALITY"
}
```

**Response** (201):
```json
{
  "success": true,
  "data": {
    "review_id": "review-123",
    "product_id": "prod-123",
    "seller_id": "seller-456",
    "rating": 5,
    "status": "PUBLISHED",
    "created_at": "2026-01-25T18:00:00Z"
  }
}
```

**Status Codes**:
- `201` - Review created
- `400` - Order not delivered yet (can't review)
- `409` - Already reviewed this product

---

### GET /products/:id/reviews
**Description**: Get product reviews (public)

**Auth Required**: No

**Query Params**:
```
?page=1&limit=10&sort=NEWEST
```

**Response** (200):
```json
{
  "success": true,
  "data": {
    "product_id": "prod-123",
    "avg_rating": 4.8,
    "total_reviews": 15,
    "reviews": [
      {
        "review_id": "review-123",
        "reviewer_name": "John D.",
        "rating": 5,
        "title": "Excellent quality!",
        "content": "The shawl arrived in perfect condition...",
        "created_at": "2026-01-25T18:00:00Z",
        "helpful_count": 12
      }
    ],
    "pagination": { "page": 1, "limit": 10, "total": 15 }
  }
}
```

---

## 📦 Category Endpoints

### GET /categories
**Description**: Get category tree (public)

**Auth Required**: No

**Response** (200):
```json
{
  "success": true,
  "data": {
    "categories": [
      {
        "category_id": "cat-100",
        "name": "Shawls",
        "slug": "shawls",
        "level": 1,
        "image_url": "gs://...",
        "children": [
          {
            "category_id": "cat-101",
            "name": "Pashmina Shawls",
            "slug": "pashmina-shawls",
            "level": 2,
            "image_url": "gs://...",
            "children": [
              {
                "category_id": "cat-102",
                "name": "Pure Pashmina",
                "slug": "pure-pashmina",
                "level": 3,
                "product_count": 42
              }
            ]
          }
        ]
      }
    ]
  }
}
```

---

### GET /categories/:id/products
**Description**: Get products in category

**Auth Required**: No

**Query Params**:
```
?page=1&limit=20&sort=NEWEST&min_price=100&max_price=500
```

**Response** (200):
```json
{
  "success": true,
  "data": {
    "category_id": "cat-102",
    "category_name": "Pure Pashmina",
    "products": [
      {
        "product_id": "prod-123",
        "title": "Premium Pashmina Shawl",
        "seller_id": "seller-456",
        "base_price_usd": 150.00,
        "image_primary": "https://cdn...",
        "avg_rating": 4.8,
        "review_count": 15
      }
    ],
    "pagination": { "page": 1, "limit": 20, "total": 42 }
  }
}
```

---

## 🔍 Search Endpoint

### GET /products/search
**Description**: Search products

**Auth Required**: No

**Query Params**:
```
?q=pashmina&category_id=cat-102&min_price=100&max_price=500&sort=RELEVANCE&page=1&limit=20
```

**Response** (200):
```json
{
  "success": true,
  "data": {
    "query": "pashmina",
    "total_results": 42,
    "products": [
      {
        "product_id": "prod-123",
        "title": "Premium Pashmina Shawl",
        "description": "Handwoven pure Pashmina...",
        "base_price_usd": 150.00,
        "image_primary": "https://cdn...",
        "seller_name": "Himalayan Crafts",
        "avg_rating": 4.8,
        "review_count": 15
      }
    ],
    "pagination": { "page": 1, "limit": 20, "total": 42 }
  }
}
```

**Sort Options**: `RELEVANCE`, `PRICE_ASC`, `PRICE_DESC`, `NEWEST`, `BEST_RATED`

---

## 🏛️ Admin Endpoints

### POST /auth/admin/setup-super-admin
**Description**: (ONE-TIME) Setup super admin

**Auth Required**: No (First use only, then requires SUPER_ADMIN)

**Request**:
```json
{
  "email": "super@nepalibazzar.com",
  "password": "SecureAdminPass123"
}
```

**Response** (201):
```json
{
  "success": true,
  "data": {
    "admin_id": "admin-123",
    "email": "super@nepalibazzar.com",
    "role": "SUPER_ADMIN",
    "token": "eyJhbGciOiJIUzI1NiIs..."
  }
}
```

---

### POST /auth/admin/login
**Description**: Admin email/password login

**Auth Required**: No

**Request**:
```json
{
  "email": "admin@nepalibazzar.com",
  "password": "AdminPass123"
}
```

**Response** (200):
```json
{
  "success": true,
  "data": {
    "admin_id": "admin-123",
    "email": "admin@nepalibazzar.com",
    "role": "ADMIN",
    "token": "eyJhbGciOiJIUzI1NiIs..."
  }
}
```

---

### POST /admin/admins/invite
**Description**: Invite new admin

**Auth Required**: Yes, role must be **SUPER_ADMIN**

**Request**:
```json
{
  "email": "newadmin@nepalibazzar.com",
  "role_id": "role-admin-123"
}
```

**Response** (201):
```json
{
  "success": true,
  "data": {
    "invitation_id": "inv-123",
    "email": "newadmin@nepalibazzar.com",
    "token": "inv_token_abcdef",
    "expires_at": "2026-02-23T14:30:00Z",
    "accept_url": "https://admin.nepalibazzar.com/invitations/inv_token_abcdef"
  }
}
```

---

### GET /admin/dashboard
**Description**: Admin dashboard stats

**Auth Required**: Yes, role must be **ADMIN**

**Response** (200):
```json
{
  "success": true,
  "data": {
    "stats": {
      "total_users": 1250,
      "total_sellers": 45,
      "total_products": 3200,
      "gmv_usd": 125000.00,
      "orders_today": 23,
      "orders_this_month": 456,
      "pending_seller_approvals": 8,
      "pending_payouts_usd": 2500.00
    },
    "recent_orders": [
      {
        "order_id": "order-123",
        "order_number": "NB-2026-0001",
        "buyer_name": "John Doe",
        "total_usd": 498.00,
        "status": "DELIVERED",
        "created_at": "2026-02-16T10:00:00Z"
      }
    ],
    "top_products": [
      {
        "product_id": "prod-123",
        "title": "Premium Pashmina Shawl",
        "sales_count": 42,
        "revenue_usd": 6300.00
      }
    ]
  }
}
```

---

## Health & Monitoring

### GET /health
**Description**: Health check (no auth required)

**Response** (200):
```json
{
  "status": "ok",
  "timestamp": "2026-02-16T14:30:00Z",
  "services": {
    "database": "ok",
    "redis": "ok",
    "firebase": "ok"
  }
}
```

---

## Error Response Format

**All Error Responses**:
```json
{
  "success": false,
  "data": null,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Email already exists",
    "details": {
      "field": "email",
      "constraint": "UNIQUE"
    }
  },
  "meta": {
    "timestamp": "2026-02-16T14:30:00Z",
    "request_id": "abc123"
  }
}
```

**Common Error Codes**:
- `VALIDATION_ERROR` - Input validation failed
- `UNAUTHORIZED` - Missing or invalid authentication
- `FORBIDDEN` - Insufficient permissions
- `NOT_FOUND` - Resource not found
- `CONFLICT` - Resource conflict (e.g., duplicate email)
- `RATE_LIMITED` - Too many requests
- `INTERNAL_ERROR` - Server error

---

**Document Version**: 1.0  
**Last Updated**: February 16, 2026  
**Status**: Final for MVP

---

**Frontend Integration Checklist**:
- [ ] All endpoints tested against backend
- [ ] Error handling for each status code
- [ ] Token refresh on 401
- [ ] Rate limit handling (429)
- [ ] Offline support (cache on mobile)
- [ ] Request/response logging for debugging
