# Nepali Bazzar - REST API Specification

**Base URL**: `https://api.nepalibazzar-yorleek.com/v1`
**Authentication**: Bearer token (JWT)
**Response Format**: JSON

---

## Authentication Endpoints

### POST /auth/register
Registers a new user (consumer, seller, or admin).

**Request Body**:
```json
{
  "email": "user@example.com",
  "password": "securepassword",
  "role": "CONSUMER|SELLER|ADMIN",
  "phone_number": "+977-1234567890",
  "preferred_language": "en"
}
```

**Response** (201):
```json
{
  "user_id": "uuid",
  "email": "user@example.com",
  "role": "CONSUMER",
  "access_token": "jwt_token",
  "refresh_token": "refresh_token",
  "expires_in": 3600
}
```

---

### POST /auth/login
Authenticates user and returns JWT.

**Request Body**:
```json
{
  "email": "user@example.com",
  "password": "securepassword"
}
```

**Response** (200):
```json
{
  "user_id": "uuid",
  "role": "CONSUMER",
  "access_token": "jwt_token",
  "refresh_token": "refresh_token",
  "expires_in": 3600
}
```

---

### POST /auth/refresh
Refreshes expired access token.

**Request Body**:
```json
{
  "refresh_token": "refresh_token"
}
```

**Response** (200):
```json
{
  "access_token": "new_jwt_token",
  "expires_in": 3600
}
```

---

### POST /auth/oauth/google
Initiates Google OAuth flow.

**Request Body**:
```json
{
  "id_token": "google_id_token",
  "role": "CONSUMER|SELLER"
}
```

**Response** (200):
```json
{
  "user_id": "uuid",
  "role": "CONSUMER",
  "access_token": "jwt_token",
  "refresh_token": "refresh_token"
}
```

---

## Seller Onboarding Endpoints

### GET /sellers/onboarding/status
Gets seller's current onboarding milestone and unlocked features.

**Headers**: `Authorization: Bearer {token}`

**Response** (200):
```json
{
  "seller_id": "uuid",
  "current_milestone": 3,
  "onboarding_status": "IN_PROGRESS",
  "milestones": [
    {
      "milestone_number": 1,
      "title": "Account Creation",
      "description": "Create your Nepali Bazzar account",
      "status": "COMPLETED",
      "completed_at": "2026-01-15T10:00:00Z",
      "unlocked_features": ["profile_setup"]
    },
    {
      "milestone_number": 2,
      "title": "Seller Profile Setup",
      "description": "Complete your business profile",
      "status": "IN_PROGRESS",
      "unlocked_features": ["product_upload"]
    },
    {
      "milestone_number": 3,
      "title": "Identity & Business Document Upload",
      "description": "Submit verification documents",
      "status": "NOT_STARTED",
      "requirements": ["identity_proof", "business_registration"],
      "unlocked_features": ["view_custom_requests"]
    }
  ],
  "progress_percentage": 25
}
```

---

### POST /sellers/profile
Creates/updates seller profile (Milestone 2).

**Headers**: `Authorization: Bearer {token}`

**Request Body**:
```json
{
  "business_name": "Traditional Crafts Nepal",
  "business_registration_number": "BRN12345",
  "business_region": "Kathmandu",
  "business_type": "INDIVIDUAL|PARTNERSHIP|REGISTERED_COMPANY",
  "contact_person_name": "Hari Bahadur",
  "profile_photo_url": "https://...",
  "phone_number": "+977-1234567890"
}
```

**Response** (200):
```json
{
  "seller_id": "uuid",
  "profile_completed": true,
  "next_milestone": 3
}
```

---

### POST /sellers/documents/upload
Uploads identity, business, or product proof documents (Milestone 3-4).

**Headers**: `Authorization: Bearer {token}`, `Content-Type: multipart/form-data`

**Request Body**:
```
document_type: IDENTITY_PROOF|BUSINESS_REGISTRATION|PRODUCT_PHOTO
file: (binary file)
document_label: (optional description)
```

