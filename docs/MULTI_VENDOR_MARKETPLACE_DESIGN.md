# Nepal Bazzar - Multi-Vendor Marketplace Architecture

## Vision: Saks-Style Department Store Model

Nepal Bazzar will operate as a **curated multi-vendor marketplace** similar to Saks Fifth Avenue, where:

1. **Nepal Bazzar (NB Brand)** - Sells its own branded products and artisan collaborations
2. **Partner Sellers** - Third-party vendors selling under their own brands
3. **Admin Portal** - Manages both NB products and represents partner sellers

---

## 1. Business Model

### Multi-Vendor Approach

```
┌─────────────────────────────────────────────────────────┐
│         NEPAL BAZZAR MARKETPLACE                        │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  ┌──────────────────┐  ┌──────────────────────────┐   │
│  │  NB OWN BRAND    │  │  PARTNER SELLERS         │   │
│  │  (Admin-owned)   │  │  (Independent vendors)   │   │
│  │                  │  │                          │   │
│  │ - NB Products    │  │ - Artisans               │   │
│  │ - Collections    │  │ - Small Producers        │   │
│  │ - Curated        │  │ - Established Businesses │   │
│  └──────────────────┘  └──────────────────────────┘   │
│         ↓                         ↓                     │
│  ┌──────────────────────────────────────────────────┐  │
│  │   UNIFIED MARKETPLACE FRONTEND                   │  │
│  │   (Buyers see both NB + Partner products)        │  │
│  └──────────────────────────────────────────────────┘  │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

### Product Ownership Structure

```
Product Ownership Types:
├── NB_OWNED
│   └── Products directly created/managed by Nepal Bazzar
│       (Admin creates via "Add Product")
│
├── SELLER_OWNED
│   └── Products owned by partner sellers
│       (Sellers create via seller portal)
│
└── NB_REPRESENTED (NEW)
    └── Products owned by sellers but managed by NB admin
        (Admin creates/manages on behalf of seller)
```

---

## 2. Data Model Changes

### 2.1 Product Ownership Type

**New Column: `products.ownership_type`**

```sql
ALTER TABLE products ADD COLUMN ownership_type ENUM(
  'NB_OWNED',           -- Nepal Bazzar owns this product
  'SELLER_OWNED',       -- Seller owns; seller created & manages
  'NB_REPRESENTED'      -- Seller owns; NB admin created & manages
) DEFAULT 'SELLER_OWNED';

-- When admin creates product, set ownership_type = 'NB_OWNED' or 'NB_REPRESENTED'
-- When seller creates product, set ownership_type = 'SELLER_OWNED'
```

### 2.2 Admin Creates Products for NB Brand

When admin user creates a product, it's automatically `NB_OWNED` with special properties:

```sql
-- NB_OWNED products have:
-- - seller_id = Nepal Bazzar's system user ID
-- - ownership_type = 'NB_OWNED'
-- - visibility = 'FEATURED' (can be configured)
-- - admin_created = true
-- - admin_created_by = admin user ID
```

### 2.3 Admin Manages Partner Sellers

**New Table: `vendor_partnerships`**

```sql
CREATE TABLE vendor_partnerships (
  id UUID PRIMARY KEY,
  seller_id UUID NOT NULL UNIQUE,
  
  -- Partnership Details
  partnership_status ENUM('ACTIVE', 'PAUSED', 'TERMINATED') DEFAULT 'ACTIVE',
  agreement_date TIMESTAMP NOT NULL,
  
  -- Admin Representation
  admin_can_create_products BOOLEAN DEFAULT FALSE,
  admin_can_edit_products BOOLEAN DEFAULT TRUE,
  admin_can_delete_products BOOLEAN DEFAULT FALSE,
  admin_can_manage_prices BOOLEAN DEFAULT FALSE,
  
  -- Commission Structure
  commission_percentage DECIMAL(5,2) DEFAULT 15.00,  -- Marketplace fee %
  payment_frequency ENUM('WEEKLY', 'BIWEEKLY', 'MONTHLY') DEFAULT 'MONTHLY',
  
  -- Admin Notes
  partnership_notes TEXT,
  
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE CASCADE
);

