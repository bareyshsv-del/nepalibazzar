# Category Metadata Architecture - Developer Guide

## System Design

### Core Philosophy

The category system with metadata is designed to support:
1. **Product Search**: Keywords enable full-text search across products
2. **Filtering**: Tags enable faceted navigation and filtering
3. **Discoverability**: Rich metadata improves product visibility
4. **Scalability**: Structure supports hierarchical categories in future

### Data Model

```dart
class Category {
  final String id;                    // UUID or numeric ID
  final String name;                  // Display name (required)
  final String description;           // User-facing description
  final String icon;                  // Icon identifier from enum
  final List<String> keywords;        // Search keywords (6-12 typical)
  final List<String> tags;            // Category tags (2-5 typical)
  final String parentCategory;        // Parent ID for hierarchies
  final bool isActive;                // Visibility control
  final int displayOrder;             // Ordering in lists
  final DateTime createdAt;           // Audit trail
}
```

## Metadata Architecture

### Keywords Metadata

**Purpose**: Enable product discoverability through full-text search

**Implementation**:
- Stored as `List<String>` in Category model
- Indexed separately in database (denormalized for performance)
- Comma-separated in UI forms for easy entry

**Search Integration**:
```
User searches: "pashmina shawl"
↓
System splits: ["pashmina", "shawl"]
↓
Matches against:
  - Product names
  - Product descriptions
  - Category names
  - Category keywords ← This is where metadata helps
↓
Results: Products in categories with matching keywords ranked higher
```

**Keyword Types**:
- **Material Keywords**: wool, cotton, silk, pashmina, clay, ceramic
- **Style Keywords**: traditional, modern, lightweight, hand-woven
- **Cultural Keywords**: nepali, himalayan, authentic, handcrafted
- **Product Type Keywords**: shawl, wrap, bowl, vase, ring, bracelet

**Performance Note**:
In a production database, keywords should be:
1. Indexed as separate records (keyword_id → category_id relationship)
2. Or indexed as full-text in the category name/description fields
3. Consider trigram or n-gram indexing for partial matches

### Tags Metadata

**Purpose**: Enable filtering, categorization, and faceted search

**Implementation**:
- Stored as `List<String>` in Category model
- Typically 2-5 tags per category (low cardinality)
- Supports UI filter UI component building

**Filter Integration**:
```
User selects: "textiles" filter
↓
System matches: All categories tagged with "textiles"
↓
Results: All products in matching categories
↓
Additional filters: User can combine with other tags or search
```

**Tag Hierarchy**:

```
Level 1: Primary Type (root tags)
├── textiles
├── jewelry
├── pottery
├── art
├── handicraft

Level 2: Subcategory (for selected types)
├── textiles
│   ├── clothing
│   ├── accessories
│   └── home-decor
├── jewelry
│   ├── necklace
│   ├── bracelet
│   ├── earring
│   └── ring

Level 3: Attributes
├── handmade
├── traditional
├── eco-friendly
├── luxury
├── affordable

Level 4: Use Case
├── gift
├── formal-wear
├── casual
├── wedding
├── daily-wear
```

**Tag Cardinality Notes**:
- Primary type: 5-10 total (textiles, jewelry, etc.)
- Subcategory: 15-30 total (clothing, accessories, etc.)
- Attributes: 10-20 total (handmade, traditional, etc.)
- Use case: 10-15 total (gift, formal, etc.)

This limited cardinality makes filtering efficient and UI simple.

## Database Schema (Future Implementation)

### Option 1: Denormalized (Simple, Recommended for MVP)

```sql
CREATE TABLE categories (
  id VARCHAR(36) PRIMARY KEY,
  name VARCHAR(255) NOT NULL UNIQUE,
  description TEXT,
  icon VARCHAR(100),
  keywords JSON,                    -- ["shawl", "wrap", "pashmina"]
  tags JSON,                        -- ["textiles", "clothing"]
  parent_category_id VARCHAR(36),
  is_active BOOLEAN DEFAULT TRUE,
  display_order INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  INDEX idx_name (name),
  INDEX idx_active (is_active),
  INDEX idx_order (display_order),
  FULLTEXT INDEX ft_name_description (name, description)
);

-- Sample insert
INSERT INTO categories VALUES (
  'cat-shawls-001',
  'Shawls',
  'Traditional and modern shawls',
  'scarves',
  '["shawl","wrap","pashmina","wool","cotton","traditional"]',
  '["textiles","clothing","accessories"]',
  NULL,
  TRUE,
  1,
  NOW(),
  NOW()
);
```

**Pros**:
- Simple schema (single table)
- Fast queries (no joins)
- Easy to implement
- Suitable for <10K categories

**Cons**:
- Keywords not individually indexed
- Cannot query "all categories with 'wool' keyword"
- Uses more storage for duplicated data

### Option 2: Normalized (Flexible, For Scale)

