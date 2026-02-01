import 'package:cloud_firestore/cloud_firestore.dart';

/// Shared Firestore service for all apps (admin, seller, buyer)
/// Uses role-based access control via Firestore security rules
class SharedFirestoreService {
  static final SharedFirestoreService _instance =
      SharedFirestoreService._internal();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  factory SharedFirestoreService() {
    return _instance;
  }

  SharedFirestoreService._internal();

  // ==================== PRODUCTS ====================

  Future<List<Map<String, dynamic>>> getProducts({
    String? category,
    String? sellerId,
    int limit = 100,
  }) async {
    try {
      Query query = _firestore.collection('products');

      if (category != null) {
        query = query.where('category', isEqualTo: category);
      }
      if (sellerId != null) {
        query = query.where('sellerId', isEqualTo: sellerId);
      }

      query = query.orderBy('createdAt', descending: true).limit(limit);

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => {...doc.data() as Map<String, dynamic>, 'id': doc.id})
          .toList();
    } catch (e) {
      print('Error getting products: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getProduct(String productId) async {
    try {
      final doc = await _firestore.collection('products').doc(productId).get();
      if (!doc.exists) return null;
      return {...doc.data() as Map<String, dynamic>, 'id': doc.id};
    } catch (e) {
      print('Error getting product: $e');
      rethrow;
    }
  }

  Future<String> createProduct(Map<String, dynamic> data) async {
    try {
      final docRef = await _firestore.collection('products').add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      print('Error creating product: $e');
      rethrow;
    }
  }

  Future<void> updateProduct(
    String productId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating product: $e');
      rethrow;
    }
  }

  Future<void> deleteProduct(String productId) async {
    try {
      await _firestore.collection('products').doc(productId).delete();
    } catch (e) {
      print('Error deleting product: $e');
      rethrow;
    }
  }

  // ==================== SHOPS (for sellers) ====================

  Future<Map<String, dynamic>?> getShop(String shopId) async {
    try {
      final doc = await _firestore.collection('shops').doc(shopId).get();
      if (!doc.exists) return null;
      return {...doc.data() as Map<String, dynamic>, 'id': doc.id};
    } catch (e) {
      print('Error getting shop: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getSellerShop(String sellerId) async {
    try {
      final snapshot = await _firestore
          .collection('shops')
          .where('sellerId', isEqualTo: sellerId)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;
      final doc = snapshot.docs.first;
      return {...doc.data(), 'id': doc.id};
    } catch (e) {
      print('Error getting seller shop: $e');
      rethrow;
    }
  }

  Future<String> createShop(Map<String, dynamic> data) async {
    try {
      final docRef = await _firestore.collection('shops').add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      print('Error creating shop: $e');
      rethrow;
    }
  }

  Future<void> updateShop(String shopId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('shops').doc(shopId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating shop: $e');
      rethrow;
    }
  }

  // ==================== ORDERS ====================

  Future<List<Map<String, dynamic>>> getOrders({
    String? buyerId,
    String? sellerId,
    String? status,
  }) async {
    try {
      Query query = _firestore.collection('orders');

      if (buyerId != null) {
        query = query.where('buyerId', isEqualTo: buyerId);
      }
      if (sellerId != null) {
        query = query.where('sellerId', isEqualTo: sellerId);
      }
      if (status != null) {
        query = query.where('status', isEqualTo: status);
      }

      query = query.orderBy('createdAt', descending: true);

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => {...doc.data() as Map<String, dynamic>, 'id': doc.id})
          .toList();
    } catch (e) {
      print('Error getting orders: $e');
      rethrow;
    }
  }

  Future<String> createOrder(Map<String, dynamic> data) async {
    try {
      final docRef = await _firestore.collection('orders').add({
        ...data,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      print('Error creating order: $e');
      rethrow;
    }
  }

  Future<void> updateOrder(String orderId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating order: $e');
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

  Future<String> createCategory(Map<String, dynamic> data) async {
    try {
      final docRef = await _firestore.collection('categories').add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      print('Error creating category: $e');
      rethrow;
    }
  }

  Future<void> updateCategory(
    String categoryId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _firestore.collection('categories').doc(categoryId).update(data);
    } catch (e) {
      print('Error updating category: $e');
      rethrow;
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    try {
      await _firestore.collection('categories').doc(categoryId).delete();
    } catch (e) {
      print('Error deleting category: $e');
      rethrow;
    }
  }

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

  Future<String> createCraftsman(Map<String, dynamic> data) async {
    try {
      final docRef = await _firestore.collection('craftsmen').add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      print('Error creating craftsman: $e');
      rethrow;
    }
  }

  Future<void> updateCraftsman(
    String craftsmanId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _firestore.collection('craftsmen').doc(craftsmanId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating craftsman: $e');
      rethrow;
    }
  }

  Future<void> deleteCraftsman(String craftsmanId) async {
    try {
      await _firestore.collection('craftsmen').doc(craftsmanId).delete();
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

  Future<String> createCompany(Map<String, dynamic> data) async {
    try {
      final docRef = await _firestore.collection('companies').add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      print('Error creating company: $e');
      rethrow;
    }
  }

  Future<void> updateCompany(
    String companyId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _firestore.collection('companies').doc(companyId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating company: $e');
      rethrow;
    }
  }

  Future<void> deleteCompany(String companyId) async {
    try {
      await _firestore.collection('companies').doc(companyId).delete();
    } catch (e) {
      print('Error deleting company: $e');
      rethrow;
    }
  }

  // ==================== USERS ====================

  Future<Map<String, dynamic>?> getUser(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (!doc.exists) return null;
      return {...doc.data() as Map<String, dynamic>, 'id': doc.id};
    } catch (e) {
      print('Error getting user: $e');
      rethrow;
    }
  }

  Future<void> createUser(String userId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(userId).set({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error creating user: $e');
      rethrow;
    }
  }

  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating user: $e');
      rethrow;
    }
  }
}
