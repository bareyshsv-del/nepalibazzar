# Multi-App Setup: Admin, Seller, Buyer with Shared Firebase

## Overview

Single Firebase project used by three Flutter apps with role-based access control.

---

## Step 1: Create Firebase Project

```bash
npm install -g firebase-tools
firebase login

# Create single Firebase project
firebase projects:create nepalibazzar-yorleek --display-name="Nepali Bazzar"
firebase use nepalibazzar-yorleek
```

---

## Step 2: Enable Firebase Services

In Firebase Console:

1. **Authentication** → Sign-in method → Enable Email/Password
2. **Firestore Database** → Create database (Test mode, asia-southeast1)
3. **Cloud Storage** → Create bucket (default)
4. **Hosting** → (for each app separately)

---

## Step 3: Initialize Each App with Firebase

### Admin App

```bash
cd frontend/admin_app
dart pub global activate flutterfire_cli
flutterfire configure --project=nepalibazzar-yorleek --platforms=web
flutter pub get
```

This generates `lib/firebase_options.dart` with project credentials.

### Buyer App

```bash
cd frontend/buyer_app
flutterfire configure --project=nepalibazzar-yorleek --platforms=web
flutter pub get
```

### Seller App

```bash
cd frontend/seller_app
flutterfire configure --project=nepalibazzar-yorleek --platforms=web
flutter pub get
```

---

## Step 4: Update each main.dart

Add Firebase initialization to all three apps:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp()); // Admin/Seller/BuyerApp
}
```

---

## Step 5: Deploy Firestore Security Rules

In Firebase Console → Firestore → Rules, replace with:

[Copy from: FIRESTORE_SECURITY_RULES.txt](FIRESTORE_SECURITY_RULES.txt)

This file defines:
- **Admin**: Full read/write access
- **Seller**: Read all products, write own products & shop
- **Buyer**: Read all products, create/read own orders
- **Everyone**: Can read categories, craftsmen, companies

---

## Step 6: Create Initial Firestore Collections

In Firebase Console → Firestore, create these collections with sample data:

### Collection: `users`

```
users/{userId}
  - email: "admin@nepalibazzar-yorleek.com"
  - role: "admin"  // or "seller", "buyer"
  - name: "Admin User"
  - createdAt: {timestamp}
```

### Collection: `products`

```
products/{productId}
  - name: "Product Name"
  - price: 5000
  - description: "..."
  - category: "Textiles"
  - sellerId: "seller_uid"
  - photoUrls: ["url1", "url2"]
  - stock: 10
  - createdAt: {timestamp}
```

### Collection: `shops` (for sellers)

```
shops/{shopId}
  - shopName: "My Shop"
  - sellerId: "seller_uid"
  - description: "..."
  - createdAt: {timestamp}
```

### Collection: `orders`

```
orders/{orderId}
  - buyerId: "buyer_uid"
  - sellerId: "seller_uid"
  - productIds: ["prod_1", "prod_2"]
  - totalPrice: 15000
  - status: "pending"  // pending, shipped, delivered
  - createdAt: {timestamp}
```

### Collection: `categories`

```
categories/{categoryId}
  - name: "Textiles"
  - description: "..."
  - createdAt: {timestamp}
```

### Collection: `craftsmen`

```
craftsmen/{craftsmanId}
  - name: "Craftsman Name"
  - specialty: "Weaving"
  - experience: 10
  - rating: 4.8
  - createdAt: {timestamp}
```

### Collection: `companies`

```
companies/{companyId}
  - name: "Company Name"
  - industry: "Handicrafts"
  - region: "Kathmandu"
  - rating: 4.5
  - createdAt: {timestamp}
```

---

## Step 7: Create Test Users

In Firebase Console → Authentication → Users:

Create 3 test accounts:

1. **Admin**
   - Email: `admin@nepalibazzar-yorleek.com`
   - Password: (secure)
   - Then in Firestore `users` collection, create document with role: "admin"

2. **Seller**
   - Email: `seller@nepalibazzar-yorleek.com`
   - Password: (secure)
   - Then in Firestore, create user document with role: "seller"

3. **Buyer**
   - Email: `buyer@nepalibazzar-yorleek.com`
   - Password: (secure)
   - Then in Firestore, create user document with role: "buyer"

---

## Step 8: Integrate Shared Firestore Service

Copy `lib/services/shared_firestore_service.dart` to each app:

```bash
# Create services folder in each app
mkdir frontend/admin_app/lib/services
mkdir frontend/buyer_app/lib/services
mkdir frontend/seller_app/lib/services

# Copy shared service (it's the same for all 3)
cp frontend/shared/lib/services/shared_firestore_service.dart \
   frontend/admin_app/lib/services/

cp frontend/shared/lib/services/shared_firestore_service.dart \
   frontend/buyer_app/lib/services/

cp frontend/shared/lib/services/shared_firestore_service.dart \
   frontend/seller_app/lib/services/
```

Or add to `pubspec.yaml` as a dependency:

```yaml
dependencies:
  shared:
    path: ../shared
```

---

## Step 9: Update App Logic to Use Firestore

### Example: Admin App - Get Craftsmen

**Before** (mock data):
```dart
List<Craftsman> _getDefaultCraftsmen() {
  return [Craftsman(...), Craftsman(...)];
}
```

**After** (Firestore):
```dart
final firestore = SharedFirestoreService();