**Response** (201):
```json
{
  "document_id": "uuid",
  "document_type": "IDENTITY_PROOF",
  "status": "SUBMITTED",
  "storage_url": "https://cloud-storage.../document.pdf",
  "submitted_at": "2026-01-15T10:00:00Z"
}
```

---

### POST /sellers/payout-account
Completes payout setup (Milestone 6).

**Headers**: `Authorization: Bearer {token}`

**Request Body**:
```json
{
  "account_holder_name": "Hari Bahadur Tamang",
  "account_number": "9876543210",
  "bank_name": "Nepal Bank Limited",
  "bank_code": "NEPAL01",
  "branch_name": "Kathmandu Branch"
}
```

**Response** (200):
```json
{
  "payout_account_id": "uuid",
  "is_verified": false,
  "verification_method": "DOCUMENT_VERIFICATION",
  "next_milestone": 7
}
```

---

### GET /sellers/{seller_id}/profile
Gets curated seller provenance profile (public facing).

**Response** (200):
```json
{
  "seller_id": "uuid",
  "business_name": "Traditional Crafts Nepal",
  "location": "Kathmandu, Nepal",
  "hero_image_url": "https://...",
  "verification_status": "VERIFIED",
  "verification_badges": [
    {
      "type": "ARTISAN_VERIFIED",
      "label": "Artisan Verified",
      "icon_url": "https://..."
    }
  ],
  "sections": {
    "origin_history": {
      "title": "Origin & History",
      "content": "Founded in 2010...",
      "is_locked": false
    },
    "craft_materials": {
      "title": "Craft & Materials",
      "content": "We use traditional...",
      "is_locked": true
    },
    "philosophy": {
      "title": "Philosophy & Principles",
      "content": "Our mission is to...",
      "is_locked": false
    },
    "people": {
      "title": "People Behind the Work",
      "content": "Meet our team...",
      "is_locked": false
    }
  },
  "gallery": [
    {
      "photo_url": "https://...",
      "caption": "Master craftsman at work",
      "verified": true
    }
  ]
}
```

---

## Product Endpoints (Seller)

### GET /products
Browses all products (with pagination, filters, search).

**Query Parameters**:
- `page`: 1-indexed page number
- `limit`: 10-100 items per page
- `category`: filter by category UUID
- `search`: full-text search
- `min_price`: minimum price in NPL
- `max_price`: maximum price in NPL
- `sort`: "newest", "popular", "price_asc", "price_desc"

**Response** (200):
```json
{
  "total": 1250,
  "page": 1,
  "limit": 20,
  "products": [
    {
      "id": "uuid",
      "title": "Handwoven Pashmina Shawl",
      "seller_id": "uuid",
      "seller_name": "Traditional Crafts Nepal",
      "seller_verified": true,
      "thumbnail_url": "https://...",
      "base_price_npl": 5000,
      "currency": "NPL",
      "rating": 4.8,
      "review_count": 42,
      "is_limited_edition": false,
      "availability": "in_stock"
    }
  ]
}
```

---

### GET /products/{product_id}
Gets product details with seller profile.

**Response** (200):
```json
{
  "id": "uuid",
  "title": "Handwoven Pashmina Shawl",
  "description": "Premium handwoven pashmina...",
  "seller_id": "uuid",
  "seller_profile": {
    "seller_id": "uuid",
    "business_name": "Traditional Crafts Nepal",
    "location": "Kathmandu",
    "verification_status": "VERIFIED",
    "rating": 4.8
  },
  "seller_curated_profile_url": "/sellers/{seller_id}/profile",
  "base_price_npl": 5000,
  "currency": "NPL",
  "tags": ["handmade", "wool", "traditional"],
  "media": [
    {
      "type": "photo",
      "url": "https://...",
      "order": 1,
      "caption": "Full product view"
    },
    {
      "type": "video",
      "url": "https://youtube.com/...",
      "order": 2,
      "caption": "Artisan at work"
    }
  ],
  "quantity_available": 3,
  "is_limited_edition": false,
  "customization_options": [
    {
      "name": "Color",
      "type": "SELECT",
      "allowed_values": ["Red", "Blue", "Natural"]
    }
  ],
  "rating": 4.8,
  "review_count": 42,
  "view_count": 1200,
  "created_at": "2025-12-01T10:00:00Z"
}
```

