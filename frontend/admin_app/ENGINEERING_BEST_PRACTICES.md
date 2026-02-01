# Flutter Admin App - Engineering Best Practices

## Overview
This guide documents the engineering principles and best practices applied to the nepalibazzar-yorleek Admin app refactoring.

## Core Principles

### 1. Separation of Concerns (SoC)

**Definition**: Each component should have a single, well-defined responsibility.

**Implementation**:
```
lib/
├── models/    → Pure data representation
├── services/  → Business logic & external integrations
├── config/    → Configuration & constants
├── pages/     → UI screens & user interaction
├── widgets/   → Reusable UI components
└── routes/    → Navigation & routing
```

**Benefits**:
- ✅ Easy to locate functionality
- ✅ Simplified testing
- ✅ Reduced merge conflicts
- ✅ Clear code ownership

### 2. Don't Repeat Yourself (DRY)

**Pattern**: Extract common functionality into reusable components.

**Example - Before (Repetitive)**:
```dart
// In ProductPage
Future<String> uploadProductImage(String productId, String filePath) async {
  // 10 lines of upload logic
}

// In CraftsmanPage  
Future<String> uploadCraftsmanImage(String craftsmanId, String filePath) async {
  // Same 10 lines of upload logic
}
```

**Example - After (DRY)**:
```dart
// In firebase_storage_service.dart
class FirebaseStorageService {
  static Future<String> uploadProductImage(...) { ... }
  static Future<String> uploadCraftsmanImage(...) { ... }
}

// In both pages
final url = await FirebaseStorageService.uploadProductImage(...);
```

### 3. Single Responsibility Principle (SRP)

**Rule**: A class should have only one reason to change.

**Good Example**:
```dart
// Category model - Only represents category data
class Category {
  final String id;
  final String name;
  // ... minimal fields needed to represent a category
  
  // Only methods needed for data representation
  Category copyWith(...) { ... }
}
```

**Bad Example**:
```dart
// Category doing too much
class Category {
  // Data
  final String id;
  
  // Business logic
  Future<void> save() { ... }
  Future<void> delete() { ... }
  Future<List<Product>> getProducts() { ... }
}
```

### 4. Dependency Injection

**Pattern**: Pass dependencies explicitly rather than creating them internally.

**Implementation**:
```dart
// Good - Constructor injection
class ProductService {
  final FirebaseStorageService storageService;
  
  ProductService(this.storageService);
  
  Future<void> uploadProduct(...) {
    await storageService.uploadProductPhotos(...);
  }
}

// Usage
final service = ProductService(FirebaseStorageService());
```

### 5. Immutability

**Pattern**: Make objects immutable where possible.

**Implementation** - Models use:

```dart
class Product {
  // All fields are final
  final String id;
  final String name;
  final double price;
  
  // Const constructor for compile-time immutability
  const Product({
    required this.id,
    required this.name,
    required this.price,
  });
  
  // For updates, use copyWith instead of mutation
  Product copyWith({
    String? id,
    String? name,
    double? price,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
    );
  }
}
```

**Benefits**:
- ✅ Thread-safe
- ✅ Predictable behavior
- ✅ Easier to test
- ✅ Better performance with Riverpod state management

## Architecture Patterns

### 1. Barrel Exports

**Purpose**: Simplify imports by grouping related files.

**Implementation**:
```dart
// lib/models/models.dart
export 'category_model.dart';
export 'product_model.dart';
export 'craftsman_model.dart';
// ... others

// Usage
import 'models/models.dart';  // Get all models at once
```

**Benefits**:
- ✅ Cleaner imports
- ✅ Easy to add/remove exports
- ✅ Encapsulation

### 2. Factory Constructors

**Purpose**: Provide alternative ways to create instances.

**Implementation**:
```dart
class Category {
  const Category({...});
  
  // For creating empty category
  factory Category.empty() {
    return Category(
      id: '',
      name: '',
      // ... default values
    );
  }
}

// Usage
final newCategory = Category.empty();  // Clear intent
```

