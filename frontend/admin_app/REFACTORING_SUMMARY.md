# Main.dart Refactoring - Project Structure

## Overview
This document outlines the refactoring of `main.dart` (8357 lines) into a modular, well-organized project structure following Flutter and Dart best practices.

## Architecture Principles Applied

### 1. **Separation of Concerns**
- **Models**: Pure data classes in dedicated files
- **Services**: Business logic and API interactions
- **Config**: Application configuration and constants
- **Pages**: UI screens and full-page widgets
- **Widgets**: Reusable UI components

### 2. **DRY (Don't Repeat Yourself)**
- Common patterns extracted into reusable widgets
- Utility functions centralized in services
- Constants defined in config files

### 3. **Single Responsibility**
- Each file has one primary purpose
- Classes focus on specific functionality
- Clear separation between UI and business logic

### 4. **Scalability**
- Easy to add new features without modifying existing code
- Clear entry points for testing
- Simplified code navigation and maintenance

## Directory Structure

```
lib/
├── main.dart                 # Application entry point (minimal)
├── config/                   # Configuration files
│   ├── config.dart          # Config barrel export
│   ├── firebase_config.dart # Firebase multi-environment config
│   └── app_config.dart      # App constants and settings
├── models/                   # Data models
│   ├── models.dart          # Models barrel export
│   ├── category_model.dart  # Category with hierarchy support
│   ├── craftsman_model.dart # Artisan/craftsperson model
│   ├── company_model.dart   # Company/manufacturer model
│   ├── product_model.dart   # Product model
│   ├── seller_model.dart    # Seller/vendor model
│   ├── seller_models.dart   # Additional seller-related models
│   └── onboarding_model.dart # Onboarding email model
├── services/                 # Business logic and external services
│   ├── services.dart        # Services barrel export
│   ├── firebase_storage_service.dart # Firebase Storage operations
│   └── mock_data_service.dart # Development mock data
├── pages/                    # Full-page UI screens (to be created)
│   ├── pages.dart           # Pages barrel export
│   ├── auth/
│   ├── dashboard/
│   ├── products/
│   ├── categories/
│   ├── craftsmen/
│   ├── companies/
│   └── sellers/
├── widgets/                  # Reusable UI components (to be created)
│   ├── widgets.dart         # Widgets barrel export
│   ├── common/
│   ├── forms/
│   └── dialogs/
├── theme/                    # Theme configuration
│   └── app_theme.dart
├── constants/                # String and other constants
│   └── app_strings.dart
└── routes/                   # Navigation/routing (to be created)
    └── router.dart          # GoRouter configuration
```

## Created Files

### Models (`lib/models/`)

#### `category_model.dart`
- **Purpose**: Represents product categories with hierarchical structure
- **Key Features**:
  - `parentCategoryId` for category hierarchy
  - `imageUrl` for category banners
  - `keywords` and `tags` for search/filtering
  - `copyWith()` for immutable updates
  - Helper methods: `isTopLevel`

#### `craftsman_model.dart`
- **Purpose**: Represents artisans who create products
- **Key Features**:
  - Profile image URL support
  - Specialties list (e.g., "Weaving", "Pottery")
  - Active/inactive status
  - Helper methods: `toString()`

#### `company_model.dart`
- **Purpose**: Represents manufacturing companies
- **Key Features**:
  - Logo URL for company branding
  - Website URL
  - Associated product IDs
  - Active/inactive status

#### `product_model.dart`
- **Purpose**: Represents marketplace products
- **Key Features**:
  - Optional company association
  - Multiple craftsman support
  - Photo management (ordered list)
  - Price formatting (USD)
  - Stock management
  - Helper methods: `coverPhotoUrl`, `hasCompany`, `formattedPrice`

#### `seller_model.dart`
- **Purpose**: Represents marketplace sellers/vendors
- **Key Features**:
  - Verification and approval status
  - Balance management
  - Rating system (1-5 stars)
  - Helper methods: `isApproved`, `hasUsername`, `formattedBalance`

#### `seller_models.dart`
- **Purpose**: Supporting models for seller-related functionality
- **Contents**:
  - `Message`: Admin-seller communication
  - `AdminMessage`: Conversation thread messages
  - `SellerReview`: Customer reviews
  - `SellerActivity`: Activity log entries
  - `PaymentRequest`: Payment management

#### `onboarding_model.dart`
- **Purpose**: Email and onboarding-related data
- **Key Features**:
  - Email generation with templates
  - Static method for generating welcome emails
  - Onboarding workflow support

### Config (`lib/config/`)

#### `firebase_config.dart`
- **Purpose**: Multi-environment Firebase configuration
- **Features**:
  - Development, testing, production environments
  - Runtime environment detection
  - Configuration getters: `getStorageBucket()`, `getProjectId()`
  - Helper methods: `isDevelopment()`, `isProduction()`
  - Compile-time configuration via `--dart-define`

#### `app_config.dart`
- **Purpose**: Application-wide constants and limits
- **Contents**:
  - App metadata (name, version, URLs)
  - Validation rules (length limits)
  - Pagination settings
  - Timeout values
  - File size limits for uploads
  - Support contact information

### Services (`lib/services/`)