Future<void> _loadCraftsmen() async {
  final docs = await firestore.getCraftsmen();
  setState(() {
    craftsmen = docs.map(Craftsman.fromJson).toList();
  });
}
```

### Example: Buyer App - Get Products

```dart
final firestore = SharedFirestoreService();

Future<void> _loadProducts() async {
  final docs = await firestore.getProducts();
  setState(() {
    products = docs.map(Product.fromJson).toList();
  });
}
```

### Example: Seller App - Update Product

```dart
final firestore = SharedFirestoreService();

Future<void> _updateProduct(String productId) async {
  await firestore.updateProduct(productId, {
    'name': nameController.text,
    'price': double.parse(priceController.text),
  });
}
```

---

## Step 10: Build and Deploy Each App

### Admin App

```bash
cd frontend/admin_app
flutter build web --release
firebase deploy --only hosting:admin-app
```

### Seller App

```bash
cd frontend/seller_app
flutter build web --release
firebase deploy --only hosting:seller-app
```

### Buyer App

```bash
cd frontend/buyer_app
flutter build web --release
firebase deploy --only hosting:buyer-app
```

Alternatively, use Firebase Hosting configuration:

**firebase.json**:
```json
{
  "hosting": [
    {
      "target": "admin-app",
      "public": "frontend/admin_app/build/web",
      "rewrites": [{"source": "**", "destination": "/index.html"}]
    },
    {
      "target": "seller-app",
      "public": "frontend/seller_app/build/web",
      "rewrites": [{"source": "**", "destination": "/index.html"}]
    },
    {
      "target": "buyer-app",
      "public": "frontend/buyer_app/build/web",
      "rewrites": [{"source": "**", "destination": "/index.html"}]
    }
  ]
}
```

Then deploy all at once:
```bash
firebase deploy
```

---

## Step 11: Set Custom Domains (Optional)

In Firebase Console → Hosting → Custom domains:

- Admin: `admin.nepalibazzar-yorleek.com` → admin-app
- Seller: `seller.nepalibazzar-yorleek.com` → seller-app
- Buyer: `shop.nepalibazzar-yorleek.com` → buyer-app

---

## Step 12: Enable Firebase Hosting on Each App

### Add firebase dependency to each pubspec.yaml

```yaml
dev_dependencies:
  firebase_hosting: ^1.0.0  # For deployment tools
```

### Configure web/index.html

Add Firebase script to `web/index.html` in each app (after flutterfire configure):

```html
<script src="https://www.gstatic.com/firebasejs/9.23.0/firebase-app.js"></script>
<script src="https://www.gstatic.com/firebasejs/9.23.0/firebase-firestore.js"></script>
<script src="https://www.gstatic.com/firebasejs/9.23.0/firebase-auth.js"></script>
<script src="https://www.gstatic.com/firebasejs/9.23.0/firebase-storage.js"></script>
```

---

## Architecture Summary

```
Single Firebase Project: nepalibazzar-yorleek
│
├── Authentication (shared)
│   ├── admin@nepalibazzar-yorleek.com → role: admin
│   ├── seller@nepalibazzar-yorleek.com → role: seller
│   └── buyer@nepalibazzar-yorleek.com → role: buyer
│
├── Firestore Database (shared with security rules)
│   ├── users/ (role-based)
│   ├── products/ (sellers write own, buyers read all)
│   ├── shops/ (sellers write own)
│   ├── orders/ (buyers create, sellers manage)
│   ├── categories/ (admins manage)
│   ├── craftsmen/ (admins manage)
│   └── companies/ (admins manage)
│
├── Cloud Storage (shared)
│   ├── products/ (product images)
│   ├── users/ (profile pictures)
│   └── docs/ (verification documents)
│
└── Hosting
    ├── admin.nepalibazzar-yorleek.com → admin-app
    ├── seller.nepalibazzar-yorleek.com → seller-app
    └── shop.nepalibazzar-yorleek.com → buyer-app
```

---

## Cost Estimation

**Monthly estimate** (all 3 apps using same Firebase project):

- **Firestore**: ~$6-15 (read/write operations)
- **Storage**: ~$5 (100GB storage)
- **Hosting**: ~$1 (3 apps)
- **Auth**: Free (up to 50k users)

**Total**: ~$12-21/month

vs. **3 separate projects**: ~$35-65/month

---

## Troubleshooting

**Issue**: "Permission denied" when accessing Firestore

**Solution**: Check user role in `users` collection matches security rules

**Issue**: Firebase not initializing in Flutter

**Solution**: Ensure `firebase_options.dart` was generated with correct project ID

**Issue**: Products not syncing across apps

**Solution**: All apps must use same Firebase project and `SharedFirestoreService`

---

## Next Steps

1. Create Firebase project and enable services
2. Run flutterfire configure for each app
3. Deploy Firestore security rules
4. Create test users and sample data
5. Integrate SharedFirestoreService in each app
6. Replace mock data with Firestore calls
7. Test all features across apps
8. Deploy to Firebase Hosting

**All three apps now share one database with role-based security!** 🎉
