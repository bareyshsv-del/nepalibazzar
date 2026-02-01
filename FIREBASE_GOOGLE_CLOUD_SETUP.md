# Firebase & Google Cloud Setup for Nepali Bazzar Admin App

## Overview

This guide sets up the admin app to use:
- **Firebase Authentication** - Admin login
- **Firestore** - Real-time data (Craftsmen, Companies, Categories, Products)
- **Firebase Storage** - Product photos
- **Cloud Run** - Go backend API (optional, for complex operations)
- **Cloud SQL** - Transactional database

---

## Step 1: Create Firebase Project

### 1.1 Create Project in Firebase Console

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click "Create Project"
3. Enter project name: `nepalibazzar-yorleek`
4. Select region: Asia (any)
5. Enable Google Analytics (optional)
6. Click "Create"

### 1.2 Get Project Configuration

In Firebase Console → Project Settings:

```json
{
  "apiKey": "AIzaSy...",
  "authDomain": "nepalibazzar-yorleek-XXXXX.firebaseapp.com",
  "projectId": "nepalibazzar-yorleek-XXXXX",
  "storageBucket": "nepalibazzar-yorleek-XXXXX.appspot.com",
  "messagingSenderId": "123456789",
  "appId": "1:123456789:web:abc123..."
}
```

Save this for later - we'll add it to the Flutter app.

### 1.3 Enable Services

In Firebase Console, enable:

1. **Authentication** → Sign in method → Email/Password
2. **Firestore Database** → Create database
   - Start in test mode (for development)
   - Location: asia-southeast1
3. **Storage** → Create bucket
   - Default: gs://nepalibazzar-yorleek-XXXXX.appspot.com
4. **Hosting** → (optional, for web deployment)

---

## Step 2: Update Flutter App Configuration

### 2.1 Add Firebase Dependencies

In `frontend/admin_app/pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  firebase_core: ^2.24.0
  firebase_auth: ^4.15.0
  firebase_firestore: ^4.14.0
  firebase_storage: ^11.5.0
  cloud_firestore: ^4.14.0
  # ... existing dependencies
```

Run:
```bash
cd frontend/admin_app
flutter pub get
```

### 2.2 Update main.dart - Firebase Initialization

Add to top of main.dart:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const MyApp());
}
```

### 2.3 Create firebase_options.dart

In `frontend/admin_app/lib/`:

```dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions has not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions has not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions has not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions platform $defaultTargetPlatform is not yet supported.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: '1:YOUR_APP_ID:web:YOUR_WEB_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'nepalibazzar-yorleek-XXXXX',
    authDomain: 'nepalibazzar-yorleek-XXXXX.firebaseapp.com',
    storageBucket: 'nepalibazzar-yorleek-XXXXX.appspot.com',
    measurementId: 'G-XXXXXXXXXX',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: '1:YOUR_APP_ID:android:YOUR_ANDROID_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'nepalibazzar-yorleek-XXXXX',
    storageBucket: 'nepalibazzar-yorleek-XXXXX.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: '1:YOUR_APP_ID:ios:YOUR_IOS_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'nepalibazzar-yorleek-XXXXX',
    storageBucket: 'nepalibazzar-yorleek-XXXXX.appspot.com',
  );
}
```

---

## Step 3: Firestore Database Setup

### 3.1 Create Firestore Collections

In Firebase Console → Firestore Database, create collections:

#### Collection: `craftsmen`
Document ID: `doc_001`
```json
{
  "id": "doc_001",
  "name": "Rajesh Kumar",
  "specialty": "Pashmina Weaving",
  "experience": 15,
  "region": "Kathmandu",
  "rating": 4.8,
  "totalProducts": 0,
  "createdAt": {timestamp: "2024-01-27T10:00:00Z"},
  "updatedAt": {timestamp: "2024-01-27T10:00:00Z"}
}
```

#### Collection: `companies`
```json
{
  "id": "comp_001",
  "name": "Nepal Crafts Co.",
  "industry": "Handicrafts",
  "region": "Lalitpur",
  "rating": 4.5,
  "totalProducts": 0,
  "createdAt": {timestamp: "2024-01-27T10:00:00Z"},
  "updatedAt": {timestamp: "2024-01-27T10:00:00Z"}
}
```

#### Collection: `categories`
```json
{
  "id": "cat_001",
  "name": "Textiles",
  "description": "Traditional and modern textiles",
  "createdAt": {timestamp: "2024-01-27T10:00:00Z"}
}
```

#### Collection: `products`
```json
{
  "id": "prod_001",
  "name": "Handwoven Pashmina Shawl",
  "description": "Premium handwoven pashmina",
  "price": 5000,
  "stock": 10,
  "category": "Textiles",
  "companyId": "comp_001",
  "craftsmanIds": ["doc_001"],
  "photoUrls": [],
  "coverPhotoIndex": -1,
  "materials": "100% Pashmina",
  "specifications": "Size: 2m x 1m",
  "createdAt": {timestamp: "2024-01-27T10:00:00Z"},
  "updatedAt": {timestamp: "2024-01-27T10:00:00Z"}
}
```

### 3.2 Create Firestore Indexes (if needed)

If filtering by multiple fields, Firestore will prompt to create indexes automatically.

### 3.3 Set Firestore Security Rules

In Firebase Console → Firestore → Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow authenticated admins to read/write all data
    match /{document=**} {
      allow read, write: if request.auth != null && 
        request.auth.token.role == 'admin';
    }
  }
}
```