```sql
-- Main category table
CREATE TABLE categories (
  id VARCHAR(36) PRIMARY KEY,
  name VARCHAR(255) NOT NULL UNIQUE,
  description TEXT,
  icon VARCHAR(100),
  parent_category_id VARCHAR(36),
  is_active BOOLEAN DEFAULT TRUE,
  display_order INT,
  created_at TIMESTAMP,
  updated_at TIMESTAMP,
  
  INDEX idx_name (name),
  INDEX idx_active (is_active),
  FULLTEXT INDEX ft_name_desc (name, description)
);

-- Keywords relationship table
CREATE TABLE category_keywords (
  id INT AUTO_INCREMENT PRIMARY KEY,
  category_id VARCHAR(36) NOT NULL,
  keyword VARCHAR(100) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  
  FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE,
  INDEX idx_category_keyword (category_id, keyword),
  INDEX idx_keyword (keyword),
  UNIQUE KEY unique_cat_keyword (category_id, keyword)
);

-- Tags relationship table
CREATE TABLE category_tags (
  id INT AUTO_INCREMENT PRIMARY KEY,
  category_id VARCHAR(36) NOT NULL,
  tag VARCHAR(100) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  
  FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE,
  INDEX idx_category_tag (category_id, tag),
  INDEX idx_tag (tag),
  UNIQUE KEY unique_cat_tag (category_id, tag)
);

-- Sample queries
-- Find all categories with "wool" keyword
SELECT DISTINCT c.* FROM categories c
JOIN category_keywords k ON c.id = k.category_id
WHERE k.keyword = 'wool' AND c.is_active = TRUE;

-- Find all categories with "textiles" tag
SELECT DISTINCT c.* FROM categories c
JOIN category_tags t ON c.id = t.category_id
WHERE t.tag = 'textiles' AND c.is_active = TRUE;
```

**Pros**:
- Can query individual keywords/tags
- Supports advanced analytics
- Efficient keyword indexing
- Suitable for >100K categories

**Cons**:
- More complex schema
- Requires joins (slower but negligible)
- More code to manage

## Product-Category Integration

### Product Schema (Linked to Categories)

```sql
CREATE TABLE products (
  id VARCHAR(36) PRIMARY KEY,
  category_id VARCHAR(36) NOT NULL,
  seller_id VARCHAR(36) NOT NULL,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  price DECIMAL(10, 2),
  created_at TIMESTAMP,
  
  FOREIGN KEY (category_id) REFERENCES categories(id),
  FOREIGN KEY (seller_id) REFERENCES sellers(id),
  INDEX idx_category_seller (category_id, seller_id),
  FULLTEXT INDEX ft_name_description (name, description)
);
```

### Search with Metadata (SQL Example)

```sql
-- Search for "pashmina shawls" across metadata
SELECT p.*, c.name as category_name,
       MATCH(p.name, p.description) AGAINST('pashmina' IN BOOLEAN MODE) as product_match,
       MATCH(c.name, c.description) AGAINST('pashmina' IN BOOLEAN MODE) as category_match,
       CASE 
         WHEN MATCH(p.name) AGAINST('pashmina' IN BOOLEAN MODE) THEN 3
         WHEN EXISTS (SELECT 1 FROM category_keywords WHERE category_id = c.id AND keyword = 'pashmina') THEN 2
         ELSE 1
       END as relevance_score
FROM products p
JOIN categories c ON p.category_id = c.id
WHERE (
  MATCH(p.name, p.description) AGAINST('pashmina' IN BOOLEAN MODE)
  OR MATCH(c.name, c.description) AGAINST('pashmina' IN BOOLEAN MODE)
  OR EXISTS (SELECT 1 FROM category_keywords WHERE category_id = c.id AND keyword LIKE '%pashmina%')
)
AND c.is_active = TRUE
AND p.is_active = TRUE
ORDER BY relevance_score DESC, p.created_at DESC
LIMIT 50;
```

## API Design

### RESTful Endpoints

```
# Category Management (Admin)
POST   /api/admin/categories                 # Create category
GET    /api/admin/categories                 # List all categories (paginated)
GET    /api/admin/categories/:id             # Get single category
PUT    /api/admin/categories/:id             # Update category
DELETE /api/admin/categories/:id             # Delete category
PATCH  /api/admin/categories/:id/toggle      # Toggle active status

# Public Categories (Buyer)
GET    /api/buyer/categories                 # List active categories
GET    /api/buyer/categories/:id             # Get category details
GET    /api/buyer/categories/tags/:tag       # Filter by tag
GET    /api/buyer/search?q=query             # Full-text search with category metadata
GET    /api/buyer/autocomplete?q=query       # Search autocomplete (keywords + product names)
```

### Request/Response Examples

