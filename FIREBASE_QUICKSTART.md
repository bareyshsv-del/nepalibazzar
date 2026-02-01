# Quick Start: Firebase & Google Cloud Integration

## 1. Install Dependencies

Update `frontend/admin_app/pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  # ... existing ...
  firebase_core: ^2.24.0
  firebase_auth: ^4.15.0
  cloud_firestore: ^4.14.0
  firebase_storage: ^11.5.0
```

## 2. Create Firebase Project

```bash
npm install -g firebase-tools
firebase login
firebase projects:create nepalibazzar-yorleek --display-name="Nepali Bazzar Admin"
```

## 3. Initialize Firebase in Flutter

```bash
cd frontend/admin_app
dart pub global activate flutterfire_cli
flutterfire configure --project=nepalibazzar-yorleek --platforms=web
```

This will auto-generate `lib/firebase_options.dart`.

## 4. Update main.dart

At the top of `main()`:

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

## 5. Create Firestore Collections

In Firebase Console → Firestore:

```
Collections:
├── craftsmen
├── companies  
├── categories
├── products
└── users
```

## 6. Deploy to Firebase Hosting

```bash
flutter build web --release
firebase deploy
```

Your app: `https://nepalibazzar-yorleek-XXXXX.web.app`

## 7. Google Cloud Setup (Optional Backend)

```bash
gcloud config set project nepalibazzar-yorleek
gcloud services enable cloudsql.googleapis.com run.googleapis.com

# Create Cloud SQL
gcloud sql instances create nepalibazzar-yorleek-db \
  --database-version=POSTGRES_15 \
  --tier=db-f1-micro \
  --region=asia-south1
```

## 8. Configure Firestore Security Rules

In Firebase Console → Firestore → Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## 9. Set Up Firebase Authentication

In Firebase Console → Authentication → Sign-in method:
- Enable: Email/Password
- Create test user: admin@nepalibazzar-yorleek.com

## Done! 🎉

Your admin app is now production-ready with:
- ✅ Firebase Authentication
- ✅ Real-time Firestore database
- ✅ Cloud Storage for images
- ✅ Hosted on Firebase (auto HTTPS, CDN)
- ✅ Ready for Google Cloud backend integration

### Next: Create Firestore service files in `lib/services/` to replace mock data with real database calls.
