# Technical Specifications - Nepal Bazzar Multi-Vendor System

## System Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                    CLIENT LAYER                             │
│  ┌─────────────┬─────────────┬─────────────┬─────────────┐ │
│  │  Buyer App  │ Seller App  │  Admin App  │    Web      │ │
│  │  (Flutter)  │  (Flutter)  │  (Flutter)  │  (Web)      │ │
│  └─────────────┴─────────────┴─────────────┴─────────────┘ │
└─────────────────────────────────────────────────────────────┘
                           │
                    ↓ REST API (JSON)
                           │
┌─────────────────────────────────────────────────────────────┐
│                 API LAYER (Go)                              │
│  ├── Authentication Handlers                               │
│  ├── Product Handlers (Admin)                              │
│  ├── Vendor Partnership Handlers                           │
│  ├── Commission Handlers                                   │
│  ├── Payout Handlers                                       │
│  └── Order Handlers                                        │
└─────────────────────────────────────────────────────────────┘
                           │
                    ↓ Domain Models
                           │
┌─────────────────────────────────────────────────────────────┐
│               DOMAIN/BUSINESS LAYER (Go)                    │
│  ├── Product Entity                                        │
│  ├── VendorPartnership Entity                              │
│  ├── Commission Entity                                     │
│  ├── PayoutTransaction Entity                              │
│  └── Business Logic                                        │
└─────────────────────────────────────────────────────────────┘
                           │
                    ↓ Repository Pattern
                           │
