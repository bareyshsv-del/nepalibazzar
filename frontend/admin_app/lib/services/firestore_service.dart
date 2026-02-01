import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  factory FirestoreService() {
    return _instance;
  }

  FirestoreService._internal();

  // ==================== CRAFTSMEN ====================

  Future<List<Map<String, dynamic>>> getCraftsmen() async {
    try {
      final snapshot = await _firestore
          .collection('craftsmen')
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    } catch (e) {
      print('Error getting craftsmen: $e');
      rethrow;
    }
  }

  Future<String> addCraftsman(Map<String, dynamic> data) async {
    try {
      final docRef = await _firestore.collection('craftsmen').add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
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

  // ==================== COMPANIES ====================

  Future<List<Map<String, dynamic>>> getCompanies() async {
    try {
      final snapshot = await _firestore
          .collection('companies')
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    } catch (e) {
      print('Error getting companies: $e');
      rethrow;
    }
  }

  Future<String> addCompany(Map<String, dynamic> data) async {
    try {
      final docRef = await _firestore.collection('companies').add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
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

  // ==================== CATEGORIES ====================

  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      final snapshot = await _firestore
          .collection('categories')
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    } catch (e) {
      print('Error getting categories: $e');
      rethrow;
    }
  }

  Future<String> addCategory(Map<String, dynamic> data) async {
    try {
      final docRef = await _firestore.collection('categories').add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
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

  // ==================== PRODUCTS ====================

  Future<List<Map<String, dynamic>>> getProducts() async {
    try {
      final snapshot = await _firestore
          .collection('products')
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    } catch (e) {
      print('Error getting products: $e');
      rethrow;
    }
  }

  Future<String> addProduct(Map<String, dynamic> data) async {
    try {
      final docRef = await _firestore.collection('products').add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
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
