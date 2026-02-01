# Centralized Theme & Strings System

## Overview

All three nepalibazzar-yorleek apps (buyer, seller, admin) now use a **centralized theme and strings system**. This ensures:

✅ **Consistency** across all apps - same colors, fonts, spacing everywhere  
✅ **Maintainability** - change theme in one place, applies everywhere  
✅ **Language Ready** - all user text in one file for easy translation  
✅ **No Inline Styling** - all visual constants come from `AppTheme`  

---

## File Structure

### Theme Files
Each app has a centralized theme in:
```
lib/
├── theme/
│   └── app_theme.dart         # All colors, spacing, text styles, theme
```

### Strings Files
Each app has centralized text in:
```
lib/
├── constants/
│   └── app_strings.dart       # All user-facing text (translatable)
```

---

## AppTheme Class Structure

### Colors
```dart
// Brand Colors
static const Color primaryRed = Color(0xFF8B0000);      // Main brand color
static const Color secondaryOrange = Color(0xFFFFA500); // Accent color
static const Color accentGold = Color(0xFFD4AF37);      // Tertiary

// Neutral Colors
static const Color darkGrey = Color(0xFF2C2C2C);
static const Color mediumGrey = Color(0xFF666666);
static const Color lightGrey = Color(0xFFF5F5F5);
static const Color white = Color(0xFFFFFFFF);
static const Color black = Color(0xFF000000);

// Status Colors
static const Color successGreen = Color(0xFF4CAF50);
static const Color warningYellow = Color(0xFFFFC107);
static const Color errorRed = Color(0xFFE53935);
static const Color infoBluey = Color(0xFF2196F3);
```

### Spacing (8pt Grid System)
```dart
static const double spacing4 = 4.0;
static const double spacing8 = 8.0;
static const double spacing12 = 12.0;
static const double spacing16 = 16.0;
static const double spacing20 = 20.0;
static const double spacing24 = 24.0;
static const double spacing32 = 32.0;
static const double spacing48 = 48.0;
```

### Text Styles (All Poppins Font)
```dart
// Headings
static TextStyle get displayLarge        // 32px, bold
static TextStyle get displayMedium       // 28px, bold
static TextStyle get headingLarge        // 24px, bold
static TextStyle get headingMedium       // 20px, w600
static TextStyle get headingSmall        // 18px, w600

// Body Text
static TextStyle get bodyLarge           // 16px, normal
static TextStyle get bodyMedium          // 14px, normal
static TextStyle get bodySmall           // 12px, normal

// Buttons & Labels
static TextStyle get buttonText          // 16px, w600, white
static TextStyle get buttonTextSmall     // 14px, w600, white
static TextStyle get labelLarge          // 14px, w500
static TextStyle get labelMedium         // 12px, w500
static TextStyle get labelSmall          // 11px, w500
```

### Material 3 Theme
```dart
static ThemeData get lightTheme {
  // Includes:
  // - Color scheme (primary, secondary, surface, error, etc.)
  // - Text theme (all styles above)
  // - AppBar theme
  // - Button themes (elevated, outlined, text)
  // - Input field theme
  // - Card theme
  // - Divider, Drawer, ListTile themes
  // - Icon theme
  // - Chip theme
}
```

---

## AppStrings Class Structure

All user-facing text is organized by section:

```dart
// APP LABELS
static const String appName = 'Nepali Bazzar';
static const String appTitle = 'Nepali Bazzar - Admin';

// AUTHENTICATION
static const String adminLogin = 'Admin Login';
static const String adminEmail = 'Admin Email';
static const String password = 'Password';

// NAVIGATION
static const String dashboard = 'Dashboard';
static const String sellers = 'Sellers';
static const String categories = 'Categories';

// PAGE-SPECIFIC STRINGS
static const String platformMetrics = 'Platform Metrics';
static const String businessInfo = 'Business Information';
// ... etc
```

**Each app has its own AppStrings class** with app-specific text (buyer, seller, admin strings are different).

---

## Usage Examples

### Using Theme

❌ **BEFORE (Inline styling - BAD)**
```dart
Text(
  'Dashboard',
  style: TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: Color(0xFF2C2C2C),
    fontFamily: 'Poppins',
  ),
)
```

✅ **AFTER (Using AppTheme - GOOD)**
```dart
import 'theme/app_theme.dart';

Text(
  'Dashboard',
  style: AppTheme.headingLarge,
)
```

### Using Spacing

❌ **BEFORE (Magic numbers - BAD)**
```dart
Padding(
  padding: const EdgeInsets.all(16),
  child: Column(
    children: [
      SizedBox(height: 24),
      Text('Hello'),
      SizedBox(height: 12),
    ],
  ),
)
```

