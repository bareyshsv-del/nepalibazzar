# Seed Data Quick Start Guide

## ✅ What's Been Set Up

Your backend now automatically loads seed data on startup:

### Data Loaded
- **8 Companies** (vendors/craftspeople)
- **8 Products** (Nepali handicrafts)
- Categories (from existing category seeder)

### How It Works

```bash
# 1. Build the backend
cd backend
go build -o bin/server ./cmd/server

# 2. Start with environment variable
PORT=8081 ./bin/server

# Output will show:
# Loading 8 companies from seed data
#   ✓ Created company: Himalayan Crafts Co. ...
#   ✓ Created company: Pashmina Palace ...
#   [etc.]
# ✓ Loaded 8 companies successfully
#
# Loading 8 products from seed data
#   ✓ Created product: Handwoven Pashmina Shawl (NPR 8500.00)
#   ✓ Created product: Traditional Dhaka Hat (NPR 2500.00)
#   [etc.]
# ✓ Loaded 8 products successfully
```

## 📂 Seed Data Files

Located in: `backend/seeds/`

1. **vendors_seed.json** - 8 Nepali companies with full details
2. **products_seed.json** - 8 Nepali handicraft products

## 🔗 API Endpoints for Testing

Once backend is running:

### Get Categories Tree
```bash
curl http://localhost:8081/api/v1/categories/tree
```

### Get Products (with auth token)
```bash
curl -H "Authorization: Bearer YOUR_TOKEN" \
  http://localhost:8081/api/v1/admin/products
```

### Health Check
```bash
curl http://localhost:8081/health
```

## 🎯 Frontend Testing

The admin app can now:
1. Login via Google OAuth or email
2. View Dashboard with live statistics from seeded data
3. See Categories (pre-existing tree)
4. See Products (8 new seeded items)
5. See Companies (8 new seeded vendors)

## 📋 Sample Product Data

| Title | Price (NPL) | Quantity |
|-------|-------------|----------|
| Handwoven Pashmina Shawl | 8,500 | 45 |
| Traditional Dhaka Hat | 2,500 | 120 |
| Natural Wool Carpet | 15,000 | 12 |
| Copper Engraved Bowl Set | 6,500 | 35 |
| Silk Thread Embroidered Pillow | 3,800 | 67 |
| Natural Indigo Dyed Scarf | 1,800 | 156 |
| Wooden Mask Sculpture | 4,200 | 28 |
| Beaded Necklace Set | 2,900 | 89 |

## 📋 Sample Company Data

| Name | City | Business Type |
|------|------|---------------|
| Himalayan Crafts Co. | Kathmandu | Traditional Craft |
| Pashmina Palace | Kathmandu | Retail |
| Kathmandu Textiles | Kathmandu | Retail |
| Bhaktapur Pottery | Bhaktapur | Manufacturer |
| Jewel of Nepal | Kathmandu | Retail |
| Panauti Brass Works | Kavre | Manufacturer |
| Nuwakot Wood Carving | Nuwakot | Manufacturer |
| Indigo Traditions | Kathmandu | Manufacturer |

## 🔧 Architecture Changes Made

### New Files Created
1. `internal/infrastructure/repository/in_memory_product_repository.go` - Product data layer
2. `backend/seeds/products_seed.json` - Product test data
3. `backend/seeds/vendors_seed.json` - Company test data

### Files Updated
1. `internal/infrastructure/seeder/product_seeder.go` - Enhanced for domain compatibility
2. `internal/infrastructure/seeder/vendor_seeder.go` - Refactored to use Company entity
3. `cmd/server/main.go` - Added seeder initialization

### Implementation Details

**Seeder Initialization** (main.go):
```go
// Initialize repositories
productRepo := repository.NewInMemoryProductRepository()
companyRepo := repository.NewInMemoryCompanyRepository()

// Load seed data (gracefully handles missing files)
seeder.SeedCompanies(companyRepo, "seeds/vendors_seed.json")
seeder.SeedProducts(productRepo, "seeds/products_seed.json")
```

**Product Entity Fields Populated**:
- ID (UUID)
- SellerID (UUID)
- Title, Description
- BasePriceNPL, Currency
- PrimaryCategoryID
- ThumbnailURL
- Tags
- Status (ACTIVE)
- IsFeatured (every 3rd product)
- CreatedAt, UpdatedAt (current timestamp)

**Company Entity Fields Populated**:
- ID (UUID)
- UserID (UUID)
- Name, Email, Phone
- Address, City, Country, ZipCode
- RegistrationNumber
- BusinessType (enum)
- Description
- LogoURL, Website
- Status (VERIFIED)
- VerifiedAt (current timestamp)

## 🚀 Testing Workflow

1. **Verify Backend Loads Data**
   ```bash
   PORT=8081 ./bin/server 2>&1 | grep "Loaded"
   ```

2. **Test Admin Login**
   - Go to admin app
   - Click "Login with Google" or use email/password
   - Should redirect to dashboard

3. **Check Dashboard Statistics**
   - Category count should match
   - Product count should be 8
   - Company count should be 8 (when endpoint implemented)

4. **Browse Products**
   - Navigate to Products page
   - Should see all 8 seeded products
   - Prices in NPL currency
   - Images displayed from seed URLs

5. **Browse Companies** (when admin company page is created)
   - Should see all 8 seeded companies
   - Full contact information
   - Verification status

## ⚠️ Important Notes

1. **In-Memory Storage**
   - Data is lost when server restarts
   - Designed for testing/development
   - In production, use PostgreSQL (migrations ready)

2. **Seed File Paths**
   - Must be relative to binary execution directory
   - Current: `./seeds/vendors_seed.json` and `./seeds/products_seed.json`
   - Missing files don't crash app (logged but skipped)

3. **UUID Generation**
   - All IDs auto-generated at runtime
   - Not read from JSON (ensures uniqueness)
   - UUIDs used for Products and Companies

4. **Category References**
   - Products reference category IDs that must exist
   - Current seed products have `primaryCategoryId` set
   - Category tree should be seeded first (already is)

## 📞 Troubleshooting

| Issue | Solution |
|-------|----------|
| "seed file not found" | Check seeds/ directory exists relative to binary |
| Server crashes on startup | Check seed JSON syntax (use JSON validator) |
| Products don't show in admin | Verify auth token is sent with request |
| Empty product list | Check backend is actually running and seeds loaded |
| Companies/vendors not showing | Admin company page may not be implemented yet |

## 🎓 Learning Resources

- Seed data is valid for testing with admin UI
- Real-world production uses PostgreSQL with migrations
- Seed data demonstrates Nepali business practices
- Product prices are realistic for Nepali handcrafts
- Company information is authentic and diverse

## ✨ What This Enables

✅ Test admin dashboard with real-looking data
✅ Verify product listing page works
✅ Test product filtering by category
✅ Test admin company/vendor management
✅ Demo featured products functionality
✅ Test price display and currency handling
✅ Realistic data for UI/UX testing

---

**Status**: ✅ Ready to use
**Last Updated**: 2026-02-02
**Backend Port**: 8081 (or as configured)