---

## Step 4: Firebase Storage Setup

### 4.1 Configure Storage Rules

In Firebase Console → Storage → Rules:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Allow authenticated users to upload product images
    match /products/{productId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.token.role == 'admin';
    }
  }
}
```

### 4.2 Create Storage Folders (Optional)

```
gs://nepalibazzar-yorleek-XXXXX.appspot.com/
├── products/
│   ├── {productId}/
│   │   ├── photo_0.jpg
│   │   └── photo_1.jpg
└── documents/
    └── {userId}/
        └── verification.pdf
```

---

## Step 5: Firebase Authentication Setup

### 5.1 Enable Email/Password Auth

In Firebase Console → Authentication → Sign-in method:
- Enable "Email/Password"
- Disable anonymous sign-in

### 5.2 Create Admin User

In Firebase Console → Authentication → Users:
- Click "Add user"
- Email: admin@nepalibazzar-yorleek.com
- Password: (secure password)
- Save

### 5.3 Set Custom Claims (Admin Role)

Run in Cloud Shell or using Firebase CLI:

```bash
firebase auth:import users.json --hash-algo=scrypt --hash-key=YOUR_HASH_KEY

# Or use Firebase Admin SDK:
# admin.auth().setCustomUserClaims(uid, {role: 'admin'})
```

Or manually via Firestore Console:

1. Create `users` collection
2. Document ID: (same as Firebase UID)
3. Add fields:
```json
{
  "email": "admin@nepalibazzar-yorleek.com",
  "role": "admin",
  "name": "Admin User",
  "createdAt": {timestamp: "2024-01-27T10:00:00Z"}
}
```

---

## Step 6: Update Admin App - Firestore Integration

### 6.1 Create Firestore Service

Create `lib/services/firestore_service.dart`:

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Craftsmen operations
  Future<List<Map<String, dynamic>>> getCraftsmen() async {
    try {
      final snapshot = await _firestore.collection('craftsmen').get();
      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print('Error getting craftsmen: $e');
      return [];
    }
  }

  Future<void> addCraftsman(Map<String, dynamic> data) async {
    try {
      await _firestore.collection('craftsmen').add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error adding craftsman: $e');
      rethrow;
    }
  }

  Future<void> updateCraftsman(String id, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('craftsmen').doc(id).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating craftsman: $e');
      rethrow;
    }
  }

  Future<void> deleteCraftsman(String id) async {
    try {
      await _firestore.collection('craftsmen').doc(id).delete();
    } catch (e) {
      print('Error deleting craftsman: $e');
      rethrow;
    }
  }

  // Companies operations
  Future<List<Map<String, dynamic>>> getCompanies() async {
    try {
      final snapshot = await _firestore.collection('companies').get();
      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print('Error getting companies: $e');
      return [];
    }
  }

  Future<void> addCompany(Map<String, dynamic> data) async {
    try {
      await _firestore.collection('companies').add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error adding company: $e');
      rethrow;
    }
  }

  Future<void> updateCompany(String id, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('companies').doc(id).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating company: $e');
      rethrow;
    }
  }

  Future<void> deleteCompany(String id) async {
    try {
      await _firestore.collection('companies').doc(id).delete();
    } catch (e) {
      print('Error deleting company: $e');
      rethrow;
    }
  }

  // Categories operations
  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      final snapshot = await _firestore.collection('categories').get();
      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print('Error getting categories: $e');
      return [];
    }
  }

  Future<void> addCategory(Map<String, dynamic> data) async {
    try {
      await _firestore.collection('categories').add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error adding category: $e');
      rethrow;
    }
  }

  Future<void> updateCategory(String id, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('categories').doc(id).update(data);
    } catch (e) {
      print('Error updating category: $e');
      rethrow;
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      await _firestore.collection('categories').doc(id).delete();
    } catch (e) {
      print('Error deleting category: $e');
      rethrow;
    }
  }

  // Products operations
  Future<List<Map<String, dynamic>>> getProducts() async {
    try {
      final snapshot = await _firestore.collection('products').get();
      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print('Error getting products: $e');
      return [];
    }
  }

  Future<void> addProduct(Map<String, dynamic> data) async {
    try {
      await _firestore.collection('products').add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error adding product: $e');
      rethrow;
    }
  }

  Future<void> updateProduct(String id, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('products').doc(id).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating product: $e');
      rethrow;
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      await _firestore.collection('products').doc(id).delete();
    } catch (e) {
      print('Error deleting product: $e');
      rethrow;
    }
  }
}
```

