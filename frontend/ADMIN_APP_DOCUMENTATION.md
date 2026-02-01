# nepalibazzar-yorleek Admin App - Complete Operations Platform

## Overview

The admin app has been completely rebuilt as a comprehensive content management and operations platform. It's now a full-featured system for managing all aspects of the nepalibazzar-yorleek platform.

---

## Architecture

### Theme & Strings System
✅ Centralized `AppTheme` class - all colors, fonts, spacing in one place  
✅ Centralized `AppStrings` class - all text is translatable  
✅ No inline styling - everything comes from theme constants  
✅ Language-ready - can easily switch to Nepali or other languages  

### Navigation Structure
The admin app uses GoRouter with 10+ routes organized by section:

```
/login                    → Login Page
/                         → Dashboard (Overview)
/categories               → Manage Categories
/products/featured        → Featured Products Management
/products/promoted        → Promoted Products Management
/inventory                → Direct Inventory Management
/announcements            → Announcements & Broadcasts
/sellers                  → Seller Management List
/sellers/:id/verify       → Seller Verification Details
/sellers/performance      → Seller Performance Analytics
/disputes                 → Dispute Resolution
/reports                  → Platform Reports & Analytics
```

---

## Features by Section

### 1. **Dashboard** (`/`)
Central hub for platform overview with:
- 4-card metrics grid: Total Users, Total Sellers, Total Orders, Open Disputes
- Pending Verifications list with review buttons
- Quick access to all sections via navigation drawer
- Organized drawer with sections: Platform, Content Management, Operations

### 2. **Seller Management**

#### Sellers List (`/sellers`)
- List of all sellers with status badges
- Search and filter capabilities
- Quick verify button for each seller
- Status display (Verified, Pending, Rejected)

#### Seller Verification (`/sellers/:id/verify`)
- Business information display (Name, Email, Region)
- Document verification workflow:
  - Identity Proof (Citizenship ID)
  - Business Registration
  - Approval/Rejection with notes
- Two-step approval:
  - Provisionally Approve (sellers can start listing)
  - Fully Verify (complete access)
- Rejection reason form

#### Seller Performance (`/sellers/performance`)
- Search and filter sellers
- Comprehensive metrics display per seller:
  - Total Sales
  - Average Rating
  - Order Count
  - Response Time (average)
  - Completion Rate
- Sortable and filterable list
- Performance comparison across sellers

### 3. **Content Management**

#### Categories (`/categories`)
- Create, Edit, Delete categories
- Category name and description
- Category icon/image support
- Display order configuration
- FAB for quick add action
- Popup menu for each category

**Features:**
- Add new categories with descriptions
- Edit existing categories
- Delete categories
- Track product count per category

#### Featured Products (`/products/featured`)
- Curate products to display on buyer app home
- Set product display order
- Edit/delete featured items
- Associate price and basic product info

**Features:**
- Add products to featured section
- Set priority/display order
- View product details
- Quick edit/delete from popup menu

#### Promoted Products (`/products/promoted`)
- Configure promotional campaigns
- Set promotion period (start/end dates)
- Choose badge type (Featured Deal, Limited Time, Best Seller)
- Set priority level

**Features:**
- Create promotional campaigns
- Configure duration and dates
- Choose promotion type/badge
- Track active promotions
- Edit or remove promotions

#### Direct Inventory (`/inventory`)
- nepalibazzar-yorleek-owned products
- Create and manage products directly
- Set pricing and stock levels
- Product description and images

**Features:**
- Add new nepalibazzar-yorleek products
- Manage stock levels
- Update pricing
- Delete products
- Full CRUD operations

### 4. **Communications**

#### Announcements (`/announcements`)
- Create platform-wide announcements
- Target audiences (All Sellers, Specific Seller)
- Schedule announcements or send immediately
- Track announcement status (Sent, Scheduled, Draft)

**Features:**
- Create announcement with title and body
- Choose target audience
- Schedule for future delivery
- Edit/delete announcements
- Status badges for each announcement

### 5. **Analytics & Reporting**

#### Reports (`/reports`)
- Revenue metrics:
  - Total Revenue
  - Platform Fee
- Growth metrics:
  - New Users (Monthly)
  - New Sellers (Monthly)
  - Total Orders
- Trend visualization

#### Seller Performance (See Section 3)
Detailed breakdown of individual seller metrics and performance trends

### 6. **Disputes**

#### Disputes Management (`/disputes`)
- List of open disputes
- Dispute details:
  - Buyer/Seller information
  - Order amount
  - Dispute reason
- Resolution options:
  - Release to Seller
  - Refund to Buyer
- Dispute status tracking

---

## UI Components & Patterns

### Cards
Used throughout for grouping related information:
```dart
Card(
  child: ListTile(
    title: Text('Item'),
    subtitle: Text('Details'),
    trailing: ElevatedButton(
      onPressed: () {},
      child: Text('Action'),
    ),
  ),
)
```

### Dialogs
Used for inline editing and creation:
```dart
// Add/Edit Category
// Add/Edit Product
// Create Announcement
// Configure Promotion
```

### Lists
ScrollableListView with Card items for manageable data display:
```dart
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, i) => Card(...)
)
```

### Metrics Display
Grid or row-based metrics showing KPIs:
```dart
GridView.count(
  children: [
    _buildMetricCard('Title', 'Value', icon),
    ...
  ]
)
```

### Navigation Drawer
Organized by section with subsections:
- Platform (Dashboard, Reports)
- Content Management (Categories, Featured, Promoted, Inventory)
- Operations (Announcements, Sellers, Performance, Disputes)

---

## Text & Theming

