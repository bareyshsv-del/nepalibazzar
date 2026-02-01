# Nepal Bazzar Multi-Vendor - Quick Reference Guide

## 🎯 What is This Project?

Transform Nepal Bazzar from a **seller-only marketplace** into a **Saks-style multi-vendor department store** where:
- Nepal Bazzar (NB) sells its own products
- Partner sellers sell their own brands
- Admin portal manages everything

---

## 📚 5-Minute Overview

### Current State
```
Marketplace
└── Individual Sellers (Seller Portal)
    └── Upload own products
```

### Future State
```
Nepal Bazzar Marketplace
├── NB Products (Admin creates)
├── Partner A Products (Seller uploads)
├── Partner B Products (Seller uploads)
├── ... (more partners)
└── Admin Dashboard (Controls everything)
```

---

## 🔑 Three New Product Types

| Type | Created By | Who Owns | Example |
|------|-----------|---------|---------|
| **NB_OWNED** | Admin | Nepal Bazzar | "Handwoven Scarf by NB" |
| **SELLER_OWNED** | Seller | Individual Seller | "Handwoven Scarf by Artisan Co" |
| **NB_REPRESENTED** | Admin | Seller (but admin manages) | "Premium Scarf" (seller owns, admin manages) |

---

## 🏗️ Architecture Overview

```
Admin Portal (Flutter)
    ↓ Uses
Admin API (Go/REST)
    ↓ Accesses
Database (MySQL)
    ├── Products (updated)
    ├── Vendor Partnerships (new)
    ├── Commissions (new)
    └── Payouts (new)
```

---

## 📦 What's Included

### Documentation
```
docs/
├── MULTI_VENDOR_IMPLEMENTATION_SUMMARY.md      ← START HERE!
├── MULTI_VENDOR_MARKETPLACE_DESIGN.md           ← Full design
├── ADMIN_API_SPECIFICATION.md                   ← API endpoints
├── TECHNICAL_SPECIFICATIONS.md                  ← Tech details
├── 01_DATA_MODELS.md (updated)                 ← Database schema
└── MULTI_VENDOR_DOCUMENTATION_INDEX.md          ← Doc map
```

### Code
```
backend/
└── internal/domain/
    └── multi_vendor_entities.go                ← Go domain models

frontend/admin_app/
└── ADMIN_PORTAL_IMPLEMENTATION_GUIDE.md        ← Flutter screens
```

---

## 🚀 Key Features to Implement

### 1. Product Management
```
Admin can:
✅ Create products for NB brand
✅ View all products (NB, NB_REPRESENTED, SELLER_OWNED)
✅ Filter by type, status, category
✅ Edit/delete NB products
✅ Upload product media
✅ Search products
```

### 2. Vendor Management
```
Admin can:
✅ Add vendor partnerships
✅ Set commission rates per vendor
✅ Configure admin permissions per vendor
✅ View vendor details and products
✅ See vendor analytics (sales, ratings)
✅ Pause/terminate partnerships
```

### 3. Commission & Payouts
```
Admin can:
✅ View commissions by seller/period
✅ Calculate commissions automatically
✅ Process payouts
✅ View payout history
✅ Configure payment frequency
```

---

## 💾 Database Changes

### Add to Products Table
```sql
ALTER TABLE products ADD COLUMN ownership_type ENUM('NB_OWNED', 'SELLER_OWNED', 'NB_REPRESENTED');
ALTER TABLE products ADD COLUMN admin_created_by UUID;
ALTER TABLE products ADD COLUMN admin_created_at TIMESTAMP;
ALTER TABLE products ADD COLUMN admin_notes TEXT;
```

### Create New Table
```sql
CREATE TABLE vendor_partnerships (
  id UUID PRIMARY KEY,
  seller_id UUID NOT NULL UNIQUE,
  partnership_status ENUM('ACTIVE', 'PAUSED', 'TERMINATED'),
  commission_percentage DECIMAL(5,2),
  payment_frequency ENUM('WEEKLY', 'BIWEEKLY', 'MONTHLY'),
  admin_can_create_products BOOLEAN,
  admin_can_edit_products BOOLEAN,
  admin_can_delete_products BOOLEAN,
  admin_can_manage_prices BOOLEAN,
  -- ... more fields
);
```

