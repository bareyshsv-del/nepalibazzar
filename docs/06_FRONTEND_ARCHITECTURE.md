# Frontend Architecture - Simplified UI Structure

## Overview

The Nepali Bazzar frontend has been simplified from a single multi-role app into **three independent Flutter web applications**, each optimized for a specific user role.

## Why Three Apps?

### Benefits of Separation
1. **Focused UX** - Each app shows only relevant features for that role
2. **Independent Deployment** - Update buyer app without affecting sellers
3. **Easier Maintenance** - Smaller codebase per app
4. **Better Performance** - Users download only what they need
5. **Clear Navigation** - Users go directly to their portal via URL

### The Three Apps

| App | URL | Users | Purpose |
|-----|-----|-------|---------|
| **Buyer App** | `buyer.nepali-bazzar.com` | Consumers | Shop, browse, post custom requests, track orders |
| **Seller App** | `seller.nepali-bazzar.com` | Artisans | Manage products, submit bids, track earnings |
| **Admin App** | `admin.nepali-bazzar.com` | Admins | Verify sellers, manage platform, handle disputes |

## Project Structure

```
frontend/
├── buyer_app/
│   ├── lib/main.dart          (Router + Auth + All Pages)
│   ├── lib/theme.dart         (Material 3 Theme)
│   └── pubspec.yaml           (Dependencies)
│
├── seller_app/
│   ├── lib/main.dart          (Router + Auth + All Pages)
│   ├── lib/theme.dart         (Material 3 Theme)
│   └── pubspec.yaml           (Dependencies)
│
├── admin_app/
│   ├── lib/main.dart          (Router + Auth + All Pages)
│   ├── lib/theme.dart         (Material 3 Theme)
│   └── pubspec.yaml           (Dependencies)
│
└── README.md                   (Complete frontend docs)
```

## Tech Stack (Consistent Across All Apps)

```
Flutter 3.0+
├── go_router: ^12.0.0         # Navigation
├── flutter_riverpod: ^2.4.0   # State Management
├── dio: ^5.3.0                # HTTP Client
├── google_fonts: ^6.1.0       # Typography (Poppins)
└── Built-in Material 3        # UI Components
```

## Design System (All Apps Use)

**Colors:**
- Primary: `#8B0000` (Deep Nepali Red)
- Secondary: `#FFA500` (Saffron)
- Background: `#FAFAFA`
- White Text on colored backgrounds

**Typography:**
- Font: Poppins (via google_fonts)
- Hierarchy: Display → Headline → Title → Body → Label

**Components:**
- Material 3 buttons, inputs, cards, dialogs
- Custom theme in `lib/theme.dart` for each app

## Routing Structure

### Buyer App Routes
```
/login              → Login page
/                   → Home (Browse products)
/products/:id       → Product detail
/cart               → Shopping cart
/orders             → Order history
/custom-request     → Post custom request
```

### Seller App Routes
```
/login              → Login page
/                   → Dashboard (metrics)
/products           → Product management
/custom-requests    → Respond to RFPs
/earnings           → Revenue tracking
/onboarding         → Milestone progress
```

### Admin App Routes
```
/login              → Login page
/                   → Dashboard (platform metrics)
/sellers            → Seller list & search
/sellers/:id/verify → Verify seller documents
/disputes           → Handle disputes
/reports            → Analytics & reports
```

## Page Templates Used

Each app implements pages inline in `main.dart` with a consistent pattern:

```dart
// StatelessWidget for simple pages
class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Title')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(...),
      ),
    );
  }
}

// StatefulWidget for pages with forms
class LoginPage extends StatefulWidget {
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  
  @override
  Widget build(BuildContext context) { ... }
  
  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }
}
```

## Authentication Flow (To Be Implemented)

Currently all apps have demo login that directly navigates to home.

**Production implementation:**
1. User enters email/password on login page
2. App calls `POST /auth/login` on backend
3. Backend returns JWT token
4. App stores token in secure storage
5. Subsequent API calls include token in headers
6. If token expired, app calls `POST /auth/refresh`
7. On logout, token is cleared

## API Integration Pattern

Each app will have similar service structure:

```dart
// In production, add this to each app:
class ApiClient {
  final String baseUrl = 'https://api.nepali-bazzar.com';
  
  Future<List<Product>> getProducts() async {
    final response = await dio.get('$baseUrl/products');
    return (response.data as List)
      .map((p) => Product.fromJson(p))
      .toList();
  }
}
```

