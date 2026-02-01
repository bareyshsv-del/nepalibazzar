# Category System - Quick Start Guide

## 📦 What's Included

Your category management system now includes complete seed data for Nepali Bazzar with:

- **118 total categories** (10 L1 + 32 L2 + 76 L3)
- **JSON seed data** (`backend/seeds/categories_seed.json`)
- **SQL migration** (`backend/migrations/005_seed_categories.sql`)
- **Go seeder utility** (`backend/internal/infrastructure/seeder/category_seeder.go`)
- **Setup scripts** (Bash & PowerShell)
- **Complete documentation**

---

## 🚀 Quick Setup

### Option 1: Direct SQL (Fastest - 30 seconds)

**Windows PowerShell:**
```powershell
cd C:\Projects\nepalibazzar
.\backend\scripts\seed_categories.ps1 `
  -DbHost "localhost" `
  -DbPort "5432" `
  -DbName "nepali_bazzar" `
  -DbUser "postgres" `
  -DbPassword "your_password"
```

**Linux/Mac Bash:**
```bash
cd /path/to/nepalibazzar
chmod +x backend/scripts/seed_categories.sh
DB_HOST=localhost DB_PORT=5432 DB_NAME=nepali_bazzar DB_USER=postgres \
  ./backend/scripts/seed_categories.sh
```

### Option 2: Using psql directly

```bash
psql -h localhost -d nepali_bazzar -U postgres -f backend/migrations/005_seed_categories.sql
```

### Option 3: Go seeder (with validation)

Add to your `cmd/server/main.go`:

```go
import "nepalibazzar/internal/infrastructure/seeder"

func init() {
    if os.Getenv("SEED_DATA") == "true" {
        db, _ := sql.Open("postgres", os.Getenv("DATABASE_URL"))
        defer db.Close()
        
        if err := seeder.SeedDatabase(db, "seeds/categories_seed.json"); err != nil {
            log.Fatalf("Seeding failed: %v", err)
        }
    }
}
```

Then run:
```bash
SEED_DATA=true go run cmd/server/main.go
```

---

## 📊 Category Structure

### Top-Level Categories (10)
1. 🧵 Textiles & Wearables
2. 🎨 Handicrafts & Art
3. 🏠 Home Decor & Furnishings
4. 💎 Jewelry & Accessories
5. 🌶️ Food & Spices
6. 📚 Books & Manuscripts
7. 💅 Beauty & Wellness
8. 🎵 Instruments & Music
9. 🧸 Toys & Games
10. 🌿 Plants & Seeds

### Example Hierarchy
```
Textiles & Wearables
  ├── Shawls & Wraps
  │   ├── Pashmina Shawls
  │   ├── Dhaka Shawls
  │   └── Merino & Wool
  ├── Traditional Dress
  │   ├── Sarees
  │   ├── Cholis & Blouses
  │   └── Men's Traditional
  └── Scarves & Stoles
      ├── Silk Scarves
      └── Cotton Scarves
```

---

## ✅ Verification

After loading seed data, verify with:

```bash
# Check total count (should be 118)
psql -d nepali_bazzar -c "SELECT COUNT(*) FROM categories;"

# Check by level (10, 32, 76)
psql -d nepali_bazzar -c "SELECT level, COUNT(*) FROM categories GROUP BY level ORDER BY level;"

# Verify no orphaned categories
psql -d nepali_bazzar -c "SELECT COUNT(*) FROM categories WHERE parent_id NOT IN (SELECT id FROM categories) AND parent_id IS NOT NULL;"

# Check unique slugs
psql -d nepali_bazzar -c "SELECT COUNT(DISTINCT slug) FROM categories;" # Should equal total count
```

---

## 📁 Files Created

| File | Purpose | Size |
|------|---------|------|
| `backend/seeds/categories_seed.json` | JSON seed data | ~12 KB |
| `backend/migrations/005_seed_categories.sql` | SQL migration | ~18 KB |
| `backend/internal/infrastructure/seeder/category_seeder.go` | Go utility | ~5 KB |
| `backend/scripts/seed_categories.sh` | Bash setup script | ~3 KB |
| `backend/scripts/seed_categories.ps1` | PowerShell setup script | ~4 KB |
| `SEED_DATA_CATEGORIES_GUIDE.md` | Detailed documentation | ~15 KB |
| `CATEGORIES_REFERENCE.md` | Complete reference | ~18 KB |

---

## 🔌 API Endpoints (Ready to Use)

Once categories are loaded, these endpoints are available:

```bash
# Get full category hierarchy
GET /api/v1/categories/hierarchy

# Get category by ID
GET /api/v1/categories/{categoryId}

# Get category by slug
GET /api/v1/categories/by-slug/{slug}

# Get category statistics
GET /api/v1/categories/statistics

# Create category (admin only)
POST /api/v1/categories
Body: {
  "name": "New Category",
  "parentCategoryId": "cat_001",
  "description": "Optional description",
  "iconName": "icon_name"
}