┌─────────────────────────────────────────────────────────────┐
│           PERSISTENCE LAYER (Go + Cloud SQL)                │
│  ├── Product Repository                                    │
│  ├── Vendor Partnership Repository                         │
│  ├── Commission Repository                                 │
│  ├── Payout Repository                                     │
│  ├── Database Connections                                  │
│  └── Cloud Storage (media)                                 │
└─────────────────────────────────────────────────────────────┘
```

---

## Technology Stack

### Frontend
| Layer | Technology | Version | Purpose |
|-------|-----------|---------|---------|
| Framework | Flutter | 3.0+ | Cross-platform mobile/web |
| State Management | Riverpod | 2.0+ | Reactive state management |
| Routing | GoRouter | 10.0+ | Declarative routing |
| HTTP Client | Dio | 5.0+ | HTTP requests |
| Local Storage | Hive | 2.0+ | Local data persistence |
| UI Framework | Material 3 | Built-in | Design system |

### Backend
| Layer | Technology | Version | Purpose |
|-------|-----------|---------|---------|
| Language | Go | 1.20+ | Backend services |
| Web Framework | Gin/Echo | Latest | REST API server |
| Database | Cloud SQL (MySQL) | 8.0+ | Data storage |
| Storage | Cloud Storage | Latest | Media/file storage |
| Authentication | JWT | RS256 | Token-based auth |
| Validation | Custom | In-house | Request validation |

### Infrastructure
| Component | Provider | Purpose |
|-----------|----------|---------|
| Hosting | Cloud Run | Containerized Go services |
| Database | Cloud SQL | Managed MySQL |
| Storage | Cloud Storage | File/media storage |
| Auth | Firebase Auth | User authentication |
| Cache | Redis/Memcache | Performance caching |
| CDN | Cloud CDN | Static asset delivery |

---

## Database Schema - Multi-Vendor Support

### Products Table (Updated)
```sql
CREATE TABLE products (
  -- Primary
  id UUID PRIMARY KEY,
  
  -- Ownership & Management
  seller_id UUID NOT NULL,          -- Can be: NB user, seller, or system user
  ownership_type ENUM(
    'NB_OWNED',                     -- Admin created for NB brand
    'SELLER_OWNED',                 -- Seller created & manages
    'NB_REPRESENTED'                -- Seller owns, admin manages
  ) DEFAULT 'SELLER_OWNED',
  
  -- Admin Management
  admin_created_by UUID,            -- Admin who created (if admin created)
  admin_created_at TIMESTAMP,       -- When admin created
  admin_notes TEXT,                 -- Internal notes
  
  -- Product Data
  title VARCHAR(500) NOT NULL,
  description TEXT NOT NULL,
  sku VARCHAR(100),
  base_price_npl DECIMAL(15,2) NOT NULL,
  currency ENUM('NPL', 'USD', 'EUR', 'GBP') DEFAULT 'NPL',
  
  -- Categories & Tags
  primary_category_id UUID NOT NULL,
  secondary_category_id UUID,
  tags JSON,
  
  -- Media & Content
  thumbnail_url VARCHAR(500),
  media_json LONGTEXT,              -- JSON array of media objects
  customization_options_json LONGTEXT,
  
  -- Inventory
  quantity_available INT DEFAULT 0,
  is_limited_edition BOOLEAN DEFAULT FALSE,
  
  -- Status & Features
  status ENUM('DRAFT', 'ACTIVE', 'ARCHIVED', 'FLAGGED') DEFAULT 'DRAFT',
  is_featured BOOLEAN DEFAULT FALSE,
  
  -- Metrics
  view_count INT DEFAULT 0,
  like_count INT DEFAULT 0,
  order_count INT DEFAULT 0,
  
  -- Timestamps
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  -- Constraints
  FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE CASCADE,
  FOREIGN KEY (primary_category_id) REFERENCES product_categories(id),
  FOREIGN KEY (admin_created_by) REFERENCES users(id) SET NULL,
  
  -- Indexes
  INDEX idx_seller_id (seller_id),
  INDEX idx_ownership_type (ownership_type),
  INDEX idx_admin_created_by (admin_created_by),
  INDEX idx_status (status),
  FULLTEXT INDEX ft_search (title, description)
);
```

### Vendor Partnerships Table (New)
```sql
CREATE TABLE vendor_partnerships (
  id UUID PRIMARY KEY,
  seller_id UUID NOT NULL UNIQUE,   -- Foreign key to sellers
  
  -- Partnership Status
  partnership_status ENUM(
    'ACTIVE',                       -- Active partnership
    'PAUSED',                       -- Temporarily paused
    'TERMINATED'                    -- Ended partnership
  ) DEFAULT 'ACTIVE',
  
  agreement_date TIMESTAMP NOT NULL,
  terminated_at TIMESTAMP,
  
  -- Admin Representation Permissions
  admin_can_create_products BOOLEAN DEFAULT FALSE,
  admin_can_edit_products BOOLEAN DEFAULT TRUE,
  admin_can_delete_products BOOLEAN DEFAULT FALSE,
  admin_can_manage_prices BOOLEAN DEFAULT FALSE,
  
  -- Commission & Payments
  commission_percentage DECIMAL(5,2) DEFAULT 15.00,
  payment_frequency ENUM('WEEKLY', 'BIWEEKLY', 'MONTHLY') DEFAULT 'MONTHLY',
  
  -- Admin Notes
  partnership_notes TEXT,
  
  -- Timestamps
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  -- Constraints
  FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE CASCADE,
  
  -- Indexes
  INDEX idx_seller_id (seller_id),
  INDEX idx_partnership_status (partnership_status)
);
```

---

## Entity Relationships

```
User (Admin)
  ↓
  creates → Product (NB_OWNED)
  creates → VendorPartnership
  
Seller
  ↓
  owns → Product (SELLER_OWNED)
         ↓ can also be managed by
  Admin (if NB_REPRESENTED and partnership allows)
  ↓
  has → VendorPartnership
  ↓
  receives ← Commission (calculated from orders)
  ↓
  receives ← PayoutTransaction
```

---

## API Contract Examples

### Create Product Request
```dart
POST /admin/products
Content-Type: application/json
Authorization: Bearer {jwt_token}

{
  "title": "Handwoven Pashmina Shawl",
  "description": "Premium handwoven...",
  "sku": "NB-PASH-001",
  "base_price_npl": 5000.00,
  "primary_category_id": "uuid",
  "quantity_available": 10,
  "is_limited_edition": false,
  "tags": ["handmade", "wool", "traditional"],
  "status": "DRAFT"
}