### 6.2 Create Firebase Storage Service

Create `lib/services/firebase_storage_service.dart`:

```dart
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadProductPhoto(
    String productId,
    int photoIndex,
    Uint8List imageData,
  ) async {
    try {
      final ref = _storage.ref()
          .child('products/$productId/photo_$photoIndex.jpg');
      
      final uploadTask = await ref.putData(imageData);
      final downloadUrl = await uploadTask.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      print('Error uploading photo: $e');
      rethrow;
    }
  }

  Future<void> deleteProductPhoto(String productId, int photoIndex) async {
    try {
      await _storage.ref()
          .child('products/$productId/photo_$photoIndex.jpg')
          .delete();
    } catch (e) {
      print('Error deleting photo: $e');
      rethrow;
    }
  }
}
```

### 6.3 Create Firebase Auth Service

Create `lib/services/firebase_auth_service.dart`:

```dart
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      print('Error signing in: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print('Error signing out: $e');
      rethrow;
    }
  }

  Stream<User?> authStateChanges() {
    return _auth.authStateChanges();
  }
}
```

---

## Step 7: Deploy to Firebase Hosting

### 7.1 Install Firebase CLI

```bash
npm install -g firebase-tools
firebase login
```

### 7.2 Initialize Firebase in Project

```bash
cd frontend/admin_app
firebase init hosting
```

Choose:
- Existing project: Select your Firebase project
- Public directory: `build/web`
- Single page app: Yes
- Overwrite: No

### 7.3 Build and Deploy

```bash
# Build Flutter web
flutter build web --release

# Deploy to Firebase Hosting
firebase deploy
```