---

### POST /sellers/products
Creates a new product (seller only).

**Headers**: `Authorization: Bearer {token}`

**Request Body**:
```json
{
  "title": "Handwoven Pashmina Shawl",
  "description": "Premium handwoven pashmina with traditional patterns",
  "sku": "PASH-001",
  "base_price_npl": 5000,
  "primary_category_id": "uuid",
  "quantity_available": 3,
  "is_limited_edition": true,
  "tags": ["handmade", "wool", "traditional"],
  "customization_options": [
    {
      "name": "Color",
      "type": "SELECT",
      "allowed_values": ["Red", "Blue", "Natural"]
    }
  ]
}
```

**Response** (201):
```json
{
  "id": "uuid",
  "title": "Handwoven Pashmina Shawl",
  "status": "DRAFT",
  "seller_id": "uuid",
  "created_at": "2026-01-15T10:00:00Z"
}
```

---

### POST /sellers/products/{product_id}/media/upload
Uploads product photos/videos.

**Headers**: `Authorization: Bearer {token}`, `Content-Type: multipart/form-data`

**Request Body**:
```
media_type: photo|video
file: (binary file)
order: 1
caption: "Product at angle"
```

**Response** (201):
```json
{
  "media_id": "uuid",
  "media_type": "photo",
  "url": "https://cloud-storage.../product.jpg",
  "order": 1
}
```

---

### PATCH /sellers/products/{product_id}
Updates product details (seller only).

**Headers**: `Authorization: Bearer {token}`

**Request Body**: (any of the POST body fields)

**Response** (200): Updated product object

---

## Custom Request (Reverse Bidding) Endpoints

### GET /custom-requests
Lists custom requests for current buyer or sellers (pagination, filters).

**Headers**: `Authorization: Bearer {token}`

**Query Parameters**:
- `page`: 1-indexed
- `limit`: 10-100
- `status`: OPEN|IN_REVIEW|AWARDED|COMPLETED
- `my_requests`: true (for buyer to see only own requests)
- `eligible_for_bidding`: true (for sellers to see requests they can bid on)
- `sort`: "newest", "deadline_soon"

**Response** (200):
```json
{
  "total": 45,
  "page": 1,
  "limit": 20,
  "requests": [
    {
      "id": "uuid",
      "title": "Custom Nepali Thangka Painting",
      "description": "Looking for a traditional Thangka...",
      "buyer_id": "uuid",
      "budget_min_npl": 15000,
      "budget_max_npl": 25000,
      "bid_submission_deadline": "2026-02-15T23:59:59Z",
      "delivery_timeline_days": 30,
      "status": "OPEN",
      "visibility": "PUBLIC",
      "bid_count": 3,
      "created_at": "2026-01-15T10:00:00Z"
    }
  ]
}
```

---

### GET /custom-requests/{request_id}
Gets custom request details with reference materials.

**Response** (200):
```json
{
  "id": "uuid",
  "title": "Custom Nepali Thangka Painting",
  "description": "Looking for a traditional Thangka...",
  "buyer": {
    "user_id": "uuid",
    "email": "buyer@example.com"
  },
  "budget_min_npl": 15000,
  "budget_max_npl": 25000,
  "request_type": "ONE_OFF_CUSTOM",
  "visibility": "PUBLIC",
  "reference_images": [
    {
      "url": "https://...",
      "caption": "Example Thangka style"
    }
  ],
  "attachments": [
    {
      "filename": "specs.pdf",
      "url": "https://..."
    }
  ],
  "bid_submission_deadline": "2026-02-15T23:59:59Z",
  "delivery_timeline_days": 30,
  "status": "OPEN",
  "bid_count": 3,
  "created_at": "2026-01-15T10:00:00Z"
}
```

---

### POST /custom-requests
Creates a new custom request (buyer only).

**Headers**: `Authorization: Bearer {token}`