Response (201 Created):
{
  "id": "product-uuid",
  "title": "Handwoven Pashmina Shawl",
  "seller_id": "nb-brand-uuid",
  "ownership_type": "NB_OWNED",
  "admin_created_by": "admin-uuid",
  "admin_created_at": "2026-01-27T10:00:00Z",
  "status": "DRAFT",
  "created_at": "2026-01-27T10:00:00Z"
}
```

### Get Products with Filters
```dart
GET /admin/products?page=1&limit=20&ownership_type=NB_OWNED&status=ACTIVE
Authorization: Bearer {jwt_token}

Response (200 OK):
{
  "total": 50,
  "page": 1,
  "limit": 20,
  "products": [
    {
      "id": "uuid",
      "title": "Pashmina Shawl",
      "seller_id": "uuid",
      "seller_name": "Nepal Bazzar",
      "ownership_type": "NB_OWNED",
      "base_price_npl": 5000,
      "status": "ACTIVE",
      "created_at": "2026-01-27T10:00:00Z"
    }
  ]
}
```

### Create Vendor Partnership
```dart
POST /admin/vendors
Content-Type: application/json
Authorization: Bearer {jwt_token}

{
  "seller_id": "existing-seller-uuid",
  "commission_percentage": 15.00,
  "payment_frequency": "MONTHLY",
  "admin_can_create_products": false,
  "admin_can_edit_products": true,
  "admin_can_delete_products": false,
  "admin_can_manage_prices": false,
  "partnership_notes": "Partnership details"
}

Response (201 Created):
{
  "id": "partnership-uuid",
  "seller_id": "seller-uuid",
  "partnership_status": "ACTIVE",
  "commission_percentage": 15.00,
  "created_at": "2026-01-27T10:00:00Z"
}
```

---

## Authentication & Authorization

### Admin User Roles

```go
const (
  RoleSuperAdmin      = "SUPER_ADMIN"      // Full access
  RoleProductManager  = "PRODUCT_MANAGER"  // Products only
  RoleVendorManager   = "VENDOR_MANAGER"   // Vendors only
  RoleSupportAdmin    = "SUPPORT_ADMIN"    // Read-only
)
```

### Permission Matrix

| Endpoint | SUPER_ADMIN | PRODUCT_MANAGER | VENDOR_MANAGER | SUPPORT_ADMIN |
|----------|-------------|-----------------|----------------|---------------|
| POST /admin/products | ✅ | ✅ | ❌ | ❌ |
| GET /admin/products | ✅ | ✅ | ✅ | ✅ |
| PATCH /admin/products/{id} | ✅ | ✅ | ❌ | ❌ |
| DELETE /admin/products/{id} | ✅ | ✅ | ❌ | ❌ |
| POST /admin/vendors | ✅ | ❌ | ✅ | ❌ |
| GET /admin/vendors | ✅ | ✅ | ✅ | ✅ |
| PATCH /admin/vendors/{id} | ✅ | ❌ | ✅ | ❌ |
| GET /admin/commissions | ✅ | ❌ | ✅ | ✅ |

---

## Performance Specifications

### API Response Times
| Endpoint | Target | SLA |
|----------|--------|-----|
| List products | < 500ms | < 1s |
| Get product details | < 300ms | < 500ms |
| Create product | < 1s | < 2s |
| Create partnership | < 500ms | < 1s |
| Calculate commissions | < 2s | < 5s |

### Database Indexes
All search/filter columns should have indexes:
```sql
-- Products
INDEX idx_products_seller_id
INDEX idx_products_ownership_type
INDEX idx_products_admin_created_by
INDEX idx_products_status
INDEX idx_products_category
FULLTEXT INDEX ft_products_search

-- Vendor Partnerships
INDEX idx_vendor_partnerships_seller_id
INDEX idx_vendor_partnerships_status

