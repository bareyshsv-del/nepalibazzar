# Nepali Bazzar - Quick Start Guide

## Three Separate Flutter Web Apps

The platform has been simplified into three independent Flutter web applications, one for each user role:

### 1. Buyer App
**Location:** `frontend/buyer_app/`

Browse and purchase Nepali handicrafts, post custom requests, track orders.

```bash
cd frontend/buyer_app
flutter pub get
flutter run -d chrome
```

**Key Pages:**
- Login
- Home (Product Browse & Categories)
- Product Detail
- Shopping Cart
- Orders
- Custom Request Form

---

### 2. Seller App
**Location:** `frontend/seller_app/`

Manage products, respond to custom requests, track earnings and onboarding progress.

```bash
cd frontend/seller_app
flutter pub get
flutter run -d chrome
```

**Key Pages:**
- Login
- Dashboard (Sales Metrics)
- My Products (CRUD)
- Custom Requests (Bid Submission)
- Earnings & Payouts
- Onboarding Progress

---

### 3. Admin App
**Location:** `frontend/admin_app/`

Manage platform, verify sellers, handle disputes, view analytics.

```bash
cd frontend/admin_app
flutter pub get
flutter run -d chrome
```

**Key Pages:**
- Login
- Dashboard (Platform Metrics)
- Sellers Management (List & Verify)
- Seller Verification Form
- Disputes
- Reports & Analytics

---

## Common Setup

All three apps use:
- **Theme**: Material 3 with Nepali color palette (Red #8B0000, Saffron #FFA500)
- **Routing**: GoRouter for clean navigation
- **State**: Riverpod for state management
- **HTTP**: Dio for API calls

### Update Dependencies
```bash
# Run in any app directory
flutter pub get
```

### Run in Development
```bash
flutter run -d chrome    # Web
flutter run -d android   # Mobile (if configured)
```

### Build for Production
```bash
flutter build web --release
# Output in: build/web/
```

---

## Backend Integration

All three apps will call the same backend API:

```
https://api.nepali-bazzar.com
```

Update the API base URL in each app's HTTP service as needed.

**Backend Location:** `backend/cmd/server/main.go`

---

## Deployment

Each app deploys independently:

1. **Buyer App** → `https://buyer.nepali-bazzar.com`
2. **Seller App** → `https://seller.nepali-bazzar.com`
3. **Admin App** → `https://admin.nepali-bazzar.com`

Deploy to Google Cloud:
```bash
# Build
flutter build web --release

# Deploy to Cloud Storage
gsutil -m cp -r build/web/* gs://nepali-bazzar-buyer/
```

---

## Next Steps

- [ ] Connect each app to backend API endpoints
- [ ] Implement proper authentication (Firebase/JWT)
- [ ] Add real product/seller data
- [ ] Set up payment processing (Stripe)
- [ ] Test seller onboarding workflow
- [ ] Configure Admin verification process
- [ ] Deploy to Cloud Run/Cloud Storage
- [ ] Set up monitoring and logging

---

## Architecture Benefits

✅ **Separation of Concerns** - Each app focuses on one role  
✅ **Independent Deployment** - Update apps without affecting others  
✅ **Simplified Maintenance** - Easier to debug and test specific features  
✅ **Better Performance** - Smaller apps, faster load times  
✅ **Clear Navigation** - Users go directly to their portal  

---

## File Structure (Each App)

```
app/
├── lib/
│   ├── main.dart         # Router + App shell + All pages
│   ├── theme.dart        # Material 3 theme
│   └── (pages inline in main.dart for simplicity)
├── web/
│   ├── index.html
│   └── (Flutter web files)
├── pubspec.yaml          # Dependencies
└── flutter_version       # Version info
```

For larger apps, refactor pages into separate files under `lib/features/`.

---

## Common Commands

```bash
# Get dependencies
flutter pub get

# Run on Chrome
flutter run -d chrome

# Run on Firefox
flutter run -d firefox

# Build web release
flutter build web --release

# Clean and rebuild
flutter clean && flutter pub get && flutter run -d chrome

# Hot reload (press 'r' in terminal during flutter run)
# Hot restart (press 'R' in terminal during flutter run)
```

---

## Troubleshooting

**Q: Chrome not found**  
A: Install Chrome or use `flutter run -d firefox`

**Q: Pub get fails**  
A: Run `flutter clean` then `flutter pub get`

**Q: Port already in use**  
A: Flutter auto-assigns ports; see terminal output for URL

**Q: Changes not showing**  
A: Use hot reload (r) or hot restart (R) in the terminal

---

## Support & Documentation

- [Flutter Docs](https://flutter.dev/docs)
- [Go Router](https://pub.dev/packages/go_router)
- [Riverpod](https://riverpod.dev)
- [Material 3](https://m3.material.io/)

**Backend API Docs:** See `backend/docs/02_API_SPECIFICATION.md`
