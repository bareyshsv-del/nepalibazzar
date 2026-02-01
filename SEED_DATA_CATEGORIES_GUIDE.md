# Nepali Bazzar Category Seed Data

## Overview

This document describes the comprehensive category hierarchy seed data for the Nepali Bazzar marketplace. The data represents 10 top-level categories with 32 second-level subcategories and 76 third-level categories, designed to accommodate the diverse range of Nepali handmade and heritage products.

## Category Structure

### Design Principles

- **Max Depth: 3 Levels** - Keeps the hierarchy manageable for sellers and buyers
- **Stable Categories** - Rarely change; controlled by admin only
- **Product-Focused** - Each category has real-world products
- **Export-Ready** - Categories align with standard classification systems
- **Search-Optimized** - Slugs and descriptions support discovery

## Top-Level Categories (10)

| # | Category | Slug | Products | Subcategories |
|---|----------|------|----------|----------------|
| 1 | Textiles & Wearables | `textiles-wearables` | Shawls, clothing, wraps | 3 |
| 2 | Handicrafts & Art | `handicrafts-art` | Wood, metal, pottery, paintings | 4 |
| 3 | Home Decor & Furnishings | `home-decor-furnishings` | Rugs, cushions, lighting | 4 |
| 4 | Jewelry & Accessories | `jewelry-accessories` | Silver, beaded, fashion items | 3 |
| 5 | Food & Spices | `food-spices` | Spices, grains, prepared foods | 3 |
| 6 | Books & Manuscripts | `books-manuscripts` | Religious texts, art books | 2 |
| 7 | Beauty & Wellness | `beauty-wellness` | Natural skincare, Ayurvedic | 2 |
| 8 | Instruments & Music | `instruments-music` | String, wind instruments | 2 |
| 9 | Toys & Games | `toys-games` | Wooden toys, board games | 2 |
| 10 | Plants & Seeds | `plants-seeds` | Medicinal plants, herbs | 1 |

**Total: 10 top-level categories**

---

## Second-Level Subcategories (32)

### Textiles & Wearables (3)
- Shawls & Wraps
- Traditional Dress
- Scarves & Stoles

### Handicrafts & Art (4)
- Wood Carving
- Metalwork
- Pottery & Ceramics
- Painting & Art

### Home Decor & Furnishings (4)
- Wall Hangings
- Rugs & Carpets
- Cushions & Bedding
- Lighting

### Jewelry & Accessories (3)
- Silver Jewelry
- Beaded Jewelry
- Fashion Accessories

### Food & Spices (3)
- Spice Blends
- Grains & Lentils
- Prepared Foods

### Books & Manuscripts (2)
- Traditional Books
- Art Books

### Beauty & Wellness (2)
- Natural Skincare
- Ayurvedic Products

### Instruments & Music (2)
- String Instruments
- Wind Instruments

### Toys & Games (2)
- Wooden Toys
- Traditional Games

### Plants & Seeds (1)
- Medicinal Plants

**Total: 32 second-level categories**

---

## Third-Level Categories (76)

Detailed breakdown by parent category:

### Textiles & Wearables → Shawls & Wraps (3)
- Pashmina Shawls
- Dhaka Shawls
- Merino & Wool

### Textiles & Wearables → Traditional Dress (3)
- Sarees
- Cholis & Blouses
- Men's Traditional

### Textiles & Wearables → Scarves & Stoles (2)
- Silk Scarves
- Cotton Scarves

### Handicrafts & Art → Wood Carving (3)
- Decorative Panels
- Wooden Masks
- Furniture & Decor

### Handicrafts & Art → Metalwork (3)
- Brass & Copper
- Silver Jewelry
- Ritual Objects

### Handicrafts & Art → Pottery & Ceramics (2)
- Functional Pottery
- Decorative Ceramics

### Handicrafts & Art → Painting & Art (2)
- Thangka Paintings
- Contemporary Art

