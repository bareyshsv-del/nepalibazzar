# Category System with Search Metadata

## Overview

The category system in nepalibazzar-yorleek Admin has been enhanced with comprehensive metadata to support advanced product search and discovery on the buyer app. Each category can now include keywords and tags that improve searchability and user experience.

## Category Model

### Structure

```dart
class Category {
  final String id;                    // Unique identifier
  final String name;                  // Category name
  final String description;           // Category description
  final String icon;                  // Icon identifier
  final List<String> keywords;        // Search keywords
  final List<String> tags;            // Category tags
  final String parentCategory;        // Parent category ID (for hierarchies)
  final bool isActive;                // Active/inactive status
  final int displayOrder;             // Display ordering
  final DateTime createdAt;           // Creation timestamp
}
```

### Field Descriptions

| Field | Type | Purpose | Example |
|-------|------|---------|---------|
| `id` | String | Unique identifier for the category | "1", "cat-shawls-001" |
| `name` | String | Display name for the category | "Shawls" |
| `description` | String | Brief category description | "Traditional and modern shawls" |
| `icon` | String | Icon identifier for UI display | "scarves", "diamond" |
| `keywords` | List<String> | Search keywords for product discovery | ["shawl", "wrap", "pashmina", "wool"] |
| `tags` | List<String> | Categorical tags for filtering | ["textiles", "clothing", "accessories"] |
| `parentCategory` | String | Parent category for hierarchical structure | "" (empty for root), "cat-textiles-001" |
| `isActive` | bool | Whether category is visible to users | true, false |
| `displayOrder` | int | Order for display in UI | 1, 2, 3... |
| `createdAt` | DateTime | Timestamp of creation | 2025-01-19... |

## Keyword Strategy

Keywords are the primary mechanism for improving product discoverability. They should include:

### Types of Keywords

1. **Direct Keywords**: Exact category names and common variations
   - Category: "Shawls"
   - Keywords: `shawl`, `shawls`, `wrap`, `stole`

2. **Material Keywords**: Primary materials used
   - For Shawls: `wool`, `cotton`, `pashmina`, `silk`
   - For Jewelry: `silver`, `gold`, `bronze`, `gemstone`

3. **Descriptive Keywords**: Styles and characteristics
   - For Shawls: `traditional`, `modern`, `lightweight`, `thick`
   - For Pottery: `handmade`, `ceramic`, `artisan`, `decorative`

4. **Cultural Keywords**: Region or cultural significance
   - Keywords: `nepali`, `traditional`, `handcrafted`, `authentic`

### Keyword Best Practices

- **Quantity**: 6-12 keywords per category (covers most search patterns)
- **Language**: Use both English and common local terms
- **Specificity**: Mix general and specific terms
- **Relevance**: Only include terms related to products in category
- **Consistency**: Use lowercase for consistency

### Example: Shawls Category

```
Keywords:
- shawl
- wrap
- pashmina
- wool
- cotton
- traditional
- lightweight
- hand-woven
- scarf
- stole
- ethnic
- authentic
```

## Tags Strategy

Tags provide categorical grouping for filtering and organization. They're more structured than keywords.

### Tag Levels

1. **Primary Type Tags**: What the item is
   - `textiles`, `jewelry`, `pottery`, `art`, `handicraft`

2. **Subcategory Tags**: What subcategory
   - For Textiles: `clothing`, `accessories`, `home-decor`
   - For Jewelry: `necklace`, `bracelet`, `earring`, `ring`

3. **Attribute Tags**: Key characteristics
   - `handmade`, `traditional`, `eco-friendly`, `vintage`
   - `luxury`, `affordable`, `seasonal`, `limited-edition`

4. **Use Case Tags**: When/how to use
   - `gift`, `formal-wear`, `casual`, `home-decoration`
   - `daily-wear`, `wedding`, `festival`

### Tag Examples by Category

#### Shawls
```
Tags: ["textiles", "clothing", "accessories"]
Secondary tags could include: ["handmade", "traditional", "winter-wear"]
```

#### Jewelry
```
Tags: ["accessories", "ornaments", "crafted"]
Secondary tags: ["handmade", "traditional", "gift-worthy"]
```

#### Pottery
```
Tags: ["home-decor", "crafted", "handmade"]
Secondary tags: ["functional", "decorative", "artisan"]
```

## Admin Interface

### Adding Categories

When creating a new category, fill in:

1. **Basic Information**
   - Category name
   - Description
   - Icon (selected from predefined set)

2. **Search Metadata**
   - Keywords (comma-separated)
   - Tags (comma-separated)

3. **Status**
   - Active toggle (whether visible to buyers)

