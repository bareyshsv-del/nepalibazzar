# Admin App - Complete Page Navigation Guide

## 🗺️ Admin App Site Map

```
/admin/
├── Login (Public)
│   └── /admin/login → AdminLoginPage
├── Setup (Public - first time only)
│   └── /admin/setup-super-admin → SetupSuperAdminPage
├── Admin Registration (Public - with invite code)
│   └── /admin/register?code=xxxxx → AcceptAdminInvitationPage
│
└── Protected Routes (Login Required)
    ├── Dashboard
    │   └── /admin/dashboard → AdminManagementPage
    │
    ├── Product Management
    │   ├── /admin/products → ProductsListPage
    │   ├── /admin/products/create → ProductCreateEditPage (create mode)
    │   └── /admin/products/:id/edit → ProductCreateEditPage (edit mode)
    │
    ├── Category Management
    │   └── /admin/categories → CategoriesPage
    │
    ├── Vendor Management
    │   └── /admin/vendors → VendorManagementPage
    │
    └── Admin Management
        └── /admin/management → AdminManagementPage (Manage Admins)
```

## 📄 Page Descriptions

### Authentication Pages (Public)

#### AdminLoginPage
- **Route**: `/admin/login`
- **Purpose**: Super admin login
- **Fields**: Email, Password
- **Next**: Dashboard on success
- **Features**:
  - Email/Password authentication
  - "Login with Google" button (framework ready)
  - Clear messaging about invitation-only admin creation
  - Link to registration with invitation code

#### SetupSuperAdminPage
- **Route**: `/admin/setup-super-admin`
- **Purpose**: One-time setup of first super admin
- **Fields**: Email, Password, Full Name
- **Conditions**: Only accessible before any admin exists
- **Next**: Login page after setup

#### AcceptAdminInvitationPage
- **Route**: `/admin/register?code=xxxxx`
- **Purpose**: Accept admin invitation and create account
- **Fields**: Invitation Code, Full Name, Password
- **Conditions**: Requires valid 7-day invitation code
- **Next**: Login page after registration

### Dashboard & Management

#### AdminManagementPage (Dashboard)
- **Route**: `/admin/dashboard` or `/admin/management`
- **Purpose**: Manage admin users and roles
- **Tabs**:
  - Admins - List all admin users
  - Invite Admin - Send new admin invitations
  - Roles - View and manage admin roles
- **Features**:
  - List active admins
  - Invite new admins (protected endpoint)
  - View admin roles and permissions
  - Activity logs for admin actions

### Product Management

#### ProductsListPage
- **Route**: `/admin/products`
- **Purpose**: View and manage all products
- **Features**:
  - Search products by name
  - Add new product button
  - Product table: Name | Price | Stock | Status | Actions
  - Edit/Delete actions (TODO: implementation)
  - Empty state with helpful messaging
- **Navigation**:
  - Click "Add Product" → ProductCreateEditPage (create)
  - Click "Edit" → ProductCreateEditPage (edit with ID)
  - Sidebar drawer for quick navigation

#### ProductCreateEditPage
- **Route**: `/admin/products/create` (create mode)
- **Route**: `/admin/products/:id/edit` (edit mode)
- **Purpose**: Create or edit product details
- **Form Fields**:
  - Product Name (required)
  - Description (optional)
  - Price (required)
  - Stock Quantity (optional)
- **Features**:
  - Form validation
  - Loading state during submission
  - Error message display
  - Cancel button returns to list
  - Mode-aware (shows "Create" vs "Update")
- **Navigation**:
  - Save → ProductsListPage
  - Cancel → ProductsListPage

### Category Management

#### CategoriesPage
- **Route**: `/admin/categories`
- **Purpose**: Manage product categories
- **Features**:
  - Search categories
  - Add category dialog
  - Category table: Name | Description | Status | Actions
  - Edit/Delete actions (TODO: implementation)
  - Empty state messaging
- **Dialog Actions**:
  - Add Category (opens form)
  - Delete Category (with confirmation)
- **Navigation**:
  - Sidebar drawer for quick access
  - Back button in AppBar

### Vendor Management

#### VendorManagementPage
- **Route**: `/admin/vendors`
- **Purpose**: Onboard and manage sellers/vendors
- **Features**:
  - Search vendors by name/email
  - Add vendor dialog
  - Vendor table: Name | Email | Phone | Status | Actions
  - Deactivate vendor option
  - Empty state messaging
- **Dialog Actions**:
  - Add Vendor (opens detailed form)
  - Deactivate Vendor (with confirmation)
- **Form Fields** (Add Vendor):
  - Vendor Name (required)
  - Email (required)
  - Phone (optional)
  - Address (optional)
- **Navigation**:
  - Sidebar drawer for quick access
  - Back button in AppBar

## 🧭 Navigation Patterns

### Accessing Pages