**Request Body**:
```json
{
  "title": "Custom Nepali Thangka Painting",
  "description": "Looking for a traditional Thangka painting with specific dimensions and colors",
  "budget_min_npl": 15000,
  "budget_max_npl": 25000,
  "request_type": "ONE_OFF_CUSTOM",
  "visibility": "PUBLIC",
  "bid_submission_deadline": "2026-02-15T23:59:59Z",
  "delivery_timeline_days": 30,
  "delivery_date": "2026-03-20",
  "requires_down_payment": false
}
```

**Response** (201):
```json
{
  "id": "uuid",
  "title": "Custom Nepali Thangka Painting",
  "status": "OPEN",
  "buyer_id": "uuid",
  "created_at": "2026-01-15T10:00:00Z"
}
```

---

### POST /custom-requests/{request_id}/media/upload
Uploads reference images/attachments to custom request.

**Headers**: `Authorization: Bearer {token}`, `Content-Type: multipart/form-data`

**Request Body**:
```
media_type: image|document
file: (binary)
caption: "Reference design"
```

**Response** (201): Media object with URL

---

### POST /custom-requests/{request_id}/submit-bid
Submits a sealed bid on a custom request (seller only).

**Headers**: `Authorization: Bearer {token}`

**Request Body**:
```json
{
  "bid_amount_npl": 18000,
  "currency": "NPL",
  "proposal_summary": "I can create a traditional Thangka with your specifications",
  "proposal_details": "Using mineral pigments and traditional techniques...",
  "timeline_days": 28,
  "delivery_date_estimate": "2026-03-18",
  "customization_approach": "I will incorporate your color preferences...",
  "materials_to_use": "Mineral pigments, cotton canvas, traditional glue",
  "bid_expiry": "2026-02-15T23:59:59Z"
}
```

**Response** (201):
```json
{
  "bid_id": "uuid",
  "custom_request_id": "uuid",
  "seller_id": "uuid",
  "bid_amount_npl": 18000,
  "status": "SUBMITTED",
  "is_sealed": true,
  "created_at": "2026-01-15T10:00:00Z"
}
```

---

### GET /custom-requests/{request_id}/my-bid
Gets seller's own bid on a custom request (sealed, cannot see others).

**Headers**: `Authorization: Bearer {token}`

**Response** (200):
```json
{
  "bid_id": "uuid",
  "custom_request_id": "uuid",
  "bid_amount_npl": 18000,
  "proposal_summary": "I can create a traditional Thangka...",
  "timeline_days": 28,
  "status": "SUBMITTED",
  "is_sealed": true,
  "bid_expiry": "2026-02-15T23:59:59Z",
  "created_at": "2026-01-15T10:00:00Z"
}
```

---

### GET /custom-requests/{request_id}/bids
Lists all bids on a custom request (buyer only, shows only when reviewing).

**Headers**: `Authorization: Bearer {token}`
**Only accessible if buyer_id matches user_id**

**Response** (200):
```json
{
  "bids": [
    {
      "bid_id": "uuid",
      "seller_id": "uuid",
      "seller_name": "Traditional Crafts Nepal",
      "bid_amount_npl": 18000,
      "proposal_summary": "I can create a traditional Thangka...",
      "timeline_days": 28,
      "status": "SUBMITTED",
      "created_at": "2026-01-15T10:00:00Z"
    }
  ]
}
```

---

### POST /custom-requests/{request_id}/accept-bid/{bid_id}
Accepts a bid, creates order and escrow (buyer only).

**Headers**: `Authorization: Bearer {token}`

**Request Body**:
```json
{
  "accept_message": "Excellent proposal! Looking forward to working with you."
}
```

**Response** (201):
```json
{
  "order_id": "uuid",
  "order_number": "NB-2026-00123",
  "custom_request_id": "uuid",
  "winning_bid_id": "uuid",
  "buyer_id": "uuid",
  "seller_id": "uuid",
  "title": "Custom Nepali Thangka Painting",
  "total_npl": 18000,
  "status": "PENDING_PAYMENT",
  "escrow_id": "uuid",
  "created_at": "2026-01-15T10:00:00Z",
  "next_step": "Complete payment"
}
```

---

## Order & Payment Endpoints