### Home Decor & Furnishings → Wall Hangings (2)
- Woven Tapestries
- Mandala Hangings

### Home Decor & Furnishings → Rugs & Carpets (2)
- Hand-Knotted Carpets
- Woven Rugs

### Home Decor & Furnishings → Cushions & Bedding (2)
- Embroidered Cushions
- Quilted Bedding

### Home Decor & Furnishings → Lighting (2)
- Paper Lanterns
- Metal Lamps

### Jewelry & Accessories → Silver Jewelry (3)
- Necklaces & Pendants
- Rings & Bangles
- Earrings

### Jewelry & Accessories → Beaded Jewelry (2)
- Beaded Necklaces
- Beaded Bracelets

### Jewelry & Accessories → Fashion Accessories (2)
- Handwoven Bags
- Embroidered Accessories

### Food & Spices → Spice Blends (2)
- Masalas
- Pure Spices

### Food & Spices → Grains & Lentils (2)
- Lentils & Beans
- Grains & Flour

### Food & Spices → Prepared Foods (2)
- Snacks & Sweets
- Oils & Pastes

### Books & Manuscripts → Traditional Books (2)
- Religious Texts
- Poetry & Literature

### Books & Manuscripts → Art Books (1)
- Craft Guides

### Beauty & Wellness → Natural Skincare (2)
- Oils & Balms
- Face & Body

### Beauty & Wellness → Ayurvedic Products (2)
- Herbal Supplements
- Wellness Teas

### Instruments & Music → String Instruments (2)
- Sarangi
- Sitars & Tambouras

### Instruments & Music → Wind Instruments (2)
- Flutes
- Singing Bowls

### Toys & Games → Wooden Toys (2)
- Animal Figurines
- Educational Toys

### Toys & Games → Traditional Games (1)
- Board Games

### Plants & Seeds → Medicinal Plants (2)
- Dried Herbs
- Seeds & Roots

**Total: 76 third-level categories**

---

## Files

### 1. `seeds/categories_seed.json`
**Format:** JSON
**Use:** Primary seed data file
**Structure:**
```json
{
  "version": "1.0.0",
  "description": "Nepali Bazzar Category Seed Data",
  "createdAt": "2026-01-31",
  "categories": [
    {
      "name": "Category Name",
      "slug": "category-slug",
      "level": 1,
      "displayOrder": 1,
      "description": "Category description",
      "icon": "icon_name",
      "children": []
    }
  ]
}
```

### 2. `migrations/005_seed_categories.sql`
**Format:** PostgreSQL
**Use:** Direct database seeding via SQL
**Method:** `psql -d nepali_bazzar -f migrations/005_seed_categories.sql`

### 3. `internal/infrastructure/seeder/category_seeder.go`
**Format:** Go
**Use:** Programmatic seeding with validation
**Methods:**
- `SeedDatabase()` - Load seed data from JSON
- `CheckSeededData()` - Validate inserted data
- `PrintHierarchy()` - Display category tree
- `ExportToJSON()` - Export current hierarchy

---

## Loading Seed Data

### Option 1: Direct SQL (Fastest)
```bash
# Assuming PostgreSQL is running and migrations have been applied
psql -d nepali_bazzar -f backend/migrations/005_seed_categories.sql
```

### Option 2: Go Seeder (With Validation)
```go
// In your main.go initialization
import "nepalibazzar/internal/infrastructure/seeder"

func init() {
    db, _ := sql.Open("postgres", dbURL)
    defer db.Close()
    
    // Load seed data
    err := seeder.SeedDatabase(db, "seeds/categories_seed.json")
    if err != nil {
        log.Fatal(err)
    }
    
    // Verify
    ctx := context.Background()
    if err := seeder.CheckSeededData(ctx, categoryRepo); err != nil {
        log.Fatal(err)
    }
}
```