#### Create Category
```http
POST /api/admin/categories HTTP/1.1
Authorization: Bearer {jwt_token}
Content-Type: application/json

{
  "name": "Shawls",
  "description": "Traditional and modern shawls",
  "icon": "scarves",
  "keywords": ["shawl", "wrap", "pashmina", "wool", "cotton", "traditional"],
  "tags": ["textiles", "clothing", "accessories"],
  "parentCategoryId": null,
  "isActive": true,
  "displayOrder": 1
}

Response (201 Created):
{
  "id": "cat-shawls-001",
  "name": "Shawls",
  "description": "Traditional and modern shawls",
  "icon": "scarves",
  "keywords": ["shawl", "wrap", "pashmina", "wool", "cotton", "traditional"],
  "tags": ["textiles", "clothing", "accessories"],
  "parentCategoryId": null,
  "isActive": true,
  "displayOrder": 1,
  "createdAt": "2025-01-19T10:30:00Z"
}
```

#### Search with Metadata
```http
GET /api/buyer/search?q=pashmina&limit=20&offset=0 HTTP/1.1

Response (200 OK):
{
  "results": [
    {
      "id": "prod-001",
      "name": "Pashmina Shawl",
      "category": {
        "id": "cat-shawls-001",
        "name": "Shawls",
        "keywords": ["shawl", "wrap", "pashmina", "wool", "cotton"],
        "tags": ["textiles", "clothing"]
      },
      "matchType": "keyword",  // "exact" | "keyword" | "category" | "partial"
      "relevanceScore": 0.95
    }
  ],
  "total": 47,
  "facets": {
    "tags": {
      "textiles": 23,
      "clothing": 15,
      "accessories": 9
    }
  }
}
```

## Implementation Checklist

### Phase 1: Core (MVP)
- [x] Category model with metadata fields
- [x] Admin UI for CRUD operations
- [x] Keywords and tags display
- [ ] Backend API endpoints
- [ ] Database schema (denormalized option)

### Phase 2: Integration
- [ ] Link products to categories
- [ ] Index category keywords for search
- [ ] Implement search across metadata
- [ ] Implement tag-based filtering

### Phase 3: Enhancement
- [ ] Full-text search optimization
- [ ] Autocomplete suggestions from keywords
- [ ] Analytics on keyword/tag usage
- [ ] Keyword popularity metrics

### Phase 4: Scale
- [ ] Migrate to normalized schema (if needed)
- [ ] Implement caching layer
- [ ] ElasticSearch/Solr integration (optional)
- [ ] Hierarchical category support

## Performance Considerations

### Keywords
- **Indexing**: Use FULLTEXT or separate keyword table
- **Query**: Match against keywords in addition to product name
- **Cache**: Cache popular keywords for autocomplete
- **Limit**: 12 keywords per category (reasonable limit)

### Tags
- **Cardinality**: Keep to 20-50 total tags (low cardinality)
- **Indexing**: Simple index on tag column
- **Caching**: Cache all tags for filter UI
- **Load**: Tag queries should be sub-10ms

### Products
- **Category Foreign Key**: Index well for fast lookups
- **Full-Text**: Index product name + description + category keywords
- **Pagination**: Use limit/offset for large result sets
- **Relevance**: Use scoring for better results

## Testing Recommendations

### Unit Tests
```dart
// Test Category model
test('Category model serialization', () {
  final category = Category(
    id: '1',
    name: 'Shawls',
    description: 'Traditional shawls',
    icon: 'scarves',
    keywords: ['shawl', 'wrap'],
    tags: ['textiles', 'clothing'],
    parentCategory: '',
    isActive: true,
    displayOrder: 1,
    createdAt: DateTime.now(),
  );
  
  expect(category.name, 'Shawls');
  expect(category.keywords.length, 2);
  expect(category.tags.length, 2);
});

// Test keyword parsing
test('Keyword parsing from comma-separated string', () {
  final input = 'shawl, wrap, pashmina';
  final keywords = input.split(',').map((k) => k.trim()).toList();
  
  expect(keywords, ['shawl', 'wrap', 'pashmina']);
});
```

### Integration Tests
- Create category → Verify in database
- Update keywords → Search for new keywords
- Delete category → Verify products reassignment
- Filter by tag → Verify results

### Load Tests
- 10,000 categories
- Each with 12 keywords
- 1M products
- Search for common keywords (performance baseline)

## Future Enhancements

1. **Hierarchical Categories**
   - Parent-child relationships
   - Breadcrumb navigation
   - Inherited keywords/tags

2. **Smart Keywords**
   - Auto-suggest keywords based on product content
   - Keyword analytics (search volume, conversion)
   - Seasonal keyword tracking

3. **AI-Powered**
   - Auto-categorize products
   - ML-based search relevance
   - Personalized category recommendations

4. **Analytics**
   - Track which keywords drive sales
   - Monitor filter usage
   - Category performance metrics

---

**Created**: January 19, 2026
**Created By**: nepalibazzar-yorleek Dev Team
**Version**: 1.0 (Current Implementation)
**Last Updated**: January 19, 2026
