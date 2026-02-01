# Categories System - Quick Reference Guide

## Overview

The nepalibazzar-yorleek Admin app now has a fully functional **Categories Management System** with advanced search metadata. This system is designed to help buyers discover products more easily through keywords and tags.

## What You Can Do

### 1. View All Categories
Navigate to **Categories** from the sidebar. You'll see:
- Category icon and name
- Description
- Keywords (first 4 displayed, +X more indicator)
- Tags (all displayed with #hashtag format)
- Creation date
- Status (Active/Inactive)

### 2. Add a New Category
Click the **+** (FAB) button to open the Add Category dialog:

**Step 1: Basic Information**
- **Category Name**: Required field (e.g., "Shawls", "Jewelry")
- **Description**: Optional but recommended (e.g., "Traditional and modern shawls")

**Step 2: Search Metadata**
- **Keywords**: Comma-separated list for product search
  - Examples: `shawl, wrap, pashmina, wool, cotton, traditional`
  - Tip: Include 6-12 keywords covering material, style, cultural terms
- **Tags**: Comma-separated list for categorization
  - Examples: `textiles, clothing, accessories`
  - Tip: Use consistent tag names across all categories

**Step 3: Status**
- **Active Toggle**: Enable/disable category visibility to buyers (default: On)

Click **Add** to create the category. You'll see a success message.

### 3. Edit a Category
Click the **Edit** option in the category's dropdown menu to update:
- Name and description
- Keywords and tags
- Active status

All changes are saved immediately.

### 4. Delete a Category
Click the **Delete** option in the category's dropdown menu. The category will be removed immediately with a confirmation message.

## Sample Categories

6 pre-loaded example categories are included:

### Shawls
- **Keywords**: shawl, wrap, pashmina, wool, cotton, traditional
- **Tags**: textiles, clothing, accessories
- **Purpose**: Users can search "pashmina shawls" and find all products in this category

### Jewelry
- **Keywords**: jewelry, necklace, bracelet, earring, ring, silver, gold
- **Tags**: accessories, ornaments, crafted
- **Purpose**: Different jewelry types searchable through keywords

### Pottery
- **Keywords**: pottery, ceramic, bowl, vase, pot, clay, artisan
- **Tags**: home-decor, crafted, handmade
- **Purpose**: Home decor and functional pottery searchable

### Textiles
- **Keywords**: textile, fabric, woven, cotton, silk, traditional
- **Tags**: textiles, materials, clothing
- **Purpose**: Fabric and textile materials searchable

### Art
- **Keywords**: art, painting, drawing, artwork, artist, original
- **Tags**: art, decor, collectibles
- **Purpose**: Original artwork and paintings searchable

### Handicrafts
- **Keywords**: handicraft, handmade, craft, traditional, artisan
- **Tags**: crafts, handmade, traditional
- **Purpose**: Various handcrafted items searchable

## Keyword Strategy

### Best Practices

1. **Mix General & Specific**
   - General: "shawl", "textile", "cloth"
   - Specific: "pashmina", "wool", "cotton"

2. **Include Materials**
   - Shawl keywords: `wool`, `cotton`, `silk`, `pashmina`
   - Jewelry keywords: `silver`, `gold`, `bronze`, `gemstone`

3. **Include Styles/Types**
   - Shawl keywords: `traditional`, `modern`, `lightweight`, `thick`
   - Pottery keywords: `bowl`, `vase`, `pot`, `decorative`

4. **Cultural & Market Terms**
   - Keywords: `nepali`, `authentic`, `traditional`, `handcrafted`
   - Helps users search for cultural significance

### Keyword Examples by Use Case

**Material-focused Search:**
- User searches: "silk shawls"
- System matches: Shawls category (has "silk" keyword) → shows all shawl products

**Use Case Search:**
- User searches: "gift ideas"
- System could match multiple categories if "gift" is a keyword
- (Could be added to Jewelry, Art, Handicrafts)

**Regional Search:**
- User searches: "nepali handicrafts"
- System matches: Handicrafts category (has "nepali" keyword)

## Tag Strategy

### Tag Hierarchy

1. **Primary Type** (what it is)
   - `textiles`, `jewelry`, `pottery`, `art`, `handicraft`

2. **Subcategory** (what subcategory)
   - Textiles: `clothing`, `accessories`, `home-decor`
   - Jewelry: `necklace`, `bracelet`, `earring`, `ring`

3. **Attributes** (key characteristics)
   - `handmade`, `traditional`, `eco-friendly`, `luxury`

4. **Use Case** (when/how to use)
   - `gift`, `formal-wear`, `casual`, `daily-wear`, `wedding`

### Filter Examples

With proper tags, buyers can filter:
- **"Show me handmade items"** → Filter by `handmade` tag
- **"Find traditional textiles"** → Filter `textiles` + `traditional`
- **"Gifts for special occasions"** → Filter by `gift` + `wedding`

## Keywords vs Tags

| Aspect | Keywords | Tags |
|--------|----------|------|
| **Purpose** | Full-text search | Filtering & categorization |
| **Format** | Free-form text | Controlled vocabulary |
| **User Sees** | In search results | In filters |
| **Quantity** | 6-12 per category | 2-5 per category |
| **Example** | "pashmina", "wool" | "textiles", "clothing" |

## How It Works with Product Search

### Search Flow
1. **User types**: "nepali shawls"
2. **System searches**:
   - Matches "nepali" in Shawls category keywords ✓
   - Matches "shawls" against category name ✓
3. **Results**: All products in Shawls category appear
4. **Ranking**: Product name matches ranked higher

### Filter Flow
1. **User selects**: "textiles" tag filter
2. **System shows**: All categories tagged with "textiles"
   - Shawls (tagged: textiles, clothing, accessories)
   - Textiles (tagged: textiles, materials, clothing)
3. **Products**: All products in matching categories displayed

## Backend Integration (Future)

When the backend is ready, categories will:

1. **Store in Database**
   ```
   POST /admin/categories
   GET  /admin/categories
   PUT  /admin/categories/:id
   DELETE /admin/categories/:id
   ```

2. **Link to Products**
   - Each product will have a `categoryId` field
   - Products inherit category keywords for search

3. **Power Buyer Search**
   - Keywords indexed for full-text search
   - Tags enable filtering
   - Combined search + filter capabilities

## Pro Tips

### For Better Discoverability
✅ Add 6-12 keywords (covers most search patterns)
✅ Include material names (wool, cotton, silk, etc.)
✅ Include style variations (modern, traditional, etc.)
✅ Add cultural/regional terms (nepali, himalayan, etc.)
✅ Use lowercase for consistency

### For Better Organization
✅ Use 2-5 tags per category (not too many)
✅ Keep tag names consistent across categories
✅ Use primary type tags (textiles, jewelry, etc.)
✅ Add secondary tags for subcategories or attributes
✅ Document your tag naming convention

### Common Keywords Patterns
- **For "Shawls"**: material + style + use case
  - `pashmina wool traditional lightweight festival`
- **For "Pottery"**: type + material + use case
  - `ceramic bowl vase decorative handmade functional`
- **For "Jewelry"**: type + material + style
  - `necklace bracelet silver traditional handcrafted`

## Troubleshooting

### Keywords/Tags Not Showing?
- Check that you entered them as comma-separated values
- Trim whitespace (system removes leading/trailing spaces)
- Keywords must not be empty

### Cannot Create Category?
- Category name is required (check the error message)
- Try again after filling required fields

### Changes Not Appearing?
- Refresh your browser (Ctrl+R or Cmd+R)
- Changes are saved immediately to the app's memory
- Note: Currently using in-memory storage (will use database when backend is ready)

## Notes

- **Current**: Categories stored in app memory (resets on app restart)
- **Future**: Will integrate with backend database for persistence
- **API**: Once backend is ready, all operations will sync with server
- **Validation**: Category names are required; descriptions and metadata are optional

---

**Created**: January 19, 2026
**Last Updated**: January 19, 2026
**Version**: 1.0
**Status**: ✅ Fully Functional & Ready for Use