### POST /orders/direct-purchase
Creates an order for direct product purchase (buyer only).

**Headers**: `Authorization: Bearer {token}`

**Request Body**:
```json
{
  "product_id": "uuid",
  "quantity": 1,
  "customization_values": {
    "color": "Red"
  },
  "shipping_address": {
    "full_name": "John Doe",
    "address_line1": "123 Main St",
    "address_line2": "Apt 4",
    "city": "Kathmandu",
    "state": "Bagmati",
    "postal_code": "44600",
    "country": "Nepal",
    "phone_number": "+977-1234567890"
  },
  "buyer_notes": "Please ship carefully"
}
```

**Response** (201):
```json
{
  "order_id": "uuid",
  "order_number": "NB-2026-00124",
  "buyer_id": "uuid",
  "seller_id": "uuid",
  "title": "Handwoven Pashmina Shawl",
  "subtotal_npl": 5000,
  "platform_fee_npl": 250,
  "total_npl": 5250,
  "status": "PENDING_PAYMENT",
  "escrow_id": "uuid",
  "created_at": "2026-01-15T10:00:00Z",
  "payment_url": "https://payment.nepalibazzar-yorleek.com/..."
}
```

---

### GET /orders/{order_id}
Gets order details (buyer or seller).

**Headers**: `Authorization: Bearer {token}`

**Response** (200):
```json
{
  "id": "uuid",
  "order_number": "NB-2026-00124",
  "buyer": {
    "user_id": "uuid",
    "email": "buyer@example.com"
  },
  "seller": {
    "seller_id": "uuid",
    "business_name": "Traditional Crafts Nepal"
  },
  "title": "Handwoven Pashmina Shawl",
  "description": "...",
  "subtotal_npl": 5000,
  "platform_fee_npl": 250,
  "total_npl": 5250,
  "status": "PAYMENT_CONFIRMED",
  "source_type": "DIRECT_PURCHASE",
  "order_date": "2026-01-15T10:00:00Z",
  "payment_confirmed_at": "2026-01-15T10:15:00Z",
  "shipped_at": null,
  "delivery_date": "2026-01-25",
  "shipping_address": {...},
  "tracking_number": null,
  "escrow_status": "HELD"
}
```

---

### GET /orders
Lists orders for current user (buyer or seller).

**Headers**: `Authorization: Bearer {token}`

**Query Parameters**:
- `page`: 1-indexed
- `limit`: 10-100
- `status`: PENDING_PAYMENT|PAYMENT_CONFIRMED|PREPARING|SHIPPED|DELIVERED|CANCELLED
- `my_purchases`: true (for buyer to see own purchases)
- `my_sales`: true (for seller to see own sales)
- `sort`: "newest", "delivery_soon"

**Response** (200): Paginated list of orders

---

### POST /orders/{order_id}/payment
Initiates payment for an order.

**Headers**: `Authorization: Bearer {token}`

**Request Body**:
```json
{
  "payment_method": "CREDIT_CARD|BANK_TRANSFER",
  "amount_npl": 5250,
  "currency": "NPL"
}
```

**Response** (201):
```json
{
  "payment_id": "uuid",
  "order_id": "uuid",
  "amount_npl": 5250,
  "status": "PENDING",
  "payment_url": "https://payment-gateway.../pay?id=...",
  "created_at": "2026-01-15T10:00:00Z"
}
```

---

### POST /orders/{order_id}/payment-confirmation
Confirms payment completed (called by payment webhook).

**Headers**: `X-Webhook-Signature: {signature}`

**Request Body**:
```json
{
  "order_id": "uuid",
  "payment_id": "uuid",
  "status": "SUCCESS|FAILED",
  "transaction_id": "txn_123456",
  "amount_npl": 5250
}
```

**Response** (200):
```json
{
  "order_id": "uuid",
  "status": "PAYMENT_CONFIRMED",
  "escrow_id": "uuid",
  "escrow_status": "HELD"
}
```

---

### PATCH /orders/{order_id}/shipping
Updates shipping information (seller only).

**Headers**: `Authorization: Bearer {token}`