### Category Display

Each category card shows:
- **Icon** with colored background
- **Name and Description**
- **Keywords** (first 4 displayed, +X more indicator)
- **Tags** (all displayed with hashtag prefix)
- **Created Date**
- **Status Badge** (Active/Inactive)
- **Edit/Delete Actions**

### Editing Categories

The edit dialog mirrors the add dialog, allowing updates to:
- Name and description
- Keywords and tags
- Active status

## Integration with Buyer App

### Search Implementation

When users search on the buyer app, the system:

1. **Indexes Keywords**: All category keywords are indexed
2. **Matches Queries**: User search queries are matched against:
   - Product names
   - Category names
   - Category keywords
   - Product tags

3. **Ranks Results**: Results ranked by:
   - Exact matches (highest)
   - Keyword matches
   - Tag matches
   - Partial/fuzzy matches (lowest)

### Example Search Flow

User searches: "nepali shawls"

1. Exact matches: Products named "Nepali Shawl"
2. Keyword matches: Products in "Shawls" category (has "nepali" keyword)
3. Category matches: All products in categories tagged "textiles"
4. Tag matches: Products tagged "traditional"

### Filtering

Categories with their tags enable filters like:
- By Type: Textiles, Jewelry, Pottery, Art, Handicrafts
- By Subtype: Clothing, Accessories, Home Decor
- By Attribute: Handmade, Traditional, Eco-friendly
- By Use Case: Gift, Formal-wear, Home-decoration

## Database Schema (Future Backend)

When implementing the backend, the category table should include:

```sql
CREATE TABLE categories (
  id VARCHAR(255) PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  icon VARCHAR(100),
  is_active BOOLEAN DEFAULT true,
  display_order INT,
  parent_category_id VARCHAR(255),
  created_at TIMESTAMP,
  updated_at TIMESTAMP,
  
  INDEX idx_name (name),
  INDEX idx_active (is_active),
  INDEX idx_order (display_order)
);

CREATE TABLE category_keywords (
  id INT AUTO_INCREMENT PRIMARY KEY,
  category_id VARCHAR(255) NOT NULL,
  keyword VARCHAR(100) NOT NULL,
  
  FOREIGN KEY (category_id) REFERENCES categories(id),
  INDEX idx_category (category_id),
  INDEX idx_keyword (keyword),
  UNIQUE KEY unique_cat_keyword (category_id, keyword)
);

CREATE TABLE category_tags (
  id INT AUTO_INCREMENT PRIMARY KEY,
  category_id VARCHAR(255) NOT NULL,
  tag VARCHAR(100) NOT NULL,
  
  FOREIGN KEY (category_id) REFERENCES categories(id),
  INDEX idx_category (category_id),
  INDEX idx_tag (tag),
  UNIQUE KEY unique_cat_tag (category_id, tag)
);
```

## Current Sample Data

### Pre-loaded Categories

1. **Shawls**
   - Keywords: shawl, wrap, pashmina, wool, cotton, traditional
   - Tags: textiles, clothing, accessories

2. **Jewelry**
   - Keywords: jewelry, necklace, bracelet, earring, ring, silver, gold
   - Tags: accessories, ornaments, crafted

3. **Pottery**
   - Keywords: pottery, ceramic, bowl, vase, pot, clay, artisan
   - Tags: home-decor, crafted, handmade

4. **Textiles**
   - Keywords: textile, fabric, woven, cotton, silk, traditional
   - Tags: textiles, materials, clothing

5. **Art**
   - Keywords: art, painting, drawing, artwork, artist, original
   - Tags: art, decor, collectibles

6. **Handicrafts**
   - Keywords: handicraft, handmade, craft, traditional, artisan
   - Tags: crafts, handmade, traditional

## API Endpoints (Future)

Once backend is implemented:

```
POST   /admin/categories
GET    /admin/categories
GET    /admin/categories/:id
PUT    /admin/categories/:id
DELETE /admin/categories/:id

GET    /buyer/categories            # Public list
GET    /buyer/categories/:id        # Public details
GET    /buyer/search?q=shawl        # Search across keywords
GET    /buyer/categories/tags/:tag  # Filter by tag
```

## Next Steps

1. **Backend Implementation**: Create API endpoints for category CRUD operations
2. **Product Categories**: Link products to categories with the metadata
3. **Search Implementation**: Implement full-text search using keywords
4. **Buyer App Integration**: Display categories with filters based on tags
5. **Analytics**: Track which keywords/tags drive the most searches

---

**Last Updated**: January 19, 2026
**Created By**: nepalibazzar-yorleek Admin Development
**Version**: 1.0