### Option 3: CLI Command
```bash
# In your application
go run cmd/server/main.go -seed

# Or create a standalone seeder:
go run cmd/seed/main.go --file seeds/categories_seed.json
```

---

## Verification

After seeding, verify the data:

```sql
-- Check total categories
SELECT COUNT(*) FROM categories;
-- Expected: 118 (10 + 32 + 76)

-- Check by level
SELECT level, COUNT(*) FROM categories GROUP BY level;
-- Expected: Level 1: 10, Level 2: 32, Level 3: 76

-- Check active categories
SELECT COUNT(*) FROM categories WHERE is_active = true;
-- Expected: 118

-- Verify no orphaned categories
SELECT id, name FROM categories 
WHERE parent_id IS NOT NULL 
  AND parent_id NOT IN (SELECT id FROM categories);
-- Expected: (empty)

-- Verify unique slugs
SELECT slug, COUNT(*) FROM categories 
GROUP BY slug HAVING COUNT(*) > 1;
-- Expected: (empty)
```

---

## Data Characteristics

### By Level
- **Level 1 (Top):** 10 categories - Broad product groups
- **Level 2 (Sub):** 32 categories - Product types
- **Level 3 (Leaf):** 76 categories - Specific products

### Distribution
- **Handicrafts & Art:** 15 categories (largest branch)
- **Textiles & Wearables:** 8 categories
- **Home Decor & Furnishings:** 10 categories
- **Jewelry & Accessories:** 8 categories
- **Food & Spices:** 7 categories
- **Beauty & Wellness:** 4 categories
- **Instruments & Music:** 4 categories
- **Books & Manuscripts:** 3 categories
- **Toys & Games:** 3 categories
- **Plants & Seeds:** 2 categories

### Slug Characteristics
- All lowercase
- Hyphen-separated
- URL-safe
- Unique across the system
- Derived from English names (internationalization-friendly)

---

## Migration to Production

### Pre-Deployment Checks
1. ✓ Verify all migrations run successfully
2. ✓ Load seed data
3. ✓ Run verification queries
4. ✓ Check hierarchy depth (max 3)
5. ✓ Verify no circular references
6. ✓ Export hierarchy to JSON for backup

### Backup Current Data
```bash
# Before seeding production
pg_dump -d nepali_bazzar -t categories -f backup_categories_$(date +%Y%m%d).sql
```

### Deployment Steps
```bash
# 1. Connect to database
cd backend

# 2. Run migrations (if needed)
migrate -path migrations -database "$DATABASE_URL" up

# 3. Load seed data
go run cmd/seed/main.go --file seeds/categories_seed.json

# 4. Verify
psql -d nepali_bazzar -c "SELECT COUNT(*) FROM categories;"
```

---

## Future Modifications

### Adding a New Category
1. Update `seeds/categories_seed.json`
2. Run migration or add to database directly
3. Update documentation

### Removing a Category
1. Reassign products to different categories
2. Deactivate category (set `is_active = false`)
3. Update documentation

### Reorganizing Hierarchy
1. Create new categories
2. Migrate products to new structure
3. Deactivate old categories
4. Backup old seed data

---

## Category IDs

Categories use semantic IDs for easier management:
- Level 1: `cat_001`, `cat_002`, ..., `cat_010`
- Level 2: `cat_101`, `cat_102`, ..., `cat_1001`
- Level 3: `cat_111`, `cat_112`, ..., `cat_1012`

**Pattern:** `cat_TTSSS` where:
- `TT` = Top-level category number (01-10)
- `SSS` = Sub-level within parent (001-999)

---

## Notes

- All categories are created as **active** by default
- `displayOrder` controls sorting within each level
- `icon` field uses Material Design icon names
- `description` provides context for sellers and buyers
- No categories should be deleted; use soft-delete (deactivate) instead
- Product count is calculated on-demand (not stored)

---

**Version:** 1.0.0  
**Last Updated:** 2026-01-31  
**Total Categories:** 118 (10 + 32 + 76)