#### `firebase_storage_service.dart`
- **Purpose**: Handles all Firebase Storage operations
- **Methods**:
  - `uploadCraftsmanImage()`: Upload craftsman photos
  - `uploadCompanyLogo()`: Upload company logos
  - `uploadCategoryBanner()`: Upload category banners
  - `uploadProductPhotos()`: Bulk upload product photos
  - `deletePhoto()`: Remove photos
  - `reorderPhotos()`: Reorder photo lists
  - `isValidImageSize()`: Validate file sizes
  - `getBucketPath()`: Get storage paths
- **MVP Note**: Currently returns mock URLs; ready for Firebase integration

#### `mock_data_service.dart`
- **Purpose**: Provides mock data for development
- **Methods**:
  - `getDefaultCategories()`: 5 parent + 7 sub-categories
  - `getDefaultCraftsmen()`: 4 sample artisans
  - `getDefaultCompanies()`: 3 sample companies
  - `getDefaultProducts()`: 6 sample products
  - `getDefaultSellers()`: 5 sample vendors
  - `getAdminMessages()`: Message threads
  - `getSellerReviews()`: Customer reviews
  - `getSellerActivities()`: Activity logs
- **Integration**: Use static methods to initialize app state

## Refactoring Benefits

### 1. **Code Organization**
- ✅ 8357 lines in single file → distributed across focused modules
- ✅ Clear file purposes and responsibilities
- ✅ Easy to locate specific functionality

### 2. **Maintainability**
- ✅ Changes isolated to relevant files
- ✅ Reduced merge conflicts in version control
- ✅ Easier code reviews

### 3. **Testability**
- ✅ Models can be tested in isolation
- ✅ Services can be mocked for unit tests
- ✅ Clear dependencies for dependency injection

### 4. **Reusability**
- ✅ Models can be imported in other apps (buyer_app, seller_app)
- ✅ Services can be shared across projects
- ✅ Configuration can be centralized

### 5. **Developer Experience**
- ✅ Faster file navigation
- ✅ Better autocomplete and IDE support
- ✅ Reduced cognitive load per file

## Next Steps (In Progress)

### Immediate
1. **Pages Directory**: Extract all StatelessWidget and StatefulWidget pages
   - Auth pages (LoginPage)
   - Dashboard pages
   - Management pages (Products, Categories, Craftsmen, Companies, Sellers)
   - Detail pages (SellerDetailPage, CraftsmanProfilePage, etc.)

2. **Widgets Directory**: Extract reusable components
   - PhotoUploadWidget
   - Form components
   - Dialog templates
   - Common card layouts

3. **Router Configuration**: Create centralized navigation
   - GoRouter setup
   - Named routes
   - Route guards and redirects

4. **Providers File**: Centralize Riverpod state management
   - Data providers
   - Filtered/sorted data providers
   - State management

5. **Main.dart Cleanup**: Minimize entry point
   - Import organized files
   - Setup router
   - Initialize providers
   - Launch app

### Long-term
- Backend API integration
- Database persistence
- Authentication system
- Real image uploads to Firebase
- Error handling and logging
- Analytics integration

## Import Structure

After refactoring, imports will be organized as:

```dart
// Core Flutter imports
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Project imports - organized by feature
import 'config/config.dart';
import 'models/models.dart';
import 'services/services.dart';
import 'pages/pages.dart';
import 'widgets/widgets.dart';
import 'routes/router.dart';
import 'theme/app_theme.dart';
import 'constants/app_strings.dart';
```

## Best Practices Implemented

1. **Barrel Exports**: Each module has a `.dart` file that exports all internal files
   - Simplifies imports for consumers
   - Easy to add/remove exports as needed

2. **Documentation**: Each class includes:
   - Detailed documentation comments
   - Parameter descriptions
   - Usage examples where applicable
   - Related functionality notes

3. **Immutability**: Models use:
   - `final` fields
   - `const` constructors where possible
   - `copyWith()` for updates
   - Factory constructors for initialization

4. **Type Safety**: 
   - Explicit null safety with `?` and `!`
   - No dynamic types
   - Proper use of generics

5. **Error Handling**:
   - Explicit exception throws with descriptive messages
   - Validation before operations
   - Resource cleanup

6. **Naming Conventions**:
   - Classes: PascalCase
   - Methods/functions: camelCase
   - Constants: camelCase (or UPPER_CASE for true constants)
   - Files: snake_case

## Migration Guide

To continue working with refactored code:

1. **Add imports to pages/widgets**: 
   ```dart
   import 'package:admin_app/models/models.dart';
   import 'package:admin_app/services/services.dart';
   import 'package:admin_app/config/config.dart';
   ```

2. **Use MockDataService instead of _getDefault functions**:
   ```dart
   // Old
   final categories = _getDefaultCategories();
   
   // New
   final categories = MockDataService.getDefaultCategories();
   ```

3. **Access configs from centralized location**:
   ```dart
   // Old
   String bucket = FirebaseConfig._developmentConfig['storageBucket'];
   
   // New
   String bucket = FirebaseConfig.getStorageBucket();
   bool isDev = FirebaseConfig.isDevelopment();
   ```

## File Statistics

- **Total files created**: 15
- **Total lines extracted**: ~2000 (from models, services, config)
- **Remaining in main.dart**: ~6000 (pages, widgets, UI logic)
- **Documentation lines added**: ~300

---

**Last Updated**: January 27, 2026
**Status**: Phase 1-2 Complete (Models, Config, Services)
**Next Phase**: Pages & Widgets Extraction