### Create System User for NB Brand
```sql
INSERT INTO users (...) VALUES (
  'nb-system-user-uuid',
  'noreply@nepalibazzar-yorleek.com',
  'SYSTEM_USER_NO_PASSWORD',
  'ADMIN',
  'ACTIVE'
);

INSERT INTO sellers (...) VALUES (
  'nb-brand-seller-uuid',
  'nb-system-user-uuid',
  'Nepal Bazzar',
  -- ... more fields
);
```

---

## 🔌 New API Endpoints

### Product Management
```
POST   /admin/products              → Create NB product
GET    /admin/products              → List products (with filters)
GET    /admin/products/{id}         → Get product details
PATCH  /admin/products/{id}         → Update product
DELETE /admin/products/{id}         → Delete product
POST   /admin/products/{id}/media   → Upload media
```

### Vendor Management
```
GET    /admin/vendors               → List vendors
POST   /admin/vendors               → Add vendor partnership
GET    /admin/vendors/{id}          → Get vendor details
PATCH  /admin/vendors/{id}          → Update partnership
DELETE /admin/vendors/{id}          → Remove partnership
GET    /admin/vendors/{id}/products → Get vendor's products
GET    /admin/vendors/{id}/sales    → Get vendor's sales
```

### Commissions
```
GET    /admin/commissions           → List commissions
POST   /admin/commissions/calculate → Calculate commissions
POST   /admin/commissions/{id}/payout → Process payout
```

---

## 🎨 Admin Portal Screens to Build

### Products Section
- [ ] Product List (with filters)
- [ ] Create Product Form
- [ ] Edit Product Form
- [ ] Product Details View
- [ ] Media Management

### Vendors Section
- [ ] Vendor List
- [ ] Add Vendor Form
- [ ] Vendor Details Dashboard
  - [ ] Products Tab
  - [ ] Sales Tab
  - [ ] Settings Tab

### Commissions Section
- [ ] Commissions List
- [ ] Commission Details
- [ ] Payout Processing

---

## 👥 Admin Roles & Permissions

### SUPER_ADMIN
```
✅ Create NB products
✅ Edit any product
✅ Delete any product
✅ Manage vendors
✅ View commissions
✅ Process payouts
```

### PRODUCT_MANAGER
```
✅ Create NB products
✅ Edit any product
✅ Delete any product
❌ Manage vendors
❌ Process payouts
```

### VENDOR_MANAGER
```
❌ Create products
❌ Edit products
✅ Manage vendors
✅ View commissions
✅ Process payouts
```

### SUPPORT_ADMIN
```
❌ Create/Edit products
❌ Manage vendors
✅ View all data (read-only)
```

---

## 📋 Implementation Phases

### Phase 1: Backend (Week 1)
```
Day 1-2: Database schema updates
Day 3-4: Create domain entities
Day 5-6: Implement API handlers
Day 7: Testing
```

### Phase 2: Frontend - Products (Week 2)
```
Day 1-2: Create product screens
Day 3-4: Product list with filters
Day 5-6: Riverpod providers & API integration
Day 7: Testing
```

### Phase 3: Frontend - Vendors (Week 2-3)
```
Day 1-2: Vendor screens
Day 3-4: Vendor dashboard
Day 5-6: Commission screens
Day 7: Integration testing
```

### Phase 4: Testing & Deploy (Week 3)
```
Day 1-2: End-to-end testing
Day 3-4: Performance optimization
Day 5-6: Documentation
Day 7: Deployment
```

---

## 🎯 Success Criteria

After implementation, verify:
```
✅ Admin can create NB products
✅ Admin can list and filter products
✅ Admin can add vendor partnerships
✅ Admin can view vendor analytics
✅ Commissions calculated automatically
✅ Payouts process successfully
✅ Buyer experience unchanged
✅ All data properly secured
✅ API response times < 1s
✅ No data loss during migration
```

---

## 🐛 Common Questions

**Q: Will seller apps change?**
A: No. Sellers can still upload products as before.

**Q: What happens to existing seller products?**
A: They stay as SELLER_OWNED. Nothing changes.