**Request Body**:
```json
{
  "tracking_number": "NP123456789",
  "shipped_at": "2026-01-16T10:00:00Z"
}
```

**Response** (200):
```json
{
  "order_id": "uuid",
  "status": "SHIPPED",
  "tracking_number": "NP123456789",
  "shipped_at": "2026-01-16T10:00:00Z"
}
```

---

### PATCH /orders/{order_id}/mark-delivered
Marks order as delivered (buyer confirms).

**Headers**: `Authorization: Bearer {token}`

**Request Body**:
```json
{
  "delivered_at": "2026-01-25T14:00:00Z",
  "notes": "Item received in excellent condition"
}
```

**Response** (200):
```json
{
  "order_id": "uuid",
  "status": "DELIVERED",
  "completed_at": "2026-01-25T14:00:00Z"
}
```

---

## Admin Endpoints

### GET /admin/sellers
Lists all sellers with onboarding status (admin only).

**Headers**: `Authorization: Bearer {token}` (admin role required)

**Query Parameters**:
- `page`: 1-indexed
- `limit`: 10-100
- `status`: IN_PROGRESS|PROVISIONALLY_APPROVED|FULLY_VERIFIED|REJECTED|SUSPENDED
- `milestone`: 1-8
- `sort`: "newest", "milestone_progress"
- `search`: search by seller name

**Response** (200):
```json
{
  "total": 342,
  "page": 1,
  "sellers": [
    {
      "seller_id": "uuid",
      "user_id": "uuid",
      "business_name": "Traditional Crafts Nepal",
      "email": "contact@crafts.com",
      "current_milestone": 5,
      "onboarding_status": "PROVISIONALLY_APPROVED",
      "provisionally_approved_at": "2025-12-20T10:00:00Z",
      "documents": [
        {
          "type": "IDENTITY_PROOF",
          "status": "APPROVED",
          "verified_at": "2025-12-18T10:00:00Z"
        },
        {
          "type": "BUSINESS_REGISTRATION",
          "status": "UNDER_REVIEW"
        }
      ],
      "rating": 4.8,
      "total_products": 12,
      "total_orders": 34,
      "created_at": "2025-11-01T10:00:00Z"
    }
  ]
}
```

---

### GET /admin/sellers/{seller_id}/onboarding
Gets detailed onboarding status for a seller.

**Headers**: `Authorization: Bearer {token}` (admin only)

**Response** (200):
```json
{
  "seller_id": "uuid",
  "business_name": "Traditional Crafts Nepal",
  "milestones": [
    {
      "milestone_number": 1,
      "title": "Account Creation",
      "status": "COMPLETED",
      "completed_at": "2025-11-01T10:00:00Z"
    },
    {
      "milestone_number": 3,
      "title": "Identity & Business Document Upload",
      "status": "UNDER_REVIEW",
      "documents": [
        {
          "document_id": "uuid",
          "type": "IDENTITY_PROOF",
          "status": "APPROVED",
          "storage_url": "https://...",
          "verified_at": "2025-12-18T10:00:00Z",
          "verified_by_admin_email": "admin@nepalibazzar-yorleek.com"
        },
        {
          "document_id": "uuid",
          "type": "BUSINESS_REGISTRATION",
          "status": "REVISION_REQUESTED",
          "admin_notes": "Please provide official registration certificate",
          "submitted_at": "2025-12-01T10:00:00Z"
        }
      ]
    }
  ],
  "current_milestone": 3
}
```

---

### POST /admin/sellers/{seller_id}/documents/{document_id}/approve
Approves a submitted document.

**Headers**: `Authorization: Bearer {token}` (admin only)

**Request Body**:
```json
{
  "notes": "Document verified and approved"
}
```

**Response** (200):
```json
{
  "document_id": "uuid",
  "status": "APPROVED",
  "verified_at": "2026-01-15T10:00:00Z",
  "verified_by_admin_id": "uuid"
}
```

---

### POST /admin/sellers/{seller_id}/documents/{document_id}/reject
Rejects a submitted document and requests revision.

**Headers**: `Authorization: Bearer {token}` (admin only)