### 3. Helper Methods

**Purpose**: Encapsulate calculated values.

**Implementation**:
```dart
class Product {
  final List<String> photoUrls;
  final int coverPhotoIndex;
  
  // Helper method - calculated property
  String? get coverPhotoUrl =>
      photoUrls.isNotEmpty && coverPhotoIndex < photoUrls.length
          ? photoUrls[coverPhotoIndex]
          : null;
  
  // Helper method - boolean flag
  bool get hasPhotos => photoUrls.isNotEmpty;
  
  // Helper method - formatted value
  String get formattedPrice => '\$${price.toStringAsFixed(2)}';
}

// Usage
print(product.coverPhotoUrl);   // Self-documenting
print(product.formattedPrice);  // Clear intent
```

### 4. Configuration Management

**Pattern**: Centralized configuration with environment support.

**Implementation**:
```dart
// config/firebase_config.dart
class FirebaseConfig {
  static const String environment = 
    String.fromEnvironment('ENVIRONMENT', defaultValue: 'development');
  
  static Map<String, dynamic> getConfig() {
    switch (environment) {
      case 'production':
        return _productionConfig;
      case 'testing':
        return _testingConfig;
      default:
        return _developmentConfig;
    }
  }
}

// Run with: flutter run --dart-define=ENVIRONMENT=production
```

**Benefits**:
- ✅ Single source of truth
- ✅ Environment-specific behavior
- ✅ Easy to add new configurations

## Code Organization Guidelines

### File Naming Conventions

```dart
// Models: noun + _model.dart
category_model.dart      ✅
product_model.dart       ✅
categoryModel.dart       ❌ (wrong convention)

// Services: noun + _service.dart
firebase_storage_service.dart   ✅
mock_data_service.dart          ✅
firebaseStorageService.dart     ❌ (wrong convention)

// Pages: noun + _page.dart
products_page.dart              ✅
seller_detail_page.dart         ✅
seller_detail.dart              ❌ (missing 'page')

// Widgets: descriptive + _widget.dart
photo_upload_widget.dart        ✅
product_card_widget.dart        ✅
photo_uploader.dart             ❌ (missing 'widget')
```

### Import Organization

```dart
// 1. Dart imports
import 'dart:async';
import 'dart:convert';

// 2. Package imports
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 3. Relative imports (organized by depth)
import '../models/models.dart';
import '../services/services.dart';
import 'category_list_widget.dart';

// 4. Part/part of (rarely used)
// part 'file.dart';
```

## Documentation Standards

### Class Documentation

```dart
/// [ClassName] does [description].
/// 
/// This class is responsible for [specific responsibility].
/// 
/// Example usage:
/// ```dart
/// final product = Product(
///   id: 'prod_1',
///   name: 'Handwoven Shawl',
/// );
/// ```
///
/// See also:
/// - [RelatedClass]: For related functionality
class MyClass {
  /// Brief description of field
  final String field1;
}
```

### Method Documentation

```dart
/// Brief description of what method does.
///
/// More detailed explanation if needed.
///
/// Parameters:
/// - [param1]: Description of param1
/// - [param2]: Description of param2 (default: [defaultValue])
///
/// Returns: Description of return value
///
/// Throws: [CustomException] if something goes wrong
Future<String> uploadImage({
  required String id,
  required String filePath,
}) async {
  // implementation
}
```

## Testing Strategies

### 1. Unit Testing Models

```dart
test('Product.copyWith updates fields correctly', () {
  final original = Product(
    id: 'prod_1',
    name: 'Original',
    price: 100.0,
  );
  
  final updated = original.copyWith(name: 'Updated', price: 200.0);
  
  expect(updated.id, 'prod_1');  // Unchanged
  expect(updated.name, 'Updated');
  expect(updated.price, 200.0);
});
```

### 2. Mock Services

```dart
// In tests
class MockFirebaseStorageService extends Fake 
    implements FirebaseStorageService {
  @override
  Future<String> uploadProductImage(...) async {
    return 'mock_url.jpg';
  }
}