**Q: Do buyers see a difference?**
A: No. They see same marketplace, but with more products.

**Q: Can I revert this change?**
A: Yes. The changes are backward compatible.

**Q: How long to implement?**
A: ~3 weeks (backend + frontend + testing)

**Q: What if a seller resists partnership terms?**
A: That's fine. Partnership is optional. They remain SELLER_OWNED.

---

## 📖 Where to Learn More

| Need | Read |
|------|------|
| Overview | MULTI_VENDOR_IMPLEMENTATION_SUMMARY.md |
| Architecture | MULTI_VENDOR_MARKETPLACE_DESIGN.md |
| API Details | ADMIN_API_SPECIFICATION.md |
| Tech Specs | TECHNICAL_SPECIFICATIONS.md |
| Flutter Code | ADMIN_PORTAL_IMPLEMENTATION_GUIDE.md |
| Database | 01_DATA_MODELS.md |
| Go Code | multi_vendor_entities.go |

---

## 🔗 File Map

```
Main Docs
├── MULTI_VENDOR_DOCUMENTATION_INDEX.md    ← Navigation hub
├── MULTI_VENDOR_IMPLEMENTATION_SUMMARY.md ← 5-min overview
├── MULTI_VENDOR_MARKETPLACE_DESIGN.md     ← Full design
├── ADMIN_API_SPECIFICATION.md             ← API contract
└── TECHNICAL_SPECIFICATIONS.md            ← Tech details

Code Files
├── backend/internal/domain/multi_vendor_entities.go
└── frontend/admin_app/ADMIN_PORTAL_IMPLEMENTATION_GUIDE.md

Updated Files
└── docs/01_DATA_MODELS.md
```

---

## ⚡ Quick Start for Developers

### Backend Developer
```
1. Read: TECHNICAL_SPECIFICATIONS.md
2. Study: multi_vendor_entities.go
3. Review: ADMIN_API_SPECIFICATION.md
4. Implement: API handlers
5. Test: All endpoints
```

### Frontend Developer
```
1. Read: ADMIN_PORTAL_IMPLEMENTATION_GUIDE.md
2. Study: Code examples
3. Review: ADMIN_API_SPECIFICATION.md
4. Build: UI screens
5. Test: All flows
```

### DevOps/Infrastructure
```
1. Read: TECHNICAL_SPECIFICATIONS.md (Tech Stack)
2. Plan: Database migration
3. Prepare: Deployment pipeline
4. Test: Migration scripts
5. Deploy: To production
```

---

## 📊 High-Level Comparison

### Before
```
Marketplace
└── Seller-only uploads
    └── Admin manages sellers only
```

### After
```
Marketplace
├── NB owns & manages products
├── Sellers can still upload
├── Admin can manage both
└── Commissions automated
```

---

## 🎁 What You Get

✅ Saks-style multi-vendor platform
✅ Admin control over product placement
✅ Automated commission tracking
✅ Scalable to 100+ vendors
✅ Backward compatible
✅ Zero buyer experience changes
✅ Complete documentation
✅ Ready-to-implement code examples

---

## 📞 Quick Links

- **Main Index**: MULTI_VENDOR_DOCUMENTATION_INDEX.md
- **Start Reading**: MULTI_VENDOR_IMPLEMENTATION_SUMMARY.md
- **Technical Decisions**: MULTI_VENDOR_MARKETPLACE_DESIGN.md
- **API Contracts**: ADMIN_API_SPECIFICATION.md
- **Implementation**: ADMIN_PORTAL_IMPLEMENTATION_GUIDE.md

---

## 🎓 Key Concepts (In Plain English)

### Product Ownership
- **NB_OWNED**: "This is our Nepal Bazzar product" → Admin created it
- **SELLER_OWNED**: "This is their product" → Seller created it
- **NB_REPRESENTED**: "Their product that we display" → Admin created for them

### Vendor Partnership
- Like hiring a brand to sell in your store
- You set the terms (commission, permissions)
- You can manage or let them manage their products

### Commission
- Percentage of each sale that goes to the marketplace
- Automatically calculated
- Paid to seller after order completes

---

**Quick Ref Version**: 1.0  
**Last Updated**: January 27, 2026

Good luck! 🚀