**Request Body**:
```json
{
  "rejection_reason": "Image quality too low, please resubmit"
}
```

**Response** (200):
```json
{
  "document_id": "uuid",
  "status": "REVISION_REQUESTED",
  "rejection_reason": "Image quality too low, please resubmit"
}
```

---

### POST /admin/sellers/{seller_id}/provisionally-approve
Approves seller for provisional access (Milestone 5).

**Headers**: `Authorization: Bearer {token}` (admin only)

**Request Body**:
```json
{
  "notes": "All documents verified, seller provisionally approved",
  "provisional_approval_expiry_days": 90
}
```

**Response** (200):
```json
{
  "seller_id": "uuid",
  "onboarding_status": "PROVISIONALLY_APPROVED",
  "current_milestone": 5,
  "provisionally_approved_at": "2026-01-15T10:00:00Z",
  "provisional_approval_expiry": "2026-04-15T10:00:00Z",
  "unlocked_features": ["submit_bids", "view_custom_requests"]
}
```

---

### POST /admin/sellers/{seller_id}/fully-verify
Marks seller as fully verified (Milestone 8).

**Headers**: `Authorization: Bearer {token}` (admin only)

**Request Body**:
```json
{
  "notes": "Field verification completed, seller fully verified",
  "verification_badge": "ARTISAN_VERIFIED"
}
```

**Response** (200):
```json
{
  "seller_id": "uuid",
  "onboarding_status": "FULLY_VERIFIED",
  "current_milestone": 8,
  "fully_verified_at": "2026-01-15T10:00:00Z",
  "verified_badge_enabled": true
}
```

---

### POST /admin/sellers/{seller_id}/reject
Rejects seller application.

**Headers**: `Authorization: Bearer {token}` (admin only)

**Request Body**:
```json
{
  "rejection_reason": "Documents do not meet verification standards"
}
```

**Response** (200):
```json
{
  "seller_id": "uuid",
  "onboarding_status": "REJECTED",
  "rejection_reason": "Documents do not meet verification standards",
  "rejected_at": "2026-01-15T10:00:00Z"
}
```

---

### POST /admin/field-verification
Submits field verification report for a seller (Milestone 7).

**Headers**: `Authorization: Bearer {token}` (admin only)

**Request Body**:
```json
{
  "seller_id": "uuid",
  "report_type": "ARTISAN_VERIFICATION|WORKSHOP_INSPECTION|PRODUCT_AUTHENTICITY",
  "is_verified": true,
  "verification_score": 92,
  "findings_summary": "Seller operates genuine workshop with traditional craftsmanship",
  "findings_detail": "Visited workshop, verified artisan credentials, observed production process..."
}
```

**Response** (201):
```json
{
  "report_id": "uuid",
  "seller_id": "uuid",
  "status": "COMPLETED",
  "is_verified": true,
  "created_at": "2026-01-15T10:00:00Z"
}
```

---

### POST /admin/curated-profiles
Creates or updates a curated seller profile (editorial).

**Headers**: `Authorization: Bearer {token}` (admin only)

**Request Body**:
```json
{
  "seller_id": "uuid",
  "hero_image_url": "https://...",
  "location_text": "Bhaktapur, Nepal",
  "origin_history": {
    "title": "Origin & History",
    "content": "Founded in 1985 by master craftsman Hari Bahadur..."
  },
  "craft_materials": {
    "title": "Craft & Materials",
    "content": "We use only natural, sustainably sourced materials..."
  },
  "philosophy": {
    "title": "Philosophy & Principles",
    "content": "Our mission is to preserve traditional Nepali handicrafts..."
  },
  "people": {
    "title": "People Behind the Work",
    "content": "Meet the artisans: Hari (master weaver), Sunita (designer)..."
  },
  "locked_sections": ["origin_history", "craft_materials"],
  "verification_status": "VERIFIED",
  "verification_badges": [
    {
      "type": "ARTISAN_VERIFIED",
      "label": "Field Verified Artisan"
    }
  ],
  "is_published": true
}
```

**Response** (201/200):
```json
{
  "profile_id": "uuid",
  "seller_id": "uuid",
  "is_published": true,
  "published_at": "2026-01-15T10:00:00Z"
}
```