# Update category (admin only)
PATCH /api/v1/categories/{categoryId}

# Assign product to category
POST /api/v1/products/{productId}/categories
Body: {
  "categoryId": "cat_111"
}
```

---

## 🎯 Next Steps

### 1. **Load Seed Data**
   - Choose one of the 3 setup options above
   - Run the script/command
   - Verify with the SQL queries

### 2. **Test in Admin App**
   - Start the backend: `go run cmd/server/main.go`
   - Start the frontend: `flutter run -d chrome`
   - Navigate to Category Management
   - Verify category tree loads

### 3. **Create Products**
   - Test assigning categories to products
   - Verify hierarchy in UI
   - Check category filters work

### 4. **Deploy to Production**
   - Backup current database
   - Run migration: `005_seed_categories.sql`
   - Verify categories loaded
   - Update production app

---

## 🔍 Key Details

### Category IDs
- **Level 1:** `cat_001` through `cat_010`
- **Level 2:** `cat_101`, `cat_102`, ..., `cat_1001`
- **Level 3:** `cat_111`, `cat_112`, ..., `cat_1012`

Pattern: `cat_TTSSS` (Top-Level + Sub-number)

### Slug Format
- All lowercase
- Hyphen-separated
- URL-safe and unique
- Examples: `textiles-wearables`, `pashmina-shawls`, `silver-jewelry`

### Display Order
- Controlled within each parent
- 1-indexed
- Used for sorting in UI

### Icons
- Material Design icon names
- Examples: `shopping_bag`, `palette`, `home`, `diamond`
- Optional; frontend can use defaults

---

## 💡 Tips

### Efficient Querying
```sql
-- Get all products in a category and its children
SELECT p.* FROM products p
JOIN product_categories pc ON p.id = pc.product_id
JOIN categories c ON pc.category_id = c.id
WHERE c.id = 'cat_101' OR c.parent_id = 'cat_101';

-- Get category with product count
SELECT c.*, COUNT(pc.product_id) as product_count
FROM categories c
LEFT JOIN product_categories pc ON c.id = pc.category_id
WHERE c.level = 3
GROUP BY c.id
ORDER BY product_count DESC;

-- Find products that need category assignment
SELECT p.* FROM products p
WHERE p.id NOT IN (SELECT DISTINCT product_id FROM product_categories);
```

### Frontend Usage
```dart
// Load category hierarchy
final categories = await categoryService.getHierarchy();

// Get category by slug (fast lookup)
final category = await categoryService.getCategoryBySlug('pashmina-shawls');

// Filter products by category
final products = await productService.getByCategory('cat_111');

// Assign category during product creation
await productService.createProduct(
  name: 'Premium Pashmina',
  categoryId: 'cat_111',  // Level 3 category
);
```

---

## 📞 Support

### Documentation Files
- **[SEED_DATA_CATEGORIES_GUIDE.md](SEED_DATA_CATEGORIES_GUIDE.md)** - Detailed guide
- **[CATEGORIES_REFERENCE.md](CATEGORIES_REFERENCE.md)** - Complete reference
- **[CATEGORY_MANAGEMENT_COMPLETE.md](CATEGORY_MANAGEMENT_COMPLETE.md)** - Implementation details

### Common Issues

**Q: Categories not showing in UI?**
- A: Ensure seed migration ran successfully
- Check `psql` query: `SELECT COUNT(*) FROM categories;`

**Q: Products won't assign to category?**
- A: Make sure you're using a Level 3 category ID
- Verify category exists: `SELECT * FROM categories WHERE id = 'cat_111';`

**Q: Slug conflicts?**
- A: All slugs are pre-verified as unique in seed data
- Check for duplicates: `SELECT slug, COUNT(*) FROM categories GROUP BY slug HAVING COUNT(*) > 1;`

---

## 🎓 Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Nepali Bazzar Categories                 │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  Seed Data (JSON)                                             │
│  └─► SQL Migration ──────┐                                   │
│                          ▼                                   │
│  Go Seeder Utility ─────► PostgreSQL                         │
│                          │                                   │
│  Admin App (Flutter) ◄───┤                                   │
│  ├─ Tree View            │                                   │
│  ├─ Create/Edit          │                                   │
│  └─ Assign to Products   │                                   │
│                          │                                   │
│  Backend API (Go) ◄──────┤                                   │
│  ├─ GET /hierarchy       │                                   │
│  ├─ GET /by-slug         │                                   │
│  ├─ POST /categories     │                                   │
│  └─ POST /products/:id   │                                   │
│       /categories        │                                   │
│                          │                                   │
│  Frontend (Flutter) ◄────┘                                   │
│  ├─ Category Filters                                         │
│  ├─ Product Search                                           │
│  └─ Browse by Category                                       │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

---

**Status:** ✅ Ready to Deploy  
**Version:** 1.0.0  
**Last Updated:** 2026-01-31

For detailed information, see [SEED_DATA_CATEGORIES_GUIDE.md](SEED_DATA_CATEGORIES_GUIDE.md)