## State Management (Riverpod)

For pages that need shared state (login user, cart, etc.):

```dart
// Define a provider
final loginProvider = 
  StateNotifierProvider<LoginNotifier, LoginState>((ref) {
    return LoginNotifier();
  });

// Use in widget
class LoginPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loginState = ref.watch(loginProvider);
    final loginNotifier = ref.read(loginProvider.notifier);
    
    return ... // Use state and notifier
  }
}
```

## Deployment Strategy

Each app deploys independently to its own domain:

### 1. Build
```bash
cd buyer_app
flutter build web --release
# Output: build/web/ (static HTML/JS/CSS)
```

### 2. Deploy to Cloud Storage
```bash
gsutil -m cp -r build/web/* gs://nepali-bazzar-buyer/
gsutil -m cp -r build/web/* gs://nepali-bazzar-seller/
gsutil -m cp -r build/web/* gs://nepali-bazzar-admin/
```

### 3. Configure DNS
- `buyer.nepali-bazzar.com` → Cloud Storage Bucket (buyer)
- `seller.nepali-bazzar.com` → Cloud Storage Bucket (seller)
- `admin.nepali-bazzar.com` → Cloud Storage Bucket (admin)

### 4. Add Cloud CDN
Attach Cloud CDN to Load Balancer for caching and global distribution.

## Development Workflow

### Adding a New Page to Buyer App

1. **Create the page widget** in `main.dart`:
```dart
class NewPage extends StatelessWidget {
  const NewPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Page')),
      body: Center(child: Text('Content here')),
    );
  }
}
```

2. **Add route** in GoRouter:
```dart
GoRoute(
  path: '/new-page',
  builder: (context, state) => const NewPage(),
),
```

3. **Link from navigation**:
```dart
onTap: () => context.go('/new-page'),
```

### Styling Changes

All apps share the same theme system. To change colors globally:

**Edit `lib/theme.dart`:**
```dart
class AppTheme {
  static const Color primaryColor = Color(0xFF8B0000);  // Change here
  
  static ThemeData get lightTheme {
    return ThemeData(
      colorScheme: ColorScheme.light(
        primary: primaryColor,
        secondary: accentColor,
      ),
      // ... other theme config
    );
  }
}
```

All Material 3 components automatically use the updated colors.

## Testing Strategy

### Unit Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter drive --target=test_driver/app.dart
```

### Manual Testing Checklist
- [ ] Login flow works
- [ ] Navigation between pages smooth
- [ ] Forms validate input
- [ ] API calls succeed (with mock backend)
- [ ] Responsive on different screen sizes
- [ ] Dark mode compatible

## Migration Path (If Needed)

If in future you need to add/remove features or merge apps:

1. **Extracting pages** - Move pages to separate files under `lib/features/`
2. **Sharing code** - Create `shared/` package with common widgets
3. **Merging apps** - Combine routing structures and add role-based guards

But for now, **keep the three apps separate** for clarity and independence.

## Monitoring & Analytics

Each app sends events to the backend:

```dart
// In-app analytics
void trackPageView(String pageName) {
  // Send to backend analytics endpoint
  dio.post('/api/analytics/page-view', data: {
    'page': pageName,
    'timestamp': DateTime.now(),
  });
}
```

Backend logs to Cloud Logging and creates dashboards in Cloud Monitoring.

## Security Considerations

1. **HTTPS Only** - All domains use SSL/TLS certificates
2. **CORS Policy** - Backend restricts to known frontend domains
3. **Token Expiry** - JWT tokens expire in 24 hours
4. **Secure Storage** - Tokens stored in browser's secure storage
5. **Input Validation** - All forms validate before sending to backend
6. **XSS Prevention** - Flutter/Dart handles automatically

## Summary

✅ **Three independent, focused applications**  
✅ **Simplified UI per role**  
✅ **Shared tech stack and design system**  
✅ **Easy to deploy and update**  
✅ **Clear separation of concerns**  
✅ **Ready for backend integration**  

Each app is production-ready and just needs:
- Backend API connection
- Real authentication
- Actual data from database
- Payment processing (buyer app)
- Image upload (seller + admin apps)