---

### GET /admin/custom-requests
Lists all custom requests for admin oversight.

**Headers**: `Authorization: Bearer {token}` (admin only)

**Query Parameters**:
- `page`: 1-indexed
- `status`: OPEN|IN_REVIEW|AWARDED|COMPLETED
- `sort`: "newest", "deadline_soon"

**Response** (200): List of custom requests with bid counts

---

### GET /admin/custom-requests/{request_id}/bids
Views all bids on a custom request (admin can see all, sellers cannot).

**Headers**: `Authorization: Bearer {token}` (admin only)

**Response** (200):
```json
{
  "bids": [
    {
      "bid_id": "uuid",
      "seller_id": "uuid",
      "seller_name": "Traditional Crafts Nepal",
      "bid_amount_npl": 18000,
      "proposal_summary": "...",
      "timeline_days": 28,
      "status": "SUBMITTED",
      "created_at": "2026-01-15T10:00:00Z"
    }
  ]
}
```

---

### POST /admin/orders/{order_id}/release-payout
Manually releases payout to seller.

**Headers**: `Authorization: Bearer {token}` (admin only)

**Request Body**:
```json
{
  "notes": "Order confirmed delivered, releasing escrow",
  "release_amount_npl": 4500
}
```

**Response** (200):
```json
{
  "escrow_id": "uuid",
  "status": "RELEASED_TO_SELLER",
  "released_at": "2026-01-15T10:00:00Z",
  "released_by_admin_id": "uuid"
}
```

---

### POST /admin/disputes/{dispute_id}/resolve
Resolves a dispute.

**Headers**: `Authorization: Bearer {token}` (admin only)

**Request Body**:
```json
{
  "resolution_type": "REFUND|REPLACEMENT|PARTIAL_REFUND|SELLER_COMPENSATION",
  "refund_amount_npl": 5250,
  "notes": "Buyer provided evidence of quality issue"
}
```

**Response** (200):
```json
{
  "dispute_id": "uuid",
  "status": "RESOLVED",
  "resolution_type": "REFUND",
  "resolved_at": "2026-01-15T10:00:00Z"
}
```

---

### GET /admin/audit-logs
Retrieves admin action audit trail.

**Headers**: `Authorization: Bearer {token}` (admin only)

**Query Parameters**:
- `page`: 1-indexed
- `action_type`: SELLER_APPROVE|SELLER_REJECT|...
- `admin_id`: filter by admin user ID
- `seller_id`: filter by seller ID
- `date_from`: ISO date
- `date_to`: ISO date

**Response** (200):
```json
{
  "total": 1200,
  "logs": [
    {
      "id": "uuid",
      "admin_user_id": "uuid",
      "admin_email": "admin@nepalibazzar-yorleek.com",
      "action_type": "SELLER_APPROVE",
      "seller_id": "uuid",
      "seller_name": "Traditional Crafts Nepal",
      "before_state": {"status": "IN_PROGRESS"},
      "after_state": {"status": "PROVISIONALLY_APPROVED"},
      "reason": "All documents verified",
      "notes": "Ready for provisional access",
      "created_at": "2026-01-15T10:00:00Z"
    }
  ]
}
```

---

## Error Responses

All errors follow this format:

```json
{
  "error": {
    "code": "INVALID_REQUEST",
    "message": "Email is required",
    "details": {
      "field": "email",
      "reason": "MISSING_REQUIRED_FIELD"
    }
  }
}
```

**Common Error Codes**:
- `INVALID_REQUEST` (400): Validation error
- `UNAUTHORIZED` (401): Missing/invalid auth token
- `FORBIDDEN` (403): Insufficient permissions
- `NOT_FOUND` (404): Resource not found
- `CONFLICT` (409): Resource already exists
- `INTERNAL_SERVER_ERROR` (500): Server error

---

## Rate Limiting

- 1000 requests per hour per API key
- 50 requests per minute for file uploads
- Rate limit info in response headers: `X-RateLimit-Limit`, `X-RateLimit-Remaining`, `X-RateLimit-Reset`