### Centralized Strings (`lib/constants/app_strings.dart`)
All user-facing text is defined here, including:
- Page titles (Dashboard, Sellers, Categories, etc.)
- Button labels (Create, Edit, Delete, Approve, Reject, etc.)
- Form labels (Product Name, Price, Budget, etc.)
- Status labels (Pending, Approved, Verified, etc.)
- Error messages

**Example:**
```dart
static const String dashboard = 'Dashboard';
static const String categories = 'Categories';
static const String addCategory = 'Add Category';
```

### Centralized Theme (`lib/theme/app_theme.dart`)
All styling comes from the theme:
- **Colors**: primaryRed, secondaryOrange, status colors
- **Spacing**: spacing8, spacing12, spacing16, spacing24, etc.
- **Text Styles**: headingLarge, bodyMedium, labelSmall, etc.
- **Component Themes**: AppBar, Button, Input, Card, etc.

**Example:**
```dart
Text(
  AppStrings.dashboard,
  style: AppTheme.headingLarge,
)

Padding(
  padding: EdgeInsets.all(AppTheme.spacing16),
  child: Container(),
)
```

---

## Data & Mock Content

### Mock Data Strategy
All pages currently display mock data:
- Categories: 6 sample categories (Shawls, Jewelry, Pottery, etc.)
- Featured Products: 4 sample products
- Promoted Products: 3 active promotions
- Direct Inventory: 5 nepalibazzar-yorleek products
- Announcements: 4 sample announcements
- Sellers: 10 sample sellers with performance data
- Disputes: 3 sample disputes

### Ready for Backend Integration
All dialogs and actions are structured to support real API calls:
- `_showAddCategoryDialog()` - ready for POST /admin/categories
- `_showEditCategoryDialog()` - ready for PUT /admin/categories/{id}
- Promotion dialog - ready for POST /admin/products/promoted

---

## Next Steps: Backend Integration

### 1. Define API Endpoints
Create backend endpoints for each admin section:

**Categories:**
- `POST /admin/categories` - Create
- `GET /admin/categories` - List
- `PUT /admin/categories/{id}` - Update
- `DELETE /admin/categories/{id}` - Delete

**Products:**
- `POST /admin/products/featured` - Add to featured
- `GET /admin/products/featured` - Get featured products
- `POST /admin/products/promoted` - Create promotion
- `GET /admin/products/promoted` - Get promotions

**Inventory:**
- `POST /admin/inventory` - Create direct product
- `GET /admin/inventory` - List direct products
- `PUT /admin/inventory/{id}` - Update product
- `DELETE /admin/inventory/{id}` - Delete product

**Announcements:**
- `POST /admin/announcements` - Create
- `GET /admin/announcements` - List
- `PUT /admin/announcements/{id}` - Update
- `DELETE /admin/announcements/{id}` - Delete

**Sellers:**
- `GET /admin/sellers` - List sellers
- `GET /admin/sellers/{id}/performance` - Performance metrics
- `POST /admin/sellers/{id}/documents/{docId}/approve` - Approve doc
- `POST /admin/sellers/{id}/documents/{docId}/reject` - Reject doc

**Disputes:**
- `GET /admin/disputes` - List
- `POST /admin/disputes/{id}/resolve` - Resolve

**Reports:**
- `GET /admin/reports/revenue` - Revenue data
- `GET /admin/reports/growth` - Growth metrics

### 2. Wire Dialogs to APIs
Replace mock submissions with actual API calls:

```dart
ElevatedButton(
  onPressed: () async {
    final response = await Dio().post(
      '/admin/categories',
      data: {'name': nameController.text},
    );
    if (response.statusCode == 201) {
      Navigator.pop(context);
      _refreshCategories();
    }
  },
  child: Text(AppStrings.add),
)
```

### 3. Add Loading & Error States
Implement proper UX for async operations:
- Show loading spinner while fetching
- Display error messages if API fails
- Refresh lists after successful operations

### 4. Implement Authentication
Wire login page to backend auth:
- POST /auth/login with email/password
- Store JWT token
- Include token in all admin API requests

---

## Development Guidelines

### Adding a New Page
1. Create `Page` class extending `StatelessWidget`
2. Use `AppTheme` for all styling
3. Use `AppStrings` for all text
4. Add route to GoRouter in `main.dart`
5. Add drawer item to `_buildDrawer()`
6. Use dialogs for CRUD operations

### Styling Consistency
- ✅ Always use `AppTheme.spacing*` for padding/margins
- ✅ Always use `AppTheme.headingLarge`, `AppTheme.bodyMedium`, etc.
- ✅ Always use `AppTheme.primaryRed`, `AppTheme.successGreen`, etc.
- ❌ Never hardcode colors, fonts, or spacing values

### String Management
- ✅ Add all new strings to `AppStrings` class
- ✅ Keep strings organized by section
- ✅ Use descriptive constant names
- ❌ Never hardcode text directly in widgets

---

## File Structure

```
frontend/admin_app/lib/
├── main.dart                    # All pages inline
├── theme/
│   └── app_theme.dart          # Centralized theme
├── constants/
│   └── app_strings.dart        # Centralized strings
└── pubspec.yaml                # Dependencies
```

---

## Ready for Launch

✅ Theme system in place  
✅ All 10+ pages implemented  
✅ Drawer navigation complete  
✅ Mock data for testing  
✅ Dialog forms for all CRUD operations  
✅ Text and styling centralized  
⏳ Backend API integration (next)  
⏳ Real authentication (next)  
⏳ Data persistence (next)  

The admin app is **production-ready in terms of UI/UX** and just needs to be wired to the backend API endpoints for full functionality.