#### Via Sidebar Menu (Primary)
Every protected page shows a sidebar with:
```
MANAGEMENT
├── Products
├── Categories
├── Vendors

ADMIN
└── Manage Admins
```
- Tap item → Navigate to page
- Active item highlighted in primary color
- Drawer auto-closes after selection

#### Via GoRouter (Programmatic)
```dart
// Navigate to products list
context.go('/admin/products');

// Navigate to create product
context.go('/admin/products/create');

// Navigate to edit product
context.go('/admin/products/123/edit');

// Navigate to categories
context.go('/admin/categories');

// Navigate to vendors
context.go('/admin/vendors');
```

#### Via AppBar Logout
Every page has logout button in top-right
- Tap profile icon → Select "Logout"
- Clears session → Redirects to login

## 🔐 Authentication Flow

```
User (unauthenticated)
    ↓
/admin/login
    ↓
[Email + Password]
    ↓
/admin/dashboard (AdminManagementPage)
    ↓
[Access all protected routes]
    ↓
[Click Logout]
    ↓
/admin/login (session cleared)
```

## 📱 Page Layout Structure

All protected pages follow this structure:

```
┌─────────────────────────────────────────────┐
│  [Hamburger] Title          [👤 Logout]    │
└─────────────────────────────────────────────┘
┌──────────────┬───────────────────────────────┐
│              │                               │
│  Sidebar     │  Page Content                 │
│  - Products  │  - Search bar (if list page)  │
│  - Category  │  - Add button                 │
│  - Vendors   │  - Data table/form            │
│  - Admins    │  - Empty state (if no data)   │
│              │                               │
└──────────────┴───────────────────────────────┘
```

## 🎨 Visual Indicators

### Page States
- **Loading**: CircularProgressIndicator
- **Error**: Red error box with icon and message
- **Empty**: Icon + helpful message + call-to-action
- **Data**: Table/List with content

### Button States
- **Enabled**: AppColors.primary (active clickable)
- **Disabled**: Grey (during loading/submission)
- **Active**: Primary color for selected items

### Navigation States
- **Active Page**: Menu item highlighted in primary color
- **Inactive**: Menu item in grey

## 🔄 Inter-Page Navigation

```
ProductsListPage
├── [Add Product] → ProductCreateEditPage (create)
├── [Edit action] → ProductCreateEditPage (edit)
└── [Back/Save] → ProductsListPage

ProductCreateEditPage (edit mode)
└── [Cancel/Save] → ProductsListPage

CategoriesPage
├── [Add Category] → Dialog
└── [Delete action] → Confirmation Dialog

VendorManagementPage
├── [Add Vendor] → Dialog
└── [Deactivate action] → Confirmation Dialog

AdminManagementPage (tabs)
├── Admins tab
├── Invite Admin tab
└── Roles tab
```

## 💾 Navigation with State Preservation

### After Login
- Session token stored in SharedPreferences
- Redirect parameter preserved: `/admin/login?redirect=/admin/products`
- After login, user returns to originally requested page

### After Save/Delete
- Confirmation toast shown
- Auto-refresh of list (TODO: implement)
- Return to parent list page

## 🔗 Deep Linking Examples

```
// From external link
admin-app://admin/products
admin-app://admin/products/123/edit
admin-app://admin/categories
admin-app://admin/vendors

// From web
http://localhost:8080/#/admin/products
http://localhost:8080/#/admin/products/create
http://localhost:8080/#/admin/categories
http://localhost:8080/#/admin/vendors
```

## 📋 Current Implementation Status

### ✅ Complete
- Route definitions
- Page UI/UX
- Navigation drawer
- AppBar with logout
- Form layouts
- Empty states
- Search components
- Dialog structures

### 🟡 In Progress
- Backend service integration
- Data binding to pages
- CRUD operations
- Form submissions

### ❌ TODO
- Image upload functionality
- Sorting and pagination
- Advanced filtering
- Bulk operations
- Real-time sync

## 🎯 Quick Navigation Cheat Sheet

| Page | Route | Access |
|------|-------|--------|
| Products | `/admin/products` | Sidebar: Products |
| Add Product | `/admin/products/create` | Products page button |
| Edit Product | `/admin/products/:id/edit` | Products table action |
| Categories | `/admin/categories` | Sidebar: Categories |
| Vendors | `/admin/vendors` | Sidebar: Vendors |
| Admin Mgmt | `/admin/management` | Sidebar: Manage Admins |
| Login | `/admin/login` | Auto-redirect when not auth |
| Logout | (any page) | AppBar profile menu |

## 🚀 Getting Started

1. **Start the app**: `flutter run -d web`
2. **Create super admin**: Visit `/admin/setup-super-admin` (if first time)
3. **Login**: Visit `/admin/login` with super admin credentials
4. **Explore**: Use sidebar to navigate to management pages
5. **Develop**: Implement backend services for each page

Ready to build! 🎉