-- Commissions
INDEX idx_commissions_seller_id
INDEX idx_commissions_period
INDEX idx_commissions_status
```

---

## Error Handling

### HTTP Status Codes
```
200 OK              - Successful request
201 Created         - Resource created successfully
204 No Content      - Successful deletion
400 Bad Request     - Invalid request data
401 Unauthorized    - Missing/invalid auth token
403 Forbidden       - User doesn't have permission
404 Not Found       - Resource not found
409 Conflict        - Duplicate/invalid state
500 Internal Error  - Server error
```

### Error Response Format
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Validation failed",
    "details": {
      "field": ["error message"],
      "another_field": ["error message"]
    }
  }
}
```

---

## Data Validation

### Product Create/Update
```
title: required, string, 1-500 chars
description: required, string, 1-2000 chars
base_price_npl: required, float, > 0
primary_category_id: required, valid UUID
quantity_available: required, integer, >= 0
sku: optional, string, unique if provided
tags: optional, array of strings
status: optional, one of: DRAFT, ACTIVE, ARCHIVED, FLAGGED
```

### Vendor Partnership
```
seller_id: required, valid UUID, exists in sellers table, not already partnered
commission_percentage: required, float, 5-50
payment_frequency: required, one of: WEEKLY, BIWEEKLY, MONTHLY
admin_can_create_products: boolean
admin_can_edit_products: boolean
admin_can_delete_products: boolean
admin_can_manage_prices: boolean
partnership_notes: optional, string, 0-1000 chars
```

---

## Deployment Checklist

### Pre-Deployment
- [ ] All tests passing (unit, integration, e2e)
- [ ] Code reviewed and approved
- [ ] Database migrations tested
- [ ] API contracts verified
- [ ] Security audit completed
- [ ] Performance tests passed
- [ ] Documentation updated

### Deployment Steps
1. Deploy database migration
2. Deploy backend API
3. Deploy frontend app
4. Run smoke tests
5. Monitor logs and metrics
6. Rollback plan ready

### Post-Deployment
- [ ] Verify all endpoints working
- [ ] Check database integrity
- [ ] Monitor error rates
- [ ] Verify performance metrics
- [ ] Get stakeholder sign-off

---

## Monitoring & Logging

### Key Metrics
- API response times
- Error rates by endpoint
- Database query performance
- User activity logs
- Commission calculations
- Payout processing

### Alert Thresholds
- API response > 2s: WARNING
- Error rate > 1%: ALERT
- Failed payouts: CRITICAL
- Database slow queries: WARNING

---

## Versioning & Changes

### API Versioning
- Current version: v1
- Path format: `/v1/admin/...`
- Backward compatible changes: No version bump
- Breaking changes: New version (v2)

### Schema Versioning
- Migrations are numbered: `001_`, `002_`, etc.
- Each migration is idempotent
- Rollback support for critical migrations

---

## Security Considerations

### Authentication
- JWT tokens with RS256 signature
- Token expiration: 1 hour
- Refresh token: 30 days

### Authorization
- Role-based access control
- Endpoint-level permission checks
- Resource-level permission checks

### Data Protection
- All API calls over HTTPS
- Sensitive data encrypted at rest
- PII handling compliant
- Audit logs for all admin actions

### Input Validation
- All inputs validated server-side
- SQL injection prevention (parameterized queries)
- XSS prevention (output encoding)
- CSRF protection (token verification)

---

## Migration Path from Current System

### Data Preservation
```
Existing sellers → Become SELLER_OWNED products
Existing orders → Remain unchanged
Existing payments → Continue processing normally
```

### System Updates
1. Add new columns to products table
2. Create vendor_partnerships table (initially empty)
3. Create system user for NB brand
4. Deploy new API endpoints
5. Enable admin portal features
6. Onboard first partner vendors

### Backward Compatibility
- All existing APIs continue working
- No changes to buyer/seller portals
- Existing products unaffected
- Data migration is zero-downtime

---

**Version**: 1.0  
**Last Updated**: January 27, 2026  
**Status**: Ready for Implementation