✅ **AFTER (Using AppTheme spacing - GOOD)**
```dart
import 'theme/app_theme.dart';

Padding(
  padding: const EdgeInsets.all(AppTheme.spacing16),
  child: Column(
    children: [
      SizedBox(height: AppTheme.spacing24),
      Text('Hello'),
      SizedBox(height: AppTheme.spacing12),
    ],
  ),
)
```

### Using Colors

❌ **BEFORE (Hardcoded hex - BAD)**
```dart
Container(
  color: Color(0xFF8B0000),
  child: Text('Button'),
)
```

✅ **AFTER (Using AppTheme colors - GOOD)**
```dart
import 'theme/app_theme.dart';

Container(
  color: AppTheme.primaryRed,
  child: Text('Button'),
)
```

### Using Strings

❌ **BEFORE (Hardcoded text - BAD)**
```dart
AppBar(
  title: Text('Admin Login'),
)
```

✅ **AFTER (Using AppStrings - GOOD)**
```dart
import 'constants/app_strings.dart';

AppBar(
  title: Text(AppStrings.adminLogin),
)
```

---

## Adding New Elements

### Adding a New Text Style

If you need a new text style (e.g., caption):

```dart
// In app_theme.dart

static TextStyle get captionLarge => GoogleFonts.poppins(
  fontSize: 13,
  fontWeight: FontWeight.w500,
  color: mediumGrey,
  height: 1.4,
);
```

Then use it everywhere:
```dart
Text('Photo by John Doe', style: AppTheme.captionLarge)
```

### Adding a New Color

```dart
// In app_theme.dart
static const Color brandPurple = Color(0xFF6A4C93);

// Use everywhere:
Container(color: AppTheme.brandPurple)
```

### Adding New Strings

For the admin app, add to `admin_app/lib/constants/app_strings.dart`:

```dart
// CATEGORIES MANAGEMENT (new section)
static const String categoriesManagement = 'Categories Management';
static const String addCategory = 'Add Category';
static const String categoryName = 'Category Name';
```

Then use:
```dart
import 'constants/app_strings.dart';

AppBar(title: Text(AppStrings.categoriesManagement))
```

---

## Language Translation (Future)

All strings are centralized, making translation simple:

1. Create a new file: `lib/constants/app_strings_ne.dart` for Nepali
2. Copy structure from `app_strings.dart`
3. Translate all strings to Nepali
4. Create a localization service to switch between languages:

```dart
// Future implementation example
class AppLocalization {
  static bool isNepali = false;
  
  static String get adminLogin {
    return isNepali 
      ? AppStringsNe.adminLogin 
      : AppStrings.adminLogin;
  }
}
```

---

## Best Practices

### ✅ DO:
- Always import `theme/app_theme.dart` for styling
- Always import `constants/app_strings.dart` for text
- Use predefined styles (never create new TextStyle inline)
- Use predefined colors (never hardcode Color())
- Use predefined spacing (never use magic numbers)
- Update AppTheme/AppStrings when design changes

### ❌ DON'T:
- Hardcode colors: `Color(0xFF8B0000)`
- Inline text styles: `TextStyle(fontSize: 24, ...)`
- Magic numbers for spacing: `SizedBox(height: 24)`
- Hardcode user text: `Text('Login')`
- Use different font families: Always use Poppins

---

## Maintaining Consistency

To keep the apps consistent:

1. **Same AppTheme** in all three apps (buyer, seller, admin)
2. **Different AppStrings** for each app (role-specific text)
3. **Never style inline** - everything comes from AppTheme
4. **Never hardcode text** - everything comes from AppStrings

---

## File Locations

```
frontend/
├── admin_app/
│   └── lib/
│       ├── theme/
│       │   └── app_theme.dart
│       ├── constants/
│       │   └── app_strings.dart
│       └── main.dart (imports both)
│
├── buyer_app/
│   └── lib/
│       ├── theme/
│       │   └── app_theme.dart
│       ├── constants/
│       │   └── app_strings.dart
│       └── main.dart
│
└── seller_app/
    └── lib/
        ├── theme/
        │   └── app_theme.dart
        ├── constants/
        │   └── app_strings.dart
        └── main.dart
```

---

## Summary

✨ **One theme system** for visual consistency  
📝 **One strings file per app** for easy translation  
🎨 **No inline styling** - everything is centralized  
🔄 **Easy to update** - change in one place, applies everywhere  

This is a production-ready approach used by major apps (Flutter Gallery, Google's apps, etc.).
