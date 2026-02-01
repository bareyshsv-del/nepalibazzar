// Shared Firebase Configuration
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// Centralized Firebase configuration for all apps (admin, seller, buyer)
///
/// All apps share the same Firebase project: nepalibazzar-yorleek-yorleek
class SharedFirebaseConfig {
  /// Firebase options for all platforms
  static FirebaseOptions get firebaseOptions {
    return const FirebaseOptions(
      apiKey: 'AIzaSyBNUCpRjDeg5WVaUxgJvqS2tlNUcAfAStM',
      appId: '1:195484359107:web:426741d40a5fb29977c576',
      messagingSenderId: '195484359107',
      projectId: 'nepalibazzar-yorleek-yorleek',
      authDomain: 'nepalibazzar-yorleek-yorleek.firebaseapp.com',
      storageBucket: 'nepalibazzar-yorleek-yorleek.firebasestorage.app',
    );
  }

  /// Firebase Project ID
  static const String projectId = 'nepalibazzar-yorleek-yorleek';

  /// Firebase Auth Domain
  static const String authDomain =
      'nepalibazzar-yorleek-yorleek.firebaseapp.com';

  /// Firebase Storage Bucket
  static const String storageBucket =
      'nepalibazzar-yorleek-yorleek.firebasestorage.app';
}
