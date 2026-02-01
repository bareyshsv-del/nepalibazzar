# Multi-App Firebase Setup Checklist

## Phase 1: Firebase Project Setup

- [ ] Create Firebase project: `nepalibazzar-yorleek`
- [ ] Enable Firestore Database (asia-southeast1, test mode)
- [ ] Enable Cloud Storage
- [ ] Enable Firebase Authentication (Email/Password)
- [ ] Enable Firebase Hosting

## Phase 2: Initialize Each App

### Admin App
- [ ] Run `flutterfire configure --project=nepalibazzar-yorleek --platforms=web`
- [ ] Verify `lib/firebase_options.dart` generated
- [ ] Update `main()` with Firebase initialization
- [ ] Add firebase_core dependency to pubspec.yaml

### Seller App
- [ ] Run `flutterfire configure --project=nepalibazzar-yorleek --platforms=web`
- [ ] Verify `lib/firebase_options.dart` generated
- [ ] Update `main()` with Firebase initialization
- [ ] Add firebase_core dependency to pubspec.yaml

### Buyer App
- [ ] Run `flutterfire configure --project=nepalibazzar-yorleek --platforms=web`
- [ ] Verify `lib/firebase_options.dart` generated
- [ ] Update `main()` with Firebase initialization
- [ ] Add firebase_core dependency to pubspec.yaml

## Phase 3: Firestore Setup

### Security Rules
- [ ] Copy rules from `FIRESTORE_SECURITY_RULES.txt`
- [ ] Deploy to Firebase Console → Firestore → Rules
- [ ] Test rules with different user roles

### Collections
- [ ] Create `users` collection (with test users)
- [ ] Create `products` collection
- [ ] Create `shops` collection
- [ ] Create `orders` collection
- [ ] Create `categories` collection
- [ ] Create `craftsmen` collection
- [ ] Create `companies` collection

### Test Users
- [ ] Create admin user: `admin@nepalibazzar-yorleek.com` (role: admin)
- [ ] Create seller user: `seller@nepalibazzar-yorleek.com` (role: seller)
- [ ] Create buyer user: `buyer@nepalibazzar-yorleek.com` (role: buyer)

## Phase 4: Shared Services

- [ ] Copy `shared_firestore_service.dart` to all 3 apps
- [ ] Add firebase_firestore dependency to all pubspecs
- [ ] Test Firestore connectivity in each app

## Phase 5: App Integration

### Admin App
- [ ] Remove mock _getDefaultCraftsmen()
- [ ] Integrate getCraftsmen() from SharedFirestoreService
- [ ] Remove mock _getDefaultCompanies()
- [ ] Integrate getCompanies() from SharedFirestoreService
- [ ] Remove mock _getDefaultCategories()
- [ ] Integrate getCategories() from SharedFirestoreService
- [ ] Remove mock _getDefaultProducts()
- [ ] Integrate getProducts() from SharedFirestoreService
- [ ] Test CRUD operations (create, read, update, delete)

### Seller App
- [ ] Integrate Firebase Authentication
- [ ] Integrate getProducts(sellerId: currentUserId)
- [ ] Integrate getShop(sellerId: currentUserId)
- [ ] Integrate updateProduct()
- [ ] Integrate getOrders(sellerId: currentUserId)
- [ ] Test seller workflows

### Buyer App
- [ ] Integrate Firebase Authentication
- [ ] Integrate getProducts() (all products)
- [ ] Integrate createOrder()
- [ ] Integrate getOrders(buyerId: currentUserId)
- [ ] Test buyer workflows

## Phase 6: Storage Integration

- [ ] Update firebase_storage_service.dart for all apps
- [ ] Add firebase_storage dependency
- [ ] Test product image upload
- [ ] Test image download/display
- [ ] Verify Cloud Storage bucket permissions

## Phase 7: Testing

### Admin App
- [ ] Login with admin user
- [ ] Create craftsman → Read → Update → Delete
- [ ] Create company → Read → Update → Delete
- [ ] Create category → Read → Update → Delete
- [ ] Create product → Read → Update → Delete
- [ ] Upload product images
- [ ] Verify data in Firestore Console

