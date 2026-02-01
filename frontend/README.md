# Nepali Bazzar - Frontend Apps

## Overview

The Nepali Bazzar frontend consists of three separate Flutter web applications, each optimized for a different user role:

- **Buyer App** - For consumers browsing and purchasing handicrafts
- **Seller App** - For artisans managing products, fulfilling custom requests, and tracking earnings
- **Admin App** - For platform administrators managing sellers, handling disputes, and viewing analytics

## Project Structure

```
frontend/
├── buyer_app/       # Consumer shopping application
├── seller_app/      # Seller/Artisan dashboard
├── admin_app/       # Admin platform management
└── README.md
```

## Getting Started

### Prerequisites
- Flutter 3.0.0+
- Chrome (for running web apps)
- Dart 3.0.0+

### Running the Applications

Each app is a standalone Flutter project that can be run independently.

#### Buyer App
```bash
cd frontend/buyer_app
flutter pub get
flutter run -d chrome
```
Runs on: `http://localhost:7357` (or similar port)

**Features:**
- Browse products by category
- Search functionality
- Product detail pages
- Shopping cart
- Custom request posting
- Order tracking

#### Seller App
```bash
cd frontend/seller_app
flutter pub get
flutter run -d chrome
```

**Features:**
- Dashboard with sales metrics
- Product management (CRUD)
- Respond to custom requests with sealed bids
- Onboarding milestone tracking
- Earnings and payout management

#### Admin App
```bash
cd frontend/admin_app
flutter pub get
flutter run -d chrome
```

**Features:**
- Platform analytics dashboard
- Seller verification and management
- Dispute resolution
- Document review
- Revenue reports and growth metrics

## Architecture

### Each App Has:
- **theme.dart** - Material 3 design system with Nepali color palette
  - Primary: #8B0000 (Deep Nepali Red)
  - Accent: #FFA500 (Saffron)
- **main.dart** - Complete app with routing and pages
- **pubspec.yaml** - Shared dependencies (go_router, riverpod, dio, google_fonts)

### Key Dependencies
```yaml
go_router: ^12.0.0          # Navigation routing
flutter_riverpod: ^2.4.0    # State management
dio: ^5.3.0                 # HTTP client
google_fonts: ^6.1.0        # Typography
```

## Authentication

Currently all apps have demo login pages that bypass authentication. In production:
1. Add Firebase Auth or JWT token management
2. Store auth tokens securely in local storage
3. Add token refresh logic
4. Implement role-based route guards

## API Integration

Each app will connect to the backend API at:
```
https://api.nepali-bazzar.com
```

Update the API base URL in the respective apps:
- Buyer app: Fetch products, submit custom requests
- Seller app: Update products, submit bids, manage earnings
- Admin app: Verify sellers, resolve disputes, generate reports

## Deployment

Each app can be deployed to a separate domain:

1. **Buyer App**: `https://buyer.nepali-bazzar.com`
2. **Seller App**: `https://seller.nepali-bazzar.com`
3. **Admin App**: `https://admin.nepali-bazzar.com`

### Build for Production
```bash
cd <app_name>
flutter build web --release
# Output: build/web/
```

Deploy to Cloud Storage with Cloud CDN:
```bash
gsutil -m cp -r build/web/* gs://your-bucket-<role>/
```

## Common Tasks

### Adding a New Page
1. Create the page widget in `lib/`
2. Add route in `main.dart`
3. Link from navigation

### Styling
- All apps use Poppins font via google_fonts
- Modify color scheme in `theme.dart`
- Material 3 design system automatically applies theme

### State Management
- Use Riverpod providers for global state
- Create providers in respective pages or central file
- Access with `ref.watch()` and `ref.read()`

### API Calls
- Use `dio` package for HTTP requests
- Create service classes for different endpoints
- Handle errors and loading states

## Development Guidelines

1. **Keep apps separate** - Don't share code between apps to maintain independence
2. **Consistent theming** - All three use the same color palette
3. **User-centric design** - Each app focuses only on its role's needs
4. **Simple naming** - Routes and pages are clearly named by functionality

## Next Steps

- [ ] Integrate with backend API
- [ ] Implement real authentication (Firebase/JWT)
- [ ] Add payment gateway for buyer checkout
- [ ] Implement image upload for products and documents
- [ ] Add real-time notifications
- [ ] Performance optimization and PWA features
- [ ] Responsive design refinement
- [ ] Accessibility (WCAG) compliance

## Support

For issues or questions about the Flutter apps, refer to:
- [Flutter Documentation](https://flutter.dev/docs)
- [Go Router Docs](https://pub.dev/packages/go_router)
- [Riverpod Docs](https://riverpod.dev)