CREATE INDEX idx_vendor_partnerships_status ON vendor_partnerships(partnership_status);
```

### 2.4 Updated Products Table Schema

```sql
ALTER TABLE products ADD COLUMN (
  ownership_type ENUM('NB_OWNED', 'SELLER_OWNED', 'NB_REPRESENTED') DEFAULT 'SELLER_OWNED',
  admin_created_by UUID,
  admin_created_at TIMESTAMP,
  admin_notes TEXT,
  
  FOREIGN KEY (admin_created_by) REFERENCES users(id) SET NULL
);

CREATE INDEX idx_products_ownership_type ON products(ownership_type);
CREATE INDEX idx_products_admin_created ON products(admin_created_by);
```

### 2.5 NB Brand System User

```sql
-- Create system user for "Nepal Bazzar" brand
INSERT INTO users (
  id, email, password_hash, role, status, preferred_language
) VALUES (
  'nb-system-user-uuid',
  'noreply@nepalibazzar-yorleek.com',
  'SYSTEM_USER_NO_PASSWORD',
  'ADMIN',
  'ACTIVE',
  'en'
);

-- Create brand profile
INSERT INTO sellers (
  id, user_id, business_name, is_active, current_milestone, onboarding_status, fully_verified_at
) VALUES (
  'nb-brand-seller-uuid',
  'nb-system-user-uuid',
  'Nepal Bazzar',
  TRUE,
  8,
  'FULLY_VERIFIED',
  NOW()
);
```

---

## 3. Admin Portal Architecture

### 3.1 Admin Dashboard Structure

```
Admin Portal Root: /admin
├── /dashboard
│   ├── Sales Overview (NB + Partners)
│   ├── Recent Orders
│   └── Key Metrics
│
├── /products
│   ├── /all (View all products across NB + Partners)
│   ├── /nb-owned (Filter: NB owned products)
│   ├── /nb-represented (Filter: Admin-managed seller products)
│   ├── /seller-owned (View partner seller products)
│   ├── /create (Create new product for NB)
│   └── /{id}/edit (Edit any product)
│
├── /vendors
│   ├── /all (List all partner sellers)
│   ├── /add (Onboard new seller)
│   ├── /{seller_id}/dashboard (Seller analytics)
│   ├── /{seller_id}/products (Seller's products)
│   └── /{seller_id}/settings (Commission, permissions)
│
├── /categories (Manage product categories)
├── /orders (View all orders)
├── /users (Manage buyer/seller accounts)
├── /reports (Sales, commission, etc.)
└── /settings (General admin settings)
```

### 3.2 Key Admin Features

#### Feature: Create NB-Owned Products
- Admin goes to `/admin/products/create`
- Creates product with all details
- Sets `ownership_type = NB_OWNED`
- Product appears in NB catalog
- System automatically sets `seller_id` to NB brand user

#### Feature: Manage Partner Vendors
- Admin goes to `/admin/vendors/all`
- Views list of all partner sellers
- Can view each seller's:
  - Products (with edit/delete permissions if allowed)
  - Sales metrics
  - Commission history
  - Partnership details
  - Settings (permissions, commission rate)

#### Feature: Admin-Managed Seller Products
- Admin can create product on behalf of seller
  - `ownership_type = NB_REPRESENTED`
  - `seller_id = partner seller ID`
  - `admin_created_by = admin user ID`
- Admin can edit seller products (based on permissions)
- Admin can manage pricing if allowed

#### Feature: Commission Management
- Per-seller commission rates
- Automatic calculation on orders
- Payment tracking (monthly/weekly/biweekly)
- Commission reports

---

## 4. Frontend Changes

### 4.1 Admin Product Management

**New Screen: Create NB Product**
```
Form Fields:
├── Product Title
├── Description
├── Primary Category
├── Price (NPL)
├── Quantity
├── Limited Edition? (Yes/No)
├── Tags
├── Customization Options
├── Media Upload (Photos/Videos)
└── Status (Draft/Active)

Action: Create → Sets ownership_type = NB_OWNED
```

**Enhanced: Product List**
```
Filter Options:
├── All Products
├── NB-Owned Only
├── NB-Represented (Admin-managed seller products)
├── Seller-Owned (Partner products)
└── By Category

Columns:
├── Product Title
├── Ownership Type Badge
├── Seller Name
├── Price
├── Status
├── Views/Likes
└── Actions (Edit, Delete, View)
```

### 4.2 Admin Vendor Management

**New Screen: Vendor Dashboard**
```
Tab 1: All Vendors
├── Vendor List Table
├── Status (Active/Paused/Terminated)
├── Total Products
├── Commission Rate
├── YTD Sales
└── Actions (View, Edit, Manage Products)

Tab 2: Add New Vendor (Onboarding)
├── Link to existing seller (search by email)
├── Set partnership permissions
├── Set commission structure
├── Partnership notes
└── Activate

Tab 3: Vendor Settings
├── Commission Rate
├── Payment Frequency
├── Permissions (What admin can do)
├── Partnership Status
└── Notes
```

**New Screen: Vendor Products Management**
```
Shows products for selected vendor
├── All products (seller-owned + admin-created for this seller)
├── Can edit details (if permission allowed)
├── Can manage prices (if permission allowed)
├── Can delete products (if permission allowed)
├── Can view sales/analytics
└── Can manage product status (active/inactive)
```

---

## 5. API Changes

### 5.1 New Admin Endpoints

#### Product Management
```
POST /admin/products
  → Create product (NB-owned)
  → ownership_type = NB_OWNED, seller_id = NB_system_user

POST /admin/products/{product_id}
  → Edit any product (NB or represented)

DELETE /admin/products/{product_id}
  → Delete product (with restrictions)

GET /admin/products?ownership_type=NB_OWNED|NB_REPRESENTED|SELLER_OWNED
  → Filter products by ownership
```

#### Vendor Management
```
GET /admin/vendors
  → List all partner sellers with partnerships

GET /admin/vendors/{seller_id}
  → Get vendor details + analytics

POST /admin/vendors
  → Create partnership with existing seller

PATCH /admin/vendors/{seller_id}
  → Update partnership (permissions, commission, status)

DELETE /admin/vendors/{seller_id}
  → Terminate partnership

GET /admin/vendors/{seller_id}/products
  → Get all products for this vendor

GET /admin/vendors/{seller_id}/sales
  → Get sales metrics and commission data

GET /admin/vendors/{seller_id}/analytics
  → Dashboard analytics for vendor
```

#### Commission Management
```
GET /admin/commissions
  → List commission records by seller/period

POST /admin/commissions/calculate
  → Calculate commissions for period

POST /admin/commissions/{seller_id}/payout
  → Process payout for seller
```

### 5.2 Updated Product Schema

```json
{
  "id": "uuid",
  "title": "Product Name",
  "seller_id": "uuid",
  "seller_name": "Seller/Brand Name",
  "ownership_type": "NB_OWNED|NB_REPRESENTED|SELLER_OWNED",
  "admin_created_by": "uuid (if NB_REPRESENTED or NB_OWNED)",
  "admin_notes": "Internal notes",
  "price": 5000,
  "status": "DRAFT|ACTIVE|ARCHIVED",
  "... other fields ..."
}
```

---

## 6. Role & Permission System

### 6.1 Admin Roles

```
Admin User Roles:
├── SUPER_ADMIN
│   └── Full access to everything
│
├── PRODUCT_MANAGER
│   ├── Create NB products
│   ├── Edit all products
│   ├── Manage categories
│   └── View vendor info
│
├── VENDOR_MANAGER
│   ├── Manage vendors (add/pause/terminate)
│   ├── Set commission rates
│   ├── View vendor analytics
│   └── Manage vendor products (if permission allows)
│
├── SUPPORT_ADMIN
│   ├── View orders
│   ├── Manage users
│   ├── View reports
│   └── Cannot manage products/vendors
│
└── VIEWER
    ├── Read-only access to dashboard
    └── Cannot make changes
```

### 6.2 Vendor Partnership Permissions

```
admin_can_create_products
  → Admin can create products on behalf of seller

admin_can_edit_products
  → Admin can edit seller's products

admin_can_delete_products
  → Admin can delete seller's products

admin_can_manage_prices
  → Admin can change product prices
```

---

## 7. Buyer Experience (No Changes)

Buyers see unified marketplace:
```
Product Catalog
├── NB-Owned Products
│   └── Seller: "Nepal Bazzar"
│
└── Partner Seller Products
    └── Seller: "Partner Brand Name"
    
Both can be filtered, searched, and purchased the same way.
Buyer doesn't need to know about internal ownership structure.
```

---

## 8. Implementation Phases

### Phase 1: Data Model & Backend (Week 1)
- [ ] Add `ownership_type` column to products
- [ ] Add admin columns to products (admin_created_by, admin_notes, etc.)
- [ ] Create `vendor_partnerships` table
- [ ] Create system user for NB brand
- [ ] Add new admin API endpoints

### Phase 2: Admin Product Management (Week 2)
- [ ] Build "Create Product" screen (for NB-owned)
- [ ] Build "Product List" with filters
- [ ] Build "Edit Product" screen
- [ ] Integrate with new API endpoints
- [ ] Test product creation and editing

### Phase 3: Admin Vendor Management (Week 2-3)
- [ ] Build "Vendors" list screen
- [ ] Build "Add Vendor" onboarding screen
- [ ] Build "Vendor Settings" screen
- [ ] Build "Vendor Products" management
- [ ] Build "Vendor Analytics" dashboard
- [ ] Integrate commission tracking

### Phase 4: Testing & Polish (Week 3)
- [ ] End-to-end testing
- [ ] Permission & access control testing
- [ ] UI/UX refinement
- [ ] Documentation

---

## 9. Key Differences from Current System

| Feature | Before | After |
|---------|--------|-------|
| Product Ownership | Only seller-owned | NB-owned, NB-represented, seller-owned |
| Admin Role | Manages sellers/users | Manages products & vendors |
| Admin can create products | No | Yes (for NB) |
| Admin can manage seller products | No | Yes (if allowed) |
| Vendor partnerships | None | Full partnership model with permissions |
| Commission tracking | None | Per-vendor commissions |
| NB Brand identity | Same as other sellers | Dedicated system user & brand |

---

## 10. Example Workflows

### Workflow 1: Admin Adds NB Product
```
1. Admin clicks "Create Product"
2. Fills form (title, description, price, media, etc.)
3. Submits form
4. System:
   - Creates product with seller_id = NB brand user
   - Sets ownership_type = NB_OWNED
   - Product appears in NB catalog
5. Product is now available for purchase
```

### Workflow 2: Admin Onboards Partner Seller
```
1. Admin clicks "Add Vendor"
2. Searches for seller (existing in system via seller onboarding)
3. Configures:
   - Commission rate (e.g., 15%)
   - Permissions (what admin can do)
   - Payment frequency
4. Approves partnership
5. System creates vendor_partnership record
6. Seller can now upload products
7. Admin can see in vendor dashboard
```

### Workflow 3: Admin Manages Seller's Products (if allowed)
```
1. Admin goes to Vendor Dashboard
2. Clicks vendor's name to see products
3. Can edit product details (if permission allows)
4. Can manage pricing (if permission allows)
5. Changes saved to seller's products
6. Seller sees updates in their dashboard
```

### Workflow 4: Customer Browsing Marketplace
```
1. Buyer opens Nepal Bazzar marketplace
2. Sees products from all vendors
3. Doesn't know/care about ownership type
4. Can filter by:
   - Seller (NB or partner)
   - Category
   - Price
   - Ratings
5. Can purchase from any seller
```

---

## 11. Success Metrics

- [ ] NB brand products easily manageable by admin
- [ ] Partner sellers integrated with clear visibility
- [ ] Commission tracking automated
- [ ] Admin can efficiently manage multi-vendor catalog
- [ ] Buyer experience remains seamless
- [ ] Seller analytics improved
- [ ] Scalable to support 50+ partner vendors