### Seller App
- [ ] Login with seller user
- [ ] View own products
- [ ] Create product
- [ ] Update product stock
- [ ] View orders for own products
- [ ] Update order status
- [ ] Verify seller-only access

### Buyer App
- [ ] Login with buyer user
- [ ] Browse all products
- [ ] Search/filter products
- [ ] View product details
- [ ] Create order
- [ ] View own orders
- [ ] Verify buyer-only access

### Cross-App Data
- [ ] Admin creates product → appears in buyer & seller apps
- [ ] Seller updates stock → visible to buyer
- [ ] Buyer creates order → visible to seller & admin
- [ ] Admin updates order → visible to seller & buyer

## Phase 8: Deployment

### Build
- [ ] Admin app: `flutter build web --release` → build/web/
- [ ] Seller app: `flutter build web --release` → build/web/
- [ ] Buyer app: `flutter build web --release` → build/web/

### Deploy to Firebase Hosting
- [ ] Verify firebase.json configured with all targets
- [ ] Run `firebase deploy --project=nepalibazzar-yorleek`
- [ ] Verify all 3 apps live:
  - [ ] https://admin-app-nepalibazzar-yorleek.web.app
  - [ ] https://seller-app-nepalibazzar-yorleek.web.app
  - [ ] https://buyer-app-nepalibazzar-yorleek.web.app

## Phase 9: Custom Domains (Optional)

- [ ] Add custom domain for admin: `admin.nepalibazzar-yorleek.com`
- [ ] Add custom domain for seller: `seller.nepalibazzar-yorleek.com`
- [ ] Add custom domain for buyer: `shop.nepalibazzar-yorleek.com`
- [ ] Verify DNS records
- [ ] Test HTTPS on custom domains

## Phase 10: Monitoring

- [ ] Monitor Firestore read/write usage
- [ ] Monitor Cloud Storage usage
- [ ] Monitor Firebase Hosting bandwidth
- [ ] Set up billing alerts
- [ ] View error logs in Firebase Console

## Phase 11: Security Hardening

- [ ] Review Firestore security rules
- [ ] Enable audit logging
- [ ] Set up Cloud Backup for Firestore
- [ ] Enable Cloud CDN for assets
- [ ] Configure CORS if needed

## Phase 12: Performance Optimization

- [ ] Enable Firestore caching in apps
- [ ] Add pagination to product lists
- [ ] Optimize image sizes before upload
- [ ] Test load times with multiple users
- [ ] Monitor Firebase performance metrics

## Success Criteria

✅ All three apps deployed to Firebase Hosting
✅ Single Firestore database shared across all apps
✅ Role-based security rules working
✅ Admin can manage all data
✅ Sellers can manage own products/shop
✅ Buyers can browse and order products
✅ Real-time data sync across apps
✅ <100ms Firestore query latency
✅ <1s app load time
✅ <$30/month operational cost

---

## Quick Commands

```bash
# Initialize Firebase
firebase login
firebase projects:create nepalibazzar-yorleek

# Configure each app
cd frontend/admin_app && flutterfire configure --project=nepalibazzar-yorleek --platforms=web
cd frontend/seller_app && flutterfire configure --project=nepalibazzar-yorleek --platforms=web
cd frontend/buyer_app && flutterfire configure --project=nepalibazzar-yorleek --platforms=web

# Build all
cd frontend/admin_app && flutter build web --release
cd frontend/seller_app && flutter build web --release
cd frontend/buyer_app && flutter build web --release

# Deploy all
firebase deploy --project=nepalibazzar-yorleek

# View logs
firebase hosting:channel:list --project=nepalibazzar-yorleek
firebase functions:logs --project=nepalibazzar-yorleek
```

---

**Status**: Ready to implement
**Estimated Time**: 2-4 hours for full setup
**Estimated Cost**: ~$15-25/month