test('ProductService uploads image', () async {
  final service = ProductService(MockFirebaseStorageService());
  final url = await service.uploadProduct(...);
  expect(url, 'mock_url.jpg');
});
```

## Error Handling

### Good Practices

```dart
// ✅ Specific exceptions with context
class UploadException implements Exception {
  final String message;
  final String? imageId;
  
  UploadException(this.message, {this.imageId});
  
  @override
  String toString() => 'Upload failed: $message (ID: $imageId)';
}

// ✅ Throw with context
Future<String> uploadImage(...) async {
  try {
    // upload logic
  } catch (e) {
    throw UploadException(
      'Failed to upload image: ${e.toString()}',
      imageId: imageId,
    );
  }
}

// ❌ Avoid generic exceptions
throw Exception('Error');  // Too vague
throw 'Error';              // Not an Exception
```

## Performance Considerations

### 1. Lazy Loading

```dart
// Don't load all data at once
final allProducts = <Product>[];  // ❌ Too much memory

// Use pagination/streaming
Stream<List<Product>> getProducts(int page) async* {
  final products = await fetchProductsPage(page);
  yield products;
}
```

### 2. List Reordering

```dart
// Efficient reordering (from FirebaseStorageService)
static List<String> reorderPhotos({
  required List<String> photoUrls,
  required int oldIndex,
  required int newIndex,
}) {
  final newList = List<String>.from(photoUrls);  // Copy once
  final item = newList.removeAt(oldIndex);       // O(n)
  newList.insert(newIndex, item);                // O(n)
  return newList;
}
```

### 3. Const Constructors

```dart
// ✅ Use const where possible (saves memory)
const Product(
  id: 'prod_1',
  name: 'Shawl',
  // ...
);

// ❌ Avoid creating new instances unnecessarily
Product(id: 'prod_1', name: 'Shawl', ...);
Product(id: 'prod_1', name: 'Shawl', ...);  // Different objects, same data
```

## Common Anti-Patterns to Avoid

### 1. God Class

```dart
// ❌ Bad - Class doing too much
class AdminService {
  Future<void> uploadImage() { ... }
  Future<void> sendEmail() { ... }
  Future<void> calculateMetrics() { ... }
  Future<void> generateReport() { ... }
}

// ✅ Good - Single responsibility
class ImageUploadService { ... }
class EmailService { ... }
class AnalyticsService { ... }
class ReportService { ... }
```

### 2. Tight Coupling

```dart
// ❌ Bad - Tightly coupled
class ProductService {
  final storage = FirebaseStorage.instance;  // Hard to test
  
  Future<void> upload() async {
    // Uses storage directly
  }
}

// ✅ Good - Loosely coupled
class ProductService {
  final StorageService storage;
  
  ProductService(this.storage);  // Injected
}
```

### 3. Null Misuse

```dart
// ❌ Bad - Unsafe null handling
String? name;
print(name.length);  // Runtime error if name is null

// ✅ Good - Safe null handling
String? name;
print(name?.length ?? 0);  // Safe, defaults to 0
print(name!.length);       // Only if certain it's non-null
```

## Scalability Checklist

- [ ] Models are immutable (use final, const, copyWith)
- [ ] Services are stateless (can be singletons)
- [ ] Configuration is centralized
- [ ] No hardcoded values (use constants)
- [ ] Clear separation between UI and business logic
- [ ] Reusable components in widgets directory
- [ ] Consistent naming conventions
- [ ] Comprehensive documentation
- [ ] Error handling in place
- [ ] Ready for testing framework integration

---

**Last Updated**: January 27, 2026
**Audience**: Development Team
**Status**: Active Reference Document