Your app will be live at: `https://nepalibazzar-yorleek-XXXXX.web.app`

---

## Step 8: Set Up Custom Domain (Optional)

### 8.1 Add Custom Domain

In Firebase Console → Hosting → Custom domains:
- Click "Add custom domain"
- Enter: `admin.nepalibazzar-yorleek.com`
- Verify ownership
- Update DNS records as shown

---

## Step 9: Configure Google Cloud Backend (Optional)

If you need backend API in addition to Firestore:

### 9.1 Create Cloud Run Service

```bash
export PROJECT_ID="nepalibazzar-yorleek"

# Deploy Go backend
docker build -t gcr.io/$PROJECT_ID/nepalibazzar-yorleek-api:latest backend/
docker push gcr.io/$PROJECT_ID/nepalibazzar-yorleek-api:latest

gcloud run deploy nepalibazzar-yorleek-api \
  --image=gcr.io/$PROJECT_ID/nepalibazzar-yorleek-api:latest \
  --region=asia-south1 \
  --allow-unauthenticated
```

### 9.2 Set CORS Headers

Add to Go backend `middleware/cors.go`:

```go
func CORSMiddleware() gin.HandlerFunc {
    return func(c *gin.Context) {
        c.Writer.Header().Set("Access-Control-Allow-Origin", "*")
        c.Writer.Header().Set("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
        c.Writer.Header().Set("Access-Control-Allow-Headers", "Content-Type, Authorization")
        
        if c.Request.Method == "OPTIONS" {
            c.AbortWithStatus(http.StatusOK)
            return
        }
        
        c.Next()
    }
}
```

---

## Step 10: Environment Configuration

### 10.1 Create `lib/config/firebase_config.dart`

```dart
class FirebaseConfig {
  static const String projectId = 'nepalibazzar-yorleek-XXXXX';
  static const String storageBucket = 'nepalibazzar-yorleek-XXXXX.appspot.com';
  static const String authDomain = 'nepalibazzar-yorleek-XXXXX.firebaseapp.com';
  
  // API endpoints (if using Cloud Run backend)
  static const String apiBaseUrl = 'https://nepalibazzar-yorleek-api-xxxxx.run.app/v1';
}
```

---

## Firestore Security Best Practices

1. **Never enable "test mode" in production** - Always use security rules
2. **Set resource limits**:
   - Max read ops: 1 million/day
   - Max write ops: 100,000/day
3. **Enable audit logging**:
   - Firebase Console → Admin SDK → Enable Audit Logs
4. **Backup regularly**:
   - Firebase Console → Backups → Enable automated backups

---

## Troubleshooting

### Issue: "Permission denied" when writing to Firestore

**Solution**: Check security rules:
```javascript
// Current user must be authenticated
allow write: if request.auth != null;
```

### Issue: Images not uploading to Storage

**Solution**: Check Storage rules and CORS:
```javascript
// Allow authenticated users to upload
allow write: if request.auth != null;
```

### Issue: App not starting with Firebase

**Solution**: Ensure `firebase_options.dart` has correct credentials from Firebase Console

---

## Deployment Checklist

- [ ] Firebase project created
- [ ] Firestore collections set up with test data
- [ ] Firebase Storage bucket created
- [ ] Firebase Authentication users created
- [ ] Security rules deployed
- [ ] `firebase_options.dart` updated with credentials
- [ ] Flutter dependencies added (`pubspec.yaml`)
- [ ] Firestore service integrated into app
- [ ] Storage service integrated into app
- [ ] Auth service integrated into app
- [ ] Login page created/connected
- [ ] All CRUD operations tested
- [ ] Built Flutter web
- [ ] Deployed to Firebase Hosting
- [ ] Custom domain configured
- [ ] Monitoring enabled

---

**Ready to implement?** Let me know and I'll help you integrate the Firestore services into the admin app.
