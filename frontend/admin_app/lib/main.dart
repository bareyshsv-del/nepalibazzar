import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'theme/app_theme.dart';
import 'constants/app_strings.dart';
import 'router/admin_router.dart';

// ============================================================================
// FIREBASE CONFIGURATION (Multi-Environment Support)
// ============================================================================

class FirebaseConfig {
  static const String development = 'development';
  static const String testing = 'testing';
  static const String production = 'production';

  // Read from environment at compile time:
  // flutter run --dart-define=ENVIRONMENT=production
  static const String environment =
      String.fromEnvironment('ENVIRONMENT', defaultValue: development);

  static Map<String, dynamic> getConfig() {
    switch (environment) {
      case testing:
        return _testingConfig;
      case production:
        return _productionConfig;
      case development:
      default:
        return _developmentConfig;
    }
  }

  // Development Firebase project credentials
  static const Map<String, dynamic> _developmentConfig = {
    'apiKey': 'AIzaSyDevelopmentKeyHere',
    'projectId': 'nepalibazzar-yorleek-dev',
    'storageBucket': 'nepalibazzar-yorleek-dev.appspot.com',
    'databaseURL': 'https://nepalibazzar-yorleek-dev.firebaseio.com',
  };

  // Testing Firebase project credentials
  static const Map<String, dynamic> _testingConfig = {
    'apiKey': 'AIzaSyTestingKeyHere',
    'projectId': 'nepalibazzar-yorleek-test',
    'storageBucket': 'nepalibazzar-yorleek-test.appspot.com',
    'databaseURL': 'https://nepalibazzar-yorleek-test.firebaseio.com',
  };

  // Production Firebase project credentials
  static const Map<String, dynamic> _productionConfig = {
    'apiKey': 'AIzaSyProductionKeyHere',
    'projectId': 'nepalibazzar-yorleek-prod',
    'storageBucket': 'nepalibazzar-yorleek-prod.appspot.com',
    'databaseURL': 'https://nepalibazzar-yorleek-prod.firebaseio.com',
  };

  // Get storage bucket URL for upload path
  static String getStorageBucket() => getConfig()['storageBucket'];

  // Get project ID
  static String getProjectId() => getConfig()['projectId'];

  // Get Firebase Storage root path for uploads
  static String getStorageRoot() => 'gs://${getStorageBucket()}';
}

// ============================================================================
// MODELS
// ============================================================================

class Category {
  final String id;
  final String name;
  final String description;
  final String icon;
  final String?
      imageUrl; // Background image for parent categories (categories without parent)
  final List<String> keywords;
  final List<String> tags;
  final String?
      parentCategoryId; // ID of parent category, null if this is a top-level category
  final bool isActive;
  final int displayOrder;
  final DateTime createdAt;

  Category({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.imageUrl,
    required this.keywords,
    required this.tags,
    this.parentCategoryId,
    required this.isActive,
    required this.displayOrder,
    required this.createdAt,
  });

  factory Category.empty() {
    return Category(
      id: '',
      name: '',
      description: '',
      icon: 'category',
      imageUrl: null,
      keywords: [],
      tags: [],
      parentCategoryId: null,
      isActive: true,
      displayOrder: 0,
      createdAt: DateTime.now(),
    );
  }

  Category copyWith({
    String? id,
    String? name,
    String? description,
    String? icon,
    String? imageUrl,
    List<String>? keywords,
    List<String>? tags,
    String? parentCategoryId,
    bool? isActive,
    int? displayOrder,
    DateTime? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      imageUrl: imageUrl ?? this.imageUrl,
      keywords: keywords ?? this.keywords,
      tags: tags ?? this.tags,
      parentCategoryId: parentCategoryId ?? this.parentCategoryId,
      isActive: isActive ?? this.isActive,
      displayOrder: displayOrder ?? this.displayOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

// ============================================================================
// CRAFTSMAN MODEL
// ============================================================================

class Craftsman {
  final String id;
  final String name;
  final String bio;
  final String? profileImageUrl; // Firebase Storage URL
  final List<String> specialties; // e.g., ["Weaving", "Dyeing", "Embroidery"]
  final DateTime createdAt;
  final bool isActive;

  Craftsman({
    required this.id,
    required this.name,
    required this.bio,
    this.profileImageUrl,
    required this.specialties,
    required this.createdAt,
    this.isActive = true,
  });

  factory Craftsman.empty() {
    return Craftsman(
      id: '',
      name: '',
      bio: '',
      specialties: [],
      createdAt: DateTime.now(),
    );
  }

  Craftsman copyWith({
    String? id,
    String? name,
    String? bio,
    String? profileImageUrl,
    List<String>? specialties,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return Craftsman(
      id: id ?? this.id,
      name: name ?? this.name,
      bio: bio ?? this.bio,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      specialties: specialties ?? this.specialties,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}

// ============================================================================
// COMPANY MODEL
// ============================================================================

class Company {
  final String id;
  final String name;
  final String description;
  final String? logoUrl; // Firebase Storage URL
  final String? website;
  final List<String> productsIds; // Products offered by this company
  final DateTime createdAt;
  final bool isActive;

  Company({
    required this.id,
    required this.name,
    required this.description,
    this.logoUrl,
    this.website,
    required this.productsIds,
    required this.createdAt,
    this.isActive = true,
  });

  factory Company.empty() {
    return Company(
      id: '',
      name: '',
      description: '',
      productsIds: [],
      createdAt: DateTime.now(),
    );
  }

  Company copyWith({
    String? id,
    String? name,
    String? description,
    String? logoUrl,
    String? website,
    List<String>? productsIds,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return Company(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      logoUrl: logoUrl ?? this.logoUrl,
      website: website ?? this.website,
      productsIds: productsIds ?? this.productsIds,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}

// ============================================================================
// SELLER MODELS
// ============================================================================

class Seller {
  final String id;
  final String businessName;
  final String email;
  final String phone;
  final String region;
  final String status; // approved, pending, rejected, suspended
  final double balance;
  final DateTime registeredAt;
  final bool isVerified;
  final String? username; // Created by seller on first login
  final DateTime? lastProductUpdate; // Last time seller updated a product
  final double rating; // 1-5 stars
  final int totalSales;
  final int totalReviews;

  Seller({
    required this.id,
    required this.businessName,
    required this.email,
    required this.phone,
    required this.region,
    required this.status,
    required this.balance,
    required this.registeredAt,
    required this.isVerified,
    this.username,
    this.lastProductUpdate,
    this.rating = 4.5,
    this.totalSales = 0,
    this.totalReviews = 0,
  });

  Seller copyWith({
    String? id,
    String? businessName,
    String? email,
    String? phone,
    String? region,
    String? status,
    double? balance,
    DateTime? registeredAt,
    bool? isVerified,
    String? username,
    DateTime? lastProductUpdate,
    double? rating,
    int? totalSales,
    int? totalReviews,
  }) {
    return Seller(
      id: id ?? this.id,
      businessName: businessName ?? this.businessName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      region: region ?? this.region,
      status: status ?? this.status,
      balance: balance ?? this.balance,
      registeredAt: registeredAt ?? this.registeredAt,
      isVerified: isVerified ?? this.isVerified,
      username: username ?? this.username,
      lastProductUpdate: lastProductUpdate ?? this.lastProductUpdate,
      rating: rating ?? this.rating,
      totalSales: totalSales ?? this.totalSales,
      totalReviews: totalReviews ?? this.totalReviews,
    );
  }
}

class Message {
  final String id;
  final String senderId; // admin id
  final String recipientId; // seller id
  final String senderName;
  final String message;
  final DateTime sentAt;
  final bool isRead;

  Message({
    required this.id,
    required this.senderId,
    required this.recipientId,
    required this.senderName,
    required this.message,
    required this.sentAt,
    required this.isRead,
  });
}

class AdminMessage {
  final String id;
  final String sellerId;
  final String adminName;
  final String message;
  final DateTime sentAt;
  final bool isFromAdmin;

  AdminMessage({
    required this.id,
    required this.sellerId,
    required this.adminName,
    required this.message,
    required this.sentAt,
    required this.isFromAdmin,
  });
}

class SellerReview {
  final String id;
  final String sellerId;
  final String reviewerName;
  final double rating;
  final String reviewText;
  final DateTime createdAt;

  SellerReview({
    required this.id,
    required this.sellerId,
    required this.reviewerName,
    required this.rating,
    required this.reviewText,
    required this.createdAt,
  });
}

class SellerActivity {
  final String id;
  final String sellerId;
  final String
      activityType; // product_upload, product_held, message_sent, payment_received, etc.
  final String description;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  SellerActivity({
    required this.id,
    required this.sellerId,
    required this.activityType,
    required this.description,
    required this.timestamp,
    this.metadata,
  });
}

class PaymentRequest {
  final String id;
  final String sellerId;
  final String sellerName;
  final double amount;
  final String status; // initiated, pending, completed, rejected
  final String transferType; // automatic, manual
  final String bankName;
  final String accountNumber;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? remarks;

  PaymentRequest({
    required this.id,
    required this.sellerId,
    required this.sellerName,
    required this.amount,
    required this.status,
    required this.transferType,
    required this.bankName,
    required this.accountNumber,
    required this.createdAt,
    this.completedAt,
    this.remarks,
  });

  PaymentRequest copyWith({
    String? id,
    String? sellerId,
    String? sellerName,
    double? amount,
    String? status,
    String? transferType,
    String? bankName,
    String? accountNumber,
    DateTime? createdAt,
    DateTime? completedAt,
    String? remarks,
  }) {
    return PaymentRequest(
      id: id ?? this.id,
      sellerId: sellerId ?? this.sellerId,
      sellerName: sellerName ?? this.sellerName,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      transferType: transferType ?? this.transferType,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      remarks: remarks ?? this.remarks,
    );
  }
}

// ============================================================================
// PRODUCT MODELS
// ============================================================================

class Product {
  final String id;
  final String? companyId; // Optional company
  final List<String> craftsmanIds; // Multiple craftsmen can be associated
  final String name;
  final String description;
  final String? shortDescription;
  final double price;
  final String category;
  final List<String> photoUrls; // Firebase Storage URLs (ordered)
  final int coverPhotoIndex; // Index of cover photo in photoUrls
  final int stock;
  final String status; // active (auto-active for admin-created products)
  final DateTime createdAt;
  final DateTime? lastUpdatedAt;
  final String? specifications; // Technical specs
  final String? materials; // Materials used
  final Map<String, String>? details; // Key-value pairs for product details

  Product({
    required this.id,
    this.companyId,
    required this.craftsmanIds,
    required this.name,
    required this.description,
    this.shortDescription,
    required this.price,
    required this.category,
    required this.photoUrls,
    required this.coverPhotoIndex,
    required this.stock,
    this.status = 'active',
    required this.createdAt,
    this.lastUpdatedAt,
    this.specifications,
    this.materials,
    this.details,
  });

  Product copyWith({
    String? id,
    String? companyId,
    List<String>? craftsmanIds,
    String? name,
    String? description,
    String? shortDescription,
    double? price,
    String? category,
    List<String>? photoUrls,
    int? coverPhotoIndex,
    int? stock,
    String? status,
    DateTime? createdAt,
    DateTime? lastUpdatedAt,
    String? specifications,
    String? materials,
    Map<String, String>? details,
  }) {
    return Product(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      craftsmanIds: craftsmanIds ?? this.craftsmanIds,
      name: name ?? this.name,
      description: description ?? this.description,
      shortDescription: shortDescription ?? this.shortDescription,
      price: price ?? this.price,
      category: category ?? this.category,
      photoUrls: photoUrls ?? this.photoUrls,
      coverPhotoIndex: coverPhotoIndex ?? this.coverPhotoIndex,
      stock: stock ?? this.stock,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
      specifications: specifications ?? this.specifications,
      materials: materials ?? this.materials,
      details: details ?? this.details,
    );
  }
}

// ============================================================================
// ONBOARDING & EMAIL MODELS
// ============================================================================

class OnboardingEmail {
  final String id;
  final String sellerId;
  final String sellerEmail;
  final String sellerName;
  final String username;
  final String temporaryPassword;
  final String subject;
  final String body;
  final DateTime sentAt;
  final bool isRead;

  OnboardingEmail({
    required this.id,
    required this.sellerId,
    required this.sellerEmail,
    required this.sellerName,
    required this.username,
    required this.temporaryPassword,
    required this.subject,
    required this.body,
    required this.sentAt,
    required this.isRead,
  });

  // Generate email body with sign-in instructions
  static String generateEmailBody(
    String businessName,
    String temporaryPassword,
  ) {
    return '''
Dear $businessName,

Congratulations! Your account on nepalibazzar-yorleek has been verified and is now ready for posting products.

================================================================================
GETTING STARTED
================================================================================

Your temporary password: $temporaryPassword

STEPS TO GET STARTED:

1. Visit: https://seller.nepalibazzar-yorleek.com/login
2. Enter your email address: [your registered email]
3. Enter your temporary password: $temporaryPassword
4. Click "Sign In"
5. Create your unique username (choose a memorable name for your shop)
6. Create a strong password (you must change the temporary password on first login)

IMPORTANT: Keep your credentials secure. Choose a unique username that represents your business well, as this will be visible to customers.

================================================================================
YOUR SELLER DETAILS
================================================================================

Your account has been created with the following information:
• Seller ID: [provided separately to admin]
• Email: [your registered email]
• Status: Verified and Active

You can now access the complete seller dashboard!

================================================================================
NEXT STEPS
================================================================================

After signing in and creating your credentials, you will access the Seller Dashboard where you can:

✓ Complete the "First Product Setup Tutorial" 
✓ Upload your first product
✓ Configure shipping and pricing
✓ Set up payment methods

The tutorial will guide you through the entire process of creating your first product and starting to sell on nepalibazzar-yorleek.

================================================================================
NEED HELP?
================================================================================

If you have any issues logging in or need support, please contact:
• Email: seller-support@nepalibazzar-yorleek.com
• Phone: +977-1-4123456
• Live Chat: https://nepalibazzar-yorleek.com/seller-support

We're here to help you succeed!

Best regards,
The nepalibazzar-yorleek Team
https://nepalibazzar-yorleek.com
''';
  }
}

// ============================================================================
// SAMPLE DATA FOR MVP
// ============================================================================

List<Category> _getDefaultCategories() {
  return [
    // Parent Categories (Top-level)
    Category(
      id: 'cat_1',
      name: 'Textiles',
      description: 'Handwoven fabrics, shawls, and textile products',
      icon: 'category',
      imageUrl:
          'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/categories/cat_1/banner.jpg',
      keywords: ['weaving', 'fabric', 'shawl'],
      tags: ['traditional', 'handmade'],
      parentCategoryId: null,
      isActive: true,
      displayOrder: 1,
      createdAt: DateTime.now(),
    ),
    // Sub-categories of Textiles
    Category(
      id: 'cat_1_1',
      name: 'Shawls & Wraps',
      description: 'Handwoven shawls and wraps',
      icon: 'category',
      keywords: ['shawl', 'wrap', 'pashmina'],
      tags: ['traditional', 'handmade'],
      parentCategoryId: 'cat_1',
      isActive: true,
      displayOrder: 1,
      createdAt: DateTime.now(),
    ),
    Category(
      id: 'cat_1_2',
      name: 'Scarves',
      description: 'Traditional and contemporary scarves',
      icon: 'category',
      keywords: ['scarf', 'fabric', 'fashion'],
      tags: ['fashion', 'handmade'],
      parentCategoryId: 'cat_1',
      isActive: true,
      displayOrder: 2,
      createdAt: DateTime.now(),
    ),
    Category(
      id: 'cat_1_3',
      name: 'Fabrics',
      description: 'Handwoven and printed fabrics',
      icon: 'category',
      keywords: ['fabric', 'cloth', 'material'],
      tags: ['traditional', 'handmade'],
      parentCategoryId: 'cat_1',
      isActive: true,
      displayOrder: 3,
      createdAt: DateTime.now(),
    ),

    // Parent Category: Jewelry
    Category(
      id: 'cat_2',
      name: 'Jewelry',
      description: 'Traditional and contemporary jewelry pieces',
      icon: 'category',
      imageUrl:
          'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/categories/cat_2/banner.jpg',
      keywords: ['silver', 'gold', 'pendant'],
      tags: ['traditional', 'artisan'],
      parentCategoryId: null,
      isActive: true,
      displayOrder: 2,
      createdAt: DateTime.now(),
    ),
    // Sub-categories of Jewelry
    Category(
      id: 'cat_2_1',
      name: 'Necklaces & Pendants',
      description: 'Traditional and contemporary necklaces',
      icon: 'category',
      keywords: ['necklace', 'pendant', 'silver'],
      tags: ['jewelry', 'traditional'],
      parentCategoryId: 'cat_2',
      isActive: true,
      displayOrder: 1,
      createdAt: DateTime.now(),
    ),
    Category(
      id: 'cat_2_2',
      name: 'Earrings',
      description: 'Traditional earrings and studs',
      icon: 'category',
      keywords: ['earring', 'stud', 'jewelry'],
      tags: ['jewelry', 'traditional'],
      parentCategoryId: 'cat_2',
      isActive: true,
      displayOrder: 2,
      createdAt: DateTime.now(),
    ),
    Category(
      id: 'cat_2_3',
      name: 'Rings & Bracelets',
      description: 'Traditional rings and bracelets',
      icon: 'category',
      keywords: ['ring', 'bracelet', 'jewelry'],
      tags: ['jewelry', 'traditional'],
      parentCategoryId: 'cat_2',
      isActive: true,
      displayOrder: 3,
      createdAt: DateTime.now(),
    ),

    // Parent Category: Home Decor
    Category(
      id: 'cat_3',
      name: 'Home Decor',
      description: 'Pottery, ceramics, and decorative items',
      icon: 'category',
      imageUrl:
          'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/categories/cat_3/banner.jpg',
      keywords: ['pottery', 'ceramics', 'decoration'],
      tags: ['handmade', 'unique'],
      parentCategoryId: null,
      isActive: true,
      displayOrder: 3,
      createdAt: DateTime.now(),
    ),
    // Sub-categories of Home Decor
    Category(
      id: 'cat_3_1',
      name: 'Pottery & Ceramics',
      description: 'Hand-thrown pottery and ceramic ware',
      icon: 'category',
      keywords: ['pottery', 'ceramic', 'clay'],
      tags: ['handmade', 'traditional'],
      parentCategoryId: 'cat_3',
      isActive: true,
      displayOrder: 1,
      createdAt: DateTime.now(),
    ),
    Category(
      id: 'cat_3_2',
      name: 'Vases & Bowls',
      description: 'Decorative vases and serving bowls',
      icon: 'category',
      keywords: ['vase', 'bowl', 'decor'],
      tags: ['decoration', 'handmade'],
      parentCategoryId: 'cat_3',
      isActive: true,
      displayOrder: 2,
      createdAt: DateTime.now(),
    ),
    Category(
      id: 'cat_3_3',
      name: 'Wall Art & Hangings',
      description: 'Wall decorations and hanging art',
      icon: 'category',
      keywords: ['wall', 'art', 'hanging'],
      tags: ['decoration', 'art'],
      parentCategoryId: 'cat_3',
      isActive: true,
      displayOrder: 3,
      createdAt: DateTime.now(),
    ),

    // Parent Category: Fashion
    Category(
      id: 'cat_4',
      name: 'Fashion',
      description: 'Clothing, scarves, and fashion accessories',
      icon: 'category',
      imageUrl:
          'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/categories/cat_4/banner.jpg',
      keywords: ['clothing', 'fashion', 'scarf'],
      tags: ['traditional', 'style'],
      parentCategoryId: null,
      isActive: true,
      displayOrder: 4,
      createdAt: DateTime.now(),
    ),
    // Sub-categories of Fashion
    Category(
      id: 'cat_4_1',
      name: 'Clothing',
      description: 'Traditional and contemporary clothing',
      icon: 'category',
      keywords: ['clothing', 'dress', 'apparel'],
      tags: ['fashion', 'traditional'],
      parentCategoryId: 'cat_4',
      isActive: true,
      displayOrder: 1,
      createdAt: DateTime.now(),
    ),
    Category(
      id: 'cat_4_2',
      name: 'Accessories',
      description: 'Fashion accessories and ornaments',
      icon: 'category',
      keywords: ['accessory', 'ornament', 'fashion'],
      tags: ['fashion', 'style'],
      parentCategoryId: 'cat_4',
      isActive: true,
      displayOrder: 2,
      createdAt: DateTime.now(),
    ),

    // Parent Category: Arts & Crafts
    Category(
      id: 'cat_5',
      name: 'Arts & Crafts',
      description: 'Artwork, paintings, and craft items',
      icon: 'category',
      imageUrl:
          'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/categories/cat_5/banner.jpg',
      keywords: ['art', 'painting', 'craft'],
      tags: ['original', 'unique'],
      parentCategoryId: null,
      isActive: true,
      displayOrder: 5,
      createdAt: DateTime.now(),
    ),
    // Sub-categories of Arts & Crafts
    Category(
      id: 'cat_5_1',
      name: 'Paintings & Prints',
      description: 'Original paintings and prints',
      icon: 'category',
      keywords: ['painting', 'print', 'art'],
      tags: ['art', 'original'],
      parentCategoryId: 'cat_5',
      isActive: true,
      displayOrder: 1,
      createdAt: DateTime.now(),
    ),
    Category(
      id: 'cat_5_2',
      name: 'Handicrafts',
      description: 'Traditional handcrafted art items',
      icon: 'category',
      keywords: ['handicraft', 'handmade', 'traditional'],
      tags: ['art', 'traditional'],
      parentCategoryId: 'cat_5',
      isActive: true,
      displayOrder: 2,
      createdAt: DateTime.now(),
    ),
  ];
}

List<Craftsman> _getDefaultCraftsmen() {
  return [
    Craftsman(
      id: 'craft_1',
      name: 'Ram Lal Sharma',
      bio:
          'Renowned Pashmina weaver from Kashmir Valley with 25+ years of experience. Specializes in traditional hand-weaving techniques.',
      profileImageUrl:
          'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/craftsmen/craft_1/profile.jpg',
      specialties: ['Weaving', 'Pashmina', 'Hand-Embroidery'],
      createdAt: DateTime.now().subtract(const Duration(days: 200)),
    ),
    Craftsman(
      id: 'craft_2',
      name: 'Devi Kumari Prajapati',
      bio:
          'Master potter creating beautiful handmade ceramic pottery. Each piece is unique and crafted with traditional techniques passed down through generations.',
      profileImageUrl:
          'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/craftsmen/craft_2/profile.jpg',
      specialties: ['Pottery', 'Ceramics', 'Wheel-throwing'],
      createdAt: DateTime.now().subtract(const Duration(days: 180)),
    ),
    Craftsman(
      id: 'craft_3',
      name: 'Sunil Kumar Tamang',
      bio:
          'Skilled jeweler creating intricate designs in silver and gold. Uses traditional techniques combined with modern aesthetics.',
      profileImageUrl:
          'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/craftsmen/craft_3/profile.jpg',
      specialties: ['Jewelry Design', 'Silver Work', 'Filigree'],
      createdAt: DateTime.now().subtract(const Duration(days: 150)),
    ),
    Craftsman(
      id: 'craft_4',
      name: 'Priya Subedi',
      bio:
          'Contemporary textile artist blending traditional Nepali patterns with modern design. Her work celebrates cultural heritage through vibrant colors and intricate patterns.',
      profileImageUrl:
          'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/craftsmen/craft_4/profile.jpg',
      specialties: ['Textile Design', 'Dyeing', 'Pattern Making'],
      createdAt: DateTime.now().subtract(const Duration(days: 120)),
    ),
  ];
}

List<Company> _getDefaultCompanies() {
  return [
    Company(
      id: 'comp_1',
      name: 'Himalayan Heritage Ltd.',
      description:
          'Traditional crafts and handwoven textiles from the heart of the Himalayas. Specializing in authentic Nepali and Tibetan textiles.',
      logoUrl:
          'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/companies/comp_1/logo.png',
      website: 'https://himalayanheritage.com',
      productsIds: ['prod_1', 'prod_3', 'prod_5'],
      createdAt: DateTime.now().subtract(const Duration(days: 180)),
    ),
    Company(
      id: 'comp_2',
      name: 'Pottery Crafts Nepal',
      description:
          'Handmade ceramic and pottery products inspired by traditional Nepali designs. Each piece is individually crafted on pottery wheels.',
      logoUrl:
          'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/companies/comp_2/logo.png',
      website: 'https://potterynepal.com',
      productsIds: ['prod_2', 'prod_6'],
      createdAt: DateTime.now().subtract(const Duration(days: 150)),
    ),
    Company(
      id: 'comp_3',
      name: 'Artisan Silver Works',
      description:
          'Premium sterling silver jewelry crafted using traditional filigree techniques. Every piece is a unique work of art.',
      logoUrl:
          'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/companies/comp_3/logo.png',
      website: 'https://artisansilver.com',
      productsIds: ['prod_4'],
      createdAt: DateTime.now().subtract(const Duration(days: 120)),
    ),
  ];
}

List<Product> _getDefaultProducts() {
  return [
    Product(
      id: 'prod_1',
      companyId: null,
      craftsmanIds: ['craft_1'],
      name: 'Handwoven Pashmina Shawl',
      shortDescription: 'Premium handwoven shawl with intricate embroidery',
      description:
          'Authentic handwoven pashmina shawl crafted using traditional looms and natural vegetable dyes. Each piece takes weeks to complete with hand-stitched embroidery patterns.',
      price: 4500.0,
      category: 'cat_1',
      photoUrls: [
        'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/products/prod_1/photo_0.jpg',
        'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/products/prod_1/photo_1.jpg',
      ],
      coverPhotoIndex: 0,
      stock: 15,
      createdAt: DateTime.now().subtract(const Duration(days: 45)),
      lastUpdatedAt: DateTime.now().subtract(const Duration(days: 2)),
      materials: 'Pure Pashmina wool with silk embroidery thread',
      specifications:
          'Dimensions: 200cm x 100cm | Weight: 850g | Care: Dry clean only',
      details: {
        'Origin': 'Kathmandu, Nepal',
        'Weaving Type': 'Handwoven on traditional looms',
        'Embroidery': 'Hand-stitched traditional Nepali patterns',
        'Dyeing': 'Natural vegetable dyes',
      },
    ),
    Product(
      id: 'prod_2',
      companyId: null,
      craftsmanIds: ['craft_2'],
      name: 'Handmade Ceramic Serving Bowl',
      shortDescription: 'Hand-thrown ceramic with traditional Nepali design',
      description:
          'Beautiful hand-thrown ceramic bowl with glazed finish. Crafted on traditional pottery wheel using techniques passed down through generations.',
      price: 2200.0,
      category: 'cat_3',
      photoUrls: [
        'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/products/prod_2/photo_0.jpg',
        'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/products/prod_2/photo_1.jpg',
      ],
      coverPhotoIndex: 0,
      stock: 8,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      lastUpdatedAt: DateTime.now().subtract(const Duration(days: 2)),
      materials: 'Ceramic clay with traditional glaze finish',
      specifications: 'Diameter: 25cm | Height: 12cm | Capacity: 2.5 liters',
      details: {
        'Type': 'Serving bowl',
        'Technique': 'Hand-thrown on pottery wheel',
        'Finish': 'Glazed ceramic',
        'Food Safe': 'Yes',
      },
    ),
    Product(
      id: 'prod_3',
      companyId: null,
      craftsmanIds: ['craft_1'],
      name: 'Traditional Woven Shawl',
      shortDescription: 'Wool shawl with traditional patterns',
      description:
          'Premium wool shawl handwoven with traditional Nepali patterns.',
      price: 3200.0,
      category: 'cat_1',
      photoUrls: [
        'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/products/prod_3/photo_0.jpg',
      ],
      coverPhotoIndex: 0,
      stock: 12,
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
    Product(
      id: 'prod_4',
      companyId: null,
      craftsmanIds: ['craft_3'],
      name: 'Silver Pendant Necklace',
      shortDescription: 'Handcrafted sterling silver with traditional design',
      description:
          'Intricate sterling silver pendant with traditional Nepali motifs. Each piece is individually crafted.',
      price: 2800.0,
      category: 'cat_2',
      photoUrls: [
        'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/products/prod_4/photo_0.jpg',
        'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/products/prod_4/photo_1.jpg',
      ],
      coverPhotoIndex: 0,
      stock: 6,
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      materials: 'Sterling silver (92.5% purity)',
      details: {
        'Length': '45cm adjustable chain',
        'Pendant Size': '4cm x 2cm',
        'Weight': '8.5 grams',
      },
    ),
    Product(
      id: 'prod_5',
      companyId: null,
      craftsmanIds: ['craft_4'],
      name: 'Dyed Wool Scarf',
      shortDescription: 'Naturally dyed wool in vibrant colors',
      description:
          'Beautiful wool scarf dyed with natural plant-based dyes creating vibrant and lasting colors.',
      price: 1800.0,
      category: 'cat_1',
      photoUrls: [
        'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/products/prod_5/photo_0.jpg',
      ],
      coverPhotoIndex: 0,
      stock: 20,
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
      materials: 'Pure merino wool',
      specifications: 'Length: 180cm | Width: 35cm',
    ),
    Product(
      id: 'prod_6',
      companyId: null,
      craftsmanIds: ['craft_2'],
      name: 'Decorative Pottery Vase',
      shortDescription: 'Hand-painted ceramic vase',
      description:
          'Decorative vase featuring hand-painted traditional patterns.',
      price: 3500.0,
      category: 'cat_3',
      photoUrls: [
        'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/products/prod_6/photo_0.jpg',
      ],
      coverPhotoIndex: 0,
      stock: 5,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
  ];
}

List<Seller> _getDefaultSellers() {
  return [
    Seller(
      id: '1',
      businessName: 'Traditional Crafts Nepal',
      email: 'crafts@example.com',
      phone: '+977-1-4123456',
      region: 'Kathmandu',
      status: 'approved',
      balance: 15000.0,
      registeredAt: DateTime.now().subtract(const Duration(days: 120)),
      isVerified: true,
      username: 'tradcrafts_nepal',
      lastProductUpdate: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Seller(
      id: '2',
      businessName: 'Himalayan Textiles',
      email: 'textiles@example.com',
      phone: '+977-1-4123457',
      region: 'Pokhara',
      status: 'approved',
      balance: 8500.0,
      registeredAt: DateTime.now().subtract(const Duration(days: 90)),
      isVerified: true,
      username: 'himalayan_textiles',
      lastProductUpdate: DateTime.now().subtract(const Duration(days: 5)),
    ),
    Seller(
      id: '3',
      businessName: 'Artisan Pottery Studio',
      email: 'pottery@example.com',
      phone: '+977-1-4123458',
      region: 'Bhaktapur',
      status: 'pending',
      balance: 3200.0,
      registeredAt: DateTime.now().subtract(const Duration(days: 30)),
      isVerified: false,
      username: null,
      lastProductUpdate: null,
    ),
    Seller(
      id: '4',
      businessName: 'Golden Jewelry Works',
      email: 'jewelry@example.com',
      phone: '+977-1-4123459',
      region: 'Lalitpur',
      status: 'approved',
      balance: 22000.0,
      registeredAt: DateTime.now().subtract(const Duration(days: 150)),
      isVerified: true,
      username: 'golden_jewelry',
      lastProductUpdate: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Seller(
      id: '5',
      businessName: 'Modern Art Gallery',
      email: 'art@example.com',
      phone: '+977-1-4123460',
      region: 'Kathmandu',
      status: 'approved',
      balance: 5700.0,
      registeredAt: DateTime.now().subtract(const Duration(days: 60)),
      isVerified: true,
      username: 'modern_art_gallery',
      lastProductUpdate: DateTime.now().subtract(const Duration(days: 10)),
    ),
  ];
}

List<AdminMessage> _getAdminMessages(String sellerId) {
  return [
    AdminMessage(
      id: 'msg_1',
      sellerId: sellerId,
      adminName: 'John Admin',
      message:
          'Hi, your recent product upload looks great! Just need you to add more detailed specifications.',
      sentAt: DateTime.now().subtract(const Duration(days: 1)),
      isFromAdmin: true,
    ),
    AdminMessage(
      id: 'msg_2',
      sellerId: sellerId,
      adminName: 'Seller',
      message:
          'Thanks for the feedback. I will update the specifications right away.',
      sentAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
      isFromAdmin: false,
    ),
    AdminMessage(
      id: 'msg_3',
      sellerId: sellerId,
      adminName: 'John Admin',
      message:
          'Perfect! Thank you for your quick response. Looking forward to more products.',
      sentAt: DateTime.now().subtract(const Duration(days: 1, hours: 1)),
      isFromAdmin: true,
    ),
  ];
}

List<SellerReview> _getSellerReviews(String sellerId) {
  return [
    SellerReview(
      id: 'review_1',
      sellerId: sellerId,
      reviewerName: 'Rajesh Kumar',
      rating: 5.0,
      reviewText:
          'Excellent quality products and very fast shipping. Highly recommended!',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    SellerReview(
      id: 'review_2',
      sellerId: sellerId,
      reviewerName: 'Priya Singh',
      rating: 4.5,
      reviewText:
          'Great products. The description matches the actual item. Will buy again!',
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
    SellerReview(
      id: 'review_3',
      sellerId: sellerId,
      reviewerName: 'Amit Patel',
      rating: 5.0,
      reviewText:
          'Best traditional crafts I have found. Authentic and well-packaged.',
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
  ];
}

List<SellerActivity> _getSellerActivities(String sellerId) {
  return [
    SellerActivity(
      id: 'act_1',
      sellerId: sellerId,
      activityType: 'product_upload',
      description: 'New product "Handwoven Pashmina Shawl" uploaded',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      metadata: {
        'productId': 'prod_1',
        'productName': 'Handwoven Pashmina Shawl'
      },
    ),
    SellerActivity(
      id: 'act_2',
      sellerId: sellerId,
      activityType: 'payment_received',
      description: 'Payment of \$15,000 received',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      metadata: {'amount': 15000, 'method': 'bank_transfer'},
    ),
    SellerActivity(
      id: 'act_3',
      sellerId: sellerId,
      activityType: 'message_sent',
      description: 'Message sent to admin regarding product specifications',
      timestamp: DateTime.now().subtract(const Duration(hours: 8)),
    ),
    SellerActivity(
      id: 'act_4',
      sellerId: sellerId,
      activityType: 'product_held',
      description: 'Product "Silver Ring" put on hold - inflated price',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      metadata: {'productId': 'prod_7', 'reason': 'inflated_price'},
    ),
    SellerActivity(
      id: 'act_5',
      sellerId: sellerId,
      activityType: 'product_updated',
      description: 'Product "Ceramic Pottery Bowl" updated',
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      metadata: {'productId': 'prod_2'},
    ),
  ];
}

// ============================================================================
// FIREBASE STORAGE SERVICE
// ============================================================================

class FirebaseStorageService {
  static const String _craftsmansFolder = 'craftsmen/';
  static const String _productsFolder = 'products/';

  /// Upload craftsman profile image
  /// Returns URL of uploaded image
  static Future<String> uploadCraftsmanImage({
    required String craftsmanId,
    required String filePath,
  }) async {
    try {
      // Simulated upload - in production, use firebase_storage package
      // final storageRef = FirebaseStorage.instance.ref();
      // final imageRef = storageRef.child('${_craftsmansFolder}$craftsmanId/profile.jpg');
      // final uploadTask = imageRef.putFile(File(filePath));
      // final snapshot = await uploadTask;
      // return await snapshot.ref.getDownloadURL();

      // For MVP, return a mock URL
      return 'https://storage.googleapis.com/${FirebaseConfig.getStorageBucket()}/$_craftsmansFolder$craftsmanId/profile.jpg';
    } catch (e) {
      throw Exception('Failed to upload craftsman image: $e');
    }
  }

  /// Upload multiple product photos
  /// Returns list of URLs in order
  static Future<List<String>> uploadProductPhotos({
    required String productId,
    required List<String> filePaths,
  }) async {
    try {
      final urls = <String>[];

      for (int i = 0; i < filePaths.length; i++) {
        // Simulated upload - in production, use firebase_storage package
        // final storageRef = FirebaseStorage.instance.ref();
        // final photoRef = storageRef.child('${_productsFolder}$productId/photo_$i.jpg');
        // final uploadTask = photoRef.putFile(File(filePaths[i]));
        // final snapshot = await uploadTask;
        // urls.add(await snapshot.ref.getDownloadURL());

        // For MVP, return mock URLs
        urls.add(
            'https://storage.googleapis.com/${FirebaseConfig.getStorageBucket()}/$_productsFolder$productId/photo_$i.jpg');
      }

      return urls;
    } catch (e) {
      throw Exception('Failed to upload product photos: $e');
    }
  }

  /// Delete photo from Firebase Storage
  static Future<void> deletePhoto(String photoUrl) async {
    try {
      // In production, parse URL and delete from Firebase Storage
      // final storageRef = FirebaseStorage.instance.refFromURL(photoUrl);
      // await storageRef.delete();
    } catch (e) {
      throw Exception('Failed to delete photo: $e');
    }
  }

  /// Reorder photos by moving photo from oldIndex to newIndex
  static List<String> reorderPhotos({
    required List<String> photoUrls,
    required int oldIndex,
    required int newIndex,
  }) {
    final newList = List<String>.from(photoUrls);
    final item = newList.removeAt(oldIndex);
    newList.insert(newIndex, item);
    return newList;
  }
}

void main() {
  runApp(const ProviderScope(child: AdminApp()));
}

class AdminApp extends ConsumerWidget {
  const AdminApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Use the authenticated admin router with login protection
    final router = ref.watch(adminRouterProvider);

    return MaterialApp.router(
      title: AppStrings.appTitle,
      theme: AppTheme.lightTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}

// Helper function to build AppBar with back button and home navigation
AppBar buildAppBar(
  BuildContext context,
  String title, {
  bool showBackButton = true,
}) {
  // Safely check if we're on home page
  bool isHomePage = false;
  try {
    isHomePage = GoRouterState.of(context).uri.path == '/';
  } catch (e) {
    isHomePage = false;
  }

  return AppBar(
    title: Text(title),
    leading: showBackButton && !isHomePage
        ? IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                try {
                  context.go('/');
                } catch (e) {
                  Navigator.of(context).pop();
                }
              }
            },
            tooltip: 'Go Back',
          )
        : null,
    actions: [
      if (!isHomePage)
        IconButton(
          icon: const Icon(Icons.home),
          onPressed: () {
            try {
              context.go('/');
            } catch (e) {
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
          },
          tooltip: 'Go to Dashboard',
        ),
    ],
  );
}

// ============================================================================
// PHOTO UPLOAD WIDGET
// ============================================================================

class PhotoUploadWidget extends StatefulWidget {
  final List<String> initialPhotos;
  final int initialCoverIndex;
  final Function(List<String>, int) onPhotosChanged;
  final String label;

  const PhotoUploadWidget({
    Key? key,
    required this.initialPhotos,
    required this.initialCoverIndex,
    required this.onPhotosChanged,
    this.label = 'Product Photos',
  }) : super(key: key);

  @override
  State<PhotoUploadWidget> createState() => _PhotoUploadWidgetState();
}

class _PhotoUploadWidgetState extends State<PhotoUploadWidget> {
  late List<String> photos;
  late int coverIndex;
  bool isUploading = false;

  @override
  void initState() {
    super.initState();
    photos = List.from(widget.initialPhotos);
    coverIndex = widget.initialCoverIndex;
  }

  void _addPhotos() {
    // For MVP, provide mock photo URLs for testing
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Photos'),
        content: const Text('Choose how to add photos for testing:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Add mock photo
              setState(() {
                final mockUrl =
                    'https://via.placeholder.com/300?text=Product+Photo+${photos.length + 1}';
                photos.add(mockUrl);
                if (coverIndex == -1) coverIndex = 0;
                widget.onPhotosChanged(photos, coverIndex);
              });
            },
            child: const Text('Add Test Photo'),
          ),
        ],
      ),
    );
  }

  void _deletePhoto(int index) {
    setState(() {
      photos.removeAt(index);
      if (coverIndex >= photos.length && photos.isNotEmpty) {
        coverIndex = photos.length - 1;
      }
      if (photos.isEmpty) {
        coverIndex = -1;
      }
      widget.onPhotosChanged(photos, coverIndex);
    });
  }

  void _reorderPhotos(int oldIndex, int newIndex) {
    setState(() {
      // Adjust indices when reordering
      if (oldIndex == coverIndex) {
        coverIndex = newIndex;
      } else if (oldIndex < coverIndex && newIndex >= coverIndex) {
        coverIndex--;
      } else if (oldIndex > coverIndex && newIndex <= coverIndex) {
        coverIndex++;
      }

      final item = photos.removeAt(oldIndex);
      photos.insert(newIndex, item);
      widget.onPhotosChanged(photos, coverIndex);
    });
  }

  void _setCoverPhoto(int index) {
    setState(() {
      coverIndex = index;
      widget.onPhotosChanged(photos, coverIndex);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: AppTheme.labelMedium),
        const SizedBox(height: AppTheme.spacing12),
        if (photos.isEmpty)
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.lightGrey, width: 2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: InkWell(
              onTap: _addPhotos,
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacing32),
                child: Column(
                  children: [
                    Icon(
                      Icons.cloud_upload,
                      size: 48,
                      color: AppTheme.mediumGrey,
                    ),
                    const SizedBox(height: AppTheme.spacing12),
                    Text(
                      'Tap to add photos',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.mediumGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          Column(
            children: [
              ReorderableListView(
                onReorder: _reorderPhotos,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: List.generate(photos.length, (index) {
                  final isCover = index == coverIndex;
                  return Card(
                    key: Key('photo_$index'),
                    margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacing12),
                      child: Row(
                        children: [
                          // Drag handle
                          Icon(Icons.drag_handle, color: AppTheme.mediumGrey),
                          const SizedBox(width: AppTheme.spacing12),
                          // Photo thumbnail
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppTheme.lightGrey,
                              borderRadius: BorderRadius.circular(4),
                              border: isCover
                                  ? Border.all(
                                      color: AppTheme.primaryBlue,
                                      width: 2,
                                    )
                                  : null,
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(4),
                                    color: AppTheme.lightGrey,
                                  ),
                                  child: Icon(
                                    Icons.image,
                                    color: AppTheme.mediumGrey,
                                  ),
                                ),
                                if (isCover)
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryBlue,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: 12,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacing12),
                          // Photo info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Photo ${index + 1}',
                                  style: AppTheme.labelMedium,
                                ),
                                if (isCover)
                                  Text(
                                    'Cover Photo',
                                    style: AppTheme.labelSmall.copyWith(
                                      color: AppTheme.primaryBlue,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          // Actions
                          PopupMenuButton(
                            itemBuilder: (context) => [
                              if (!isCover)
                                PopupMenuItem(
                                  child: const Text('Set as Cover'),
                                  onTap: () => _setCoverPhoto(index),
                                ),
                              PopupMenuItem(
                                child: const Text('Delete'),
                                onTap: () => _deletePhoto(index),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: AppTheme.spacing12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _addPhotos,
                  icon: const Icon(Icons.add_photo_alternate),
                  label: const Text('Add More Photos'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.adminLogin)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacing24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/logo.png',
                height: 100,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: AppTheme.spacing24),
              Text(
                AppStrings.appName,
                style: AppTheme.displayLarge,
              ),
              const SizedBox(height: AppTheme.spacing8),
              Text(AppStrings.adminPortal, style: AppTheme.bodyLarge),
              const SizedBox(height: AppTheme.spacing48),
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: AppStrings.adminEmail,
                ),
              ),
              const SizedBox(height: AppTheme.spacing16),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: AppStrings.password,
                ),
              ),
              const SizedBox(height: AppTheme.spacing24),
              ElevatedButton(
                onPressed: () => context.go('/'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppTheme.spacing12,
                    horizontal: AppTheme.spacing48,
                  ),
                  child: Text(AppStrings.login),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final products = _getDefaultProducts();
    final craftsmen = _getDefaultCraftsmen();
    final companies = _getDefaultCompanies();
    final categories = _getDefaultCategories();

    return Scaffold(
      appBar: buildAppBar(context, 'nepalibazzar-yorleek Admin',
          showBackButton: false),
      drawer: _buildDrawer(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome to Catalog Management',
              style: AppTheme.headingLarge,
            ),
            const SizedBox(height: AppTheme.spacing8),
            Text(
              'Manage your product catalog, craftsmen, and categories',
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.mediumGrey),
            ),
            const SizedBox(height: AppTheme.spacing24),
            // Quick stats
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppTheme.spacing12,
              crossAxisSpacing: AppTheme.spacing12,
              childAspectRatio: 1.1,
              children: [
                _buildClickableCard(
                  context: context,
                  title: 'Products',
                  value: products.length.toString(),
                  icon: Icons.shopping_bag,
                  color: AppTheme.primaryBlue,
                  onTap: () => context.go('/products'),
                ),
                _buildClickableCard(
                  context: context,
                  title: 'Craftsmen',
                  value: craftsmen.length.toString(),
                  icon: Icons.person_outline,
                  color: AppTheme.successGreen,
                  onTap: () => context.go('/craftsmen'),
                ),
                _buildClickableCard(
                  context: context,
                  title: 'Companies',
                  value: companies.length.toString(),
                  icon: Icons.business,
                  color: AppTheme.primaryBlue.withOpacity(0.7),
                  onTap: () => context.go('/companies'),
                ),
                _buildClickableCard(
                  context: context,
                  title: 'Categories',
                  value: categories.length.toString(),
                  icon: Icons.category,
                  color: AppTheme.warningYellow,
                  onTap: () => context.go('/categories'),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacing32),
            // Recent products
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recent Products', style: AppTheme.headingMedium),
                TextButton(
                  onPressed: () => context.go('/products'),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacing12),
            if (products.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacing32),
                  child: Column(
                    children: [
                      Icon(Icons.shopping_bag_outlined,
                          size: 48, color: AppTheme.mediumGrey),
                      const SizedBox(height: AppTheme.spacing12),
                      Text('No products yet',
                          style: AppTheme.bodyMedium
                              .copyWith(color: AppTheme.mediumGrey)),
                      const SizedBox(height: AppTheme.spacing12),
                      ElevatedButton.icon(
                        onPressed: () => context.go('/products/create'),
                        icon: const Icon(Icons.add),
                        label: const Text('Create First Product'),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryBlue),
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: (products.length > 5 ? 5 : products.length),
                itemBuilder: (context, index) {
                  final product = products[index];
                  final craftsmenNames = craftsmen
                      .where((c) => product.craftsmanIds.contains(c.id))
                      .map((c) => c.name)
                      .toList();
                  return ListTile(
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppTheme.lightGrey,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Icon(Icons.image, color: AppTheme.mediumGrey),
                    ),
                    title: Text(product.name),
                    subtitle: Text(craftsmenNames.join(', ')),
                    trailing: Text('\$${product.price.toStringAsFixed(2)}'),
                    onTap: () => context.go('/products/${product.id}/edit'),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildClickableCard({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacing16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spacing8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const Spacer(),
              Text(
                value,
                style: AppTheme.headingSmall.copyWith(color: color),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: AppTheme.labelSmall.copyWith(
                  color: AppTheme.mediumGrey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: AppTheme.primaryBlue),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacing8),
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.store,
                      size: 40, color: AppTheme.primaryBlue),
                ),
                const SizedBox(height: AppTheme.spacing8),
                const Text(
                  'nepalibazzar-yorleek Admin',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          // Main Navigation
          _buildDrawerSection(
            title: 'Catalog',
            items: [
              _buildDrawerItem(
                icon: Icons.dashboard,
                title: 'Dashboard',
                onTap: () => context.go('/'),
              ),
              _buildDrawerItem(
                icon: Icons.shopping_bag,
                title: 'Products',
                onTap: () => context.go('/products'),
              ),
              _buildDrawerItem(
                icon: Icons.person,
                title: 'Craftsmen',
                onTap: () => context.go('/craftsmen'),
              ),
              _buildDrawerItem(
                icon: Icons.category,
                title: 'Categories',
                onTap: () => context.go('/categories'),
              ),
            ],
          ),
          const Divider(),
          // Analytics
          _buildDrawerSection(
            title: 'Analytics',
            items: [
              _buildDrawerItem(
                icon: Icons.assessment,
                title: 'Reports',
                onTap: () => context.go('/reports'),
              ),
            ],
          ),
          const Divider(),
          // Settings
          _buildDrawerSection(
            title: 'Account',
            items: [
              _buildDrawerItem(
                icon: Icons.logout,
                title: 'Logout',
                onTap: () => context.go('/login'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerSection({
    required String title,
    required List<Widget> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.spacing16,
            AppTheme.spacing12,
            AppTheme.spacing16,
            AppTheme.spacing8,
          ),
          child: Text(
            title,
            style: AppTheme.labelLarge.copyWith(
              color: AppTheme.mediumGrey,
              letterSpacing: 0.5,
            ),
          ),
        ),
        ...items,
      ],
    );
  }

  ListTile _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: onTap,
    );
  }
}

class SellersPage extends StatefulWidget {
  const SellersPage({Key? key}) : super(key: key);

  @override
  State<SellersPage> createState() => _SellersPageState();
}

class _SellersPageState extends State<SellersPage> {
  late List<Seller> sellers;
  late List<Seller> filteredSellers;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    sellers = _getDefaultSellers();
    _filterSellers();
  }

  void _filterSellers() {
    filteredSellers = sellers.where((seller) {
      // Filter to approved sellers only
      final isApproved = seller.status == 'approved';

      // Filter by search query
      final matchesSearch = searchQuery.isEmpty ||
          seller.businessName
              .toLowerCase()
              .contains(searchQuery.toLowerCase()) ||
          seller.email.toLowerCase().contains(searchQuery.toLowerCase()) ||
          seller.region.toLowerCase().contains(searchQuery.toLowerCase());

      return isApproved && matchesSearch;
    }).toList();
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'approved':
        return AppTheme.successGreen;
      case 'pending':
        return AppTheme.warningYellow;
      case 'rejected':
        return AppTheme.errorRed;
      case 'suspended':
        return AppTheme.errorRed;
      default:
        return AppTheme.mediumGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, AppStrings.sellers),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacing16),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                  _filterSellers();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search sellers by name, email, or region...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacing12,
                  vertical: AppTheme.spacing12,
                ),
              ),
            ),
          ),
          // Sellers list
          Expanded(
            child: filteredSellers.isEmpty
                ? Center(
                    child: Text(
                      searchQuery.isEmpty
                          ? 'No approved sellers found'
                          : 'No sellers match your search',
                      style: AppTheme.bodyMedium,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacing16,
                      vertical: AppTheme.spacing8,
                    ),
                    itemCount: filteredSellers.length,
                    itemBuilder: (context, i) {
                      final seller = filteredSellers[i];
                      final sellerIndex = sellers.indexOf(seller);
                      return Card(
                        margin:
                            const EdgeInsets.only(bottom: AppTheme.spacing12),
                        elevation: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(AppTheme.spacing12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => context.go(
                                        '/sellers/${seller.id}/products',
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            seller.businessName,
                                            style:
                                                AppTheme.headingSmall.copyWith(
                                              color: AppTheme.primaryBlue,
                                              decoration:
                                                  TextDecoration.underline,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${seller.email} • ${seller.phone}',
                                            style: AppTheme.bodySmall.copyWith(
                                              color: AppTheme.mediumGrey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(seller.status)
                                          .withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      seller.status.toUpperCase(),
                                      style: AppTheme.labelSmall.copyWith(
                                        color: _getStatusColor(seller.status),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppTheme.spacing12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Region',
                                        style: AppTheme.labelSmall.copyWith(
                                          color: AppTheme.mediumGrey,
                                        ),
                                      ),
                                      Text(
                                        seller.region,
                                        style: AppTheme.titleMedium,
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Balance',
                                        style: AppTheme.labelSmall.copyWith(
                                          color: AppTheme.mediumGrey,
                                        ),
                                      ),
                                      Text(
                                        '\$${seller.balance.toStringAsFixed(2)}',
                                        style: AppTheme.titleMedium.copyWith(
                                          color: AppTheme.primaryBlue,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Last Product Update',
                                        style: AppTheme.labelSmall.copyWith(
                                          color: AppTheme.mediumGrey,
                                        ),
                                      ),
                                      Text(
                                        seller.lastProductUpdate == null
                                            ? 'Never'
                                            : _formatTimestamp(
                                                seller.lastProductUpdate!),
                                        style: AppTheme.titleMedium,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppTheme.spacing12),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () =>
                                          _showMessageDialog(context, seller),
                                      icon: const Icon(Icons.message, size: 18),
                                      label: const Text('Message'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.primaryBlue,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppTheme.spacing8),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () => _showReleaseFundDialog(
                                          context, seller),
                                      icon: const Icon(Icons.payment, size: 18),
                                      label: const Text('Release Fund'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.successGreen,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppTheme.spacing8),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () => context
                                          .go('/sellers/$sellerIndex/verify'),
                                      icon: const Icon(Icons.verified_user,
                                          size: 18),
                                      label: const Text('Verify'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.primaryRed,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '${weeks}w ago';
    } else {
      final months = (difference.inDays / 30).floor();
      return '${months}m ago';
    }
  }

  void _showMessageDialog(BuildContext context, Seller seller) {
    final messageCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Send Message to ${seller.businessName}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'To: ${seller.email}',
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.mediumGrey,
                ),
              ),
              const SizedBox(height: AppTheme.spacing16),
              TextField(
                controller: messageCtrl,
                decoration: InputDecoration(
                  labelText: 'Message',
                  hintText: 'Type your message here...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignLabelWithHint: true,
                ),
                maxLines: 5,
                maxLength: 500,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (messageCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Message cannot be empty')),
                );
                return;
              }

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Message sent to ${seller.businessName}'),
                ),
              );
              Navigator.pop(context);
            },
            child: Text('Send'),
          ),
        ],
      ),
    );
  }

  void _showReleaseFundDialog(BuildContext context, Seller seller) {
    String selectedTransferType = 'automatic';
    final amountCtrl = TextEditingController();
    final bankNameCtrl = TextEditingController();
    final accountCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Release Fund - ${seller.businessName}'),
        content: StatefulBuilder(
          builder: (context, setState) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current Balance: \$${seller.balance.toStringAsFixed(2)}',
                  style: AppTheme.titleMedium.copyWith(
                    color: AppTheme.primaryBlue,
                  ),
                ),
                const SizedBox(height: AppTheme.spacing16),
                TextField(
                  controller: amountCtrl,
                  decoration: InputDecoration(
                    labelText: 'Amount (USD)',
                    hintText: 'Enter amount to release',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: AppTheme.spacing16),
                Text(
                  'Transfer Type',
                  style: AppTheme.labelLarge,
                ),
                const SizedBox(height: AppTheme.spacing8),
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacing8),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.lightGrey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      RadioListTile<String>(
                        title: const Text('Automatic Transfer'),
                        subtitle: const Text('Direct bank transfer'),
                        value: 'automatic',
                        groupValue: selectedTransferType,
                        onChanged: (value) =>
                            setState(() => selectedTransferType = value!),
                      ),
                      RadioListTile<String>(
                        title: const Text('Manual Transfer'),
                        subtitle: const Text('Manual processing and tracking'),
                        value: 'manual',
                        groupValue: selectedTransferType,
                        onChanged: (value) =>
                            setState(() => selectedTransferType = value!),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.spacing16),
                if (selectedTransferType == 'manual') ...[
                  Text(
                    'Bank Details',
                    style: AppTheme.labelLarge,
                  ),
                  const SizedBox(height: AppTheme.spacing8),
                  TextField(
                    controller: bankNameCtrl,
                    decoration: InputDecoration(
                      labelText: 'Bank Name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacing12),
                  TextField(
                    controller: accountCtrl,
                    decoration: InputDecoration(
                      labelText: 'Account Number',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (amountCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Please enter amount')),
                );
                return;
              }

              final amount = double.tryParse(amountCtrl.text) ?? 0;
              if (amount <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Amount must be greater than 0')),
                );
                return;
              }

              if (selectedTransferType == 'manual' &&
                  bankNameCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Please enter bank name')),
                );
                return;
              }

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      'Fund release initiated for \$${amount.toStringAsFixed(2)}'),
                ),
              );
              Navigator.pop(context);
            },
            child: Text('Release Fund'),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// SELLER DETAIL PAGE (Overview + Messages + Reviews + Activity)
// ============================================================================

class SellerDetailPage extends StatefulWidget {
  final String sellerId;

  const SellerDetailPage({Key? key, required this.sellerId}) : super(key: key);

  @override
  State<SellerDetailPage> createState() => _SellerDetailPageState();
}

class _SellerDetailPageState extends State<SellerDetailPage> {
  late List<AdminMessage> messages;
  late List<SellerReview> reviews;
  late List<SellerActivity> activities;
  String selectedTab = 'overview'; // overview, messages, reviews, activity

  @override
  void initState() {
    super.initState();
    messages = _getAdminMessages(widget.sellerId);
    reviews = _getSellerReviews(widget.sellerId);
    activities = _getSellerActivities(widget.sellerId);
  }

  @override
  Widget build(BuildContext context) {
    final sellers = _getDefaultSellers();
    final seller = sellers.firstWhere(
      (s) => s.id == widget.sellerId,
      orElse: () => sellers.first,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(seller.businessName),
        elevation: 0,
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_bag),
            onPressed: () => context.go('/sellers/${seller.id}/products'),
            tooltip: 'View Products',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Tab navigation
          Container(
            color: AppTheme.primaryBlue.withOpacity(0.05),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildTab('overview', 'Overview', Icons.info),
                  _buildTab('messages', 'Messages (${messages.length})',
                      Icons.message),
                  _buildTab(
                      'reviews', 'Reviews (${reviews.length})', Icons.star),
                  _buildTab('activity', 'Activity (${activities.length})',
                      Icons.history),
                ],
              ),
            ),
          ),
          // Content
          Expanded(
            child: selectedTab == 'overview'
                ? _buildOverviewTab(seller)
                : selectedTab == 'messages'
                    ? _buildMessagesTab()
                    : selectedTab == 'reviews'
                        ? _buildReviewsTab()
                        : _buildActivityTab(),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String tab, String label, IconData icon) {
    final isSelected = selectedTab == tab;
    return InkWell(
      onTap: () => setState(() => selectedTab = tab),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacing16,
          vertical: AppTheme.spacing12,
        ),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? AppTheme.primaryBlue : AppTheme.mediumGrey,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppTheme.primaryBlue : AppTheme.mediumGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab(Seller seller) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Seller Stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatCard(
                  'Rating', '${seller.rating}/5', AppTheme.primaryBlue),
              _buildStatCard(
                  'Sales', seller.totalSales.toString(), AppTheme.successGreen),
              _buildStatCard('Reviews', seller.totalReviews.toString(),
                  AppTheme.warningYellow),
            ],
          ),
          const SizedBox(height: AppTheme.spacing24),
          // Business Information
          Text('Business Information', style: AppTheme.headingMedium),
          const SizedBox(height: AppTheme.spacing12),
          _buildInfoRow('Business Name', seller.businessName),
          _buildInfoRow('Email', seller.email),
          _buildInfoRow('Phone', seller.phone),
          _buildInfoRow('Region', seller.region),
          _buildInfoRow('Username', seller.username ?? 'Not set'),
          _buildInfoRow('Status', seller.status.toUpperCase()),
          _buildInfoRow('Verified', seller.isVerified ? 'Yes' : 'No'),
          _buildInfoRow(
            'Registered',
            '${seller.registeredAt.day}/${seller.registeredAt.month}/${seller.registeredAt.year}',
          ),
          _buildInfoRow('Balance', '\$${seller.balance.toStringAsFixed(2)}'),
          const SizedBox(height: AppTheme.spacing24),
          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Implementation for send message
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Message dialog would open')),
                    );
                  },
                  icon: const Icon(Icons.send),
                  label: const Text('Send Message'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacing12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    context.go('/sellers/${seller.id}/products');
                  },
                  icon: const Icon(Icons.shopping_bag),
                  label: const Text('View Products'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacing12),
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTheme.labelSmall.copyWith(
                  color: AppTheme.mediumGrey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacing12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTheme.labelMedium.copyWith(
              color: AppTheme.mediumGrey,
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTheme.bodyMedium.copyWith(
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.spacing16),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final msg = messages[index];
        return Card(
          margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacing12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      msg.adminName,
                      style: AppTheme.labelMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: msg.isFromAdmin
                            ? AppTheme.primaryBlue
                            : AppTheme.successGreen,
                      ),
                    ),
                    Text(
                      _formatDate(msg.sentAt),
                      style: AppTheme.labelSmall.copyWith(
                        color: AppTheme.mediumGrey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacing12),
                  decoration: BoxDecoration(
                    color: msg.isFromAdmin
                        ? AppTheme.primaryBlue.withOpacity(0.05)
                        : AppTheme.successGreen.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    msg.message,
                    style: AppTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReviewsTab() {
    if (reviews.isEmpty) {
      return Center(
        child: Text('No reviews yet', style: AppTheme.bodyMedium),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.spacing16),
      itemCount: reviews.length,
      itemBuilder: (context, index) {
        final review = reviews[index];
        return Card(
          margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacing12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      review.reviewerName,
                      style: AppTheme.labelMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: List.generate(5, (i) {
                        return Icon(
                          Icons.star,
                          size: 16,
                          color: i < review.rating.toInt()
                              ? Colors.amber
                              : Colors.grey,
                        );
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(review.reviewText, style: AppTheme.bodySmall),
                const SizedBox(height: 8),
                Text(
                  _formatDate(review.createdAt),
                  style: AppTheme.labelSmall.copyWith(
                    color: AppTheme.mediumGrey,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActivityTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.spacing16),
      itemCount: activities.length,
      itemBuilder: (context, index) {
        final activity = activities[index];
        final color = _getActivityColor(activity.activityType);

        return Card(
          margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacing12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getActivityIcon(activity.activityType),
                    color: color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppTheme.spacing12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity.description,
                        style: AppTheme.bodySmall.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatDate(activity.timestamp),
                        style: AppTheme.labelSmall.copyWith(
                          color: AppTheme.mediumGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getActivityColor(String type) {
    switch (type) {
      case 'product_upload':
        return AppTheme.successGreen;
      case 'product_held':
        return AppTheme.warningYellow;
      case 'product_updated':
        return AppTheme.primaryBlue;
      case 'payment_received':
        return Colors.green;
      case 'message_sent':
        return Colors.blue;
      default:
        return AppTheme.mediumGrey;
    }
  }

  IconData _getActivityIcon(String type) {
    switch (type) {
      case 'product_upload':
        return Icons.add_circle;
      case 'product_held':
        return Icons.pause_circle;
      case 'product_updated':
        return Icons.update;
      case 'payment_received':
        return Icons.attach_money;
      case 'message_sent':
        return Icons.mail;
      default:
        return Icons.history;
    }
  }

  String _formatDate(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}

// ============================================================================
// SELLER PRODUCTS PAGE
// ============================================================================

class SellerProductsPage extends StatefulWidget {
  final String sellerId;

  const SellerProductsPage({Key? key, required this.sellerId})
      : super(key: key);

  @override
  State<SellerProductsPage> createState() => _SellerProductsPageState();
}

class _SellerProductsPageState extends State<SellerProductsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, 'Seller Products'),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_bag_outlined,
                size: 64, color: AppTheme.mediumGrey),
            const SizedBox(height: 16),
            Text(
              'Seller Management Coming Soon',
              style:
                  AppTheme.headingMedium.copyWith(color: AppTheme.mediumGrey),
            ),
            const SizedBox(height: 8),
            Text(
              'In the MVP, all products are managed from the Products page',
              style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGrey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/products'),
              child: const Text('Go to Products'),
            ),
          ],
        ),
      ),
    );
  }
}

class SellerVerificationPage extends StatelessWidget {
  final String sellerId;

  const SellerVerificationPage({Key? key, required this.sellerId})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, '${AppStrings.verify} Seller $sellerId'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.businessInfo,
                      style: AppTheme.headingMedium,
                    ),
                    const SizedBox(height: AppTheme.spacing12),
                    ListTile(
                      title: Text(AppStrings.businessName),
                      subtitle: const Text('Traditional Crafts Nepal'),
                    ),
                    ListTile(
                      title: Text(AppStrings.email),
                      subtitle: const Text('seller@example.com'),
                    ),
                    ListTile(
                      title: const Text('Region'),
                      subtitle: const Text('Kathmandu'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacing16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.documents,
                      style: AppTheme.headingMedium,
                    ),
                    const SizedBox(height: AppTheme.spacing12),
                    ListTile(
                      title: Text(AppStrings.identityProof),
                      subtitle: const Text('Citizenship ID'),
                      trailing: const Icon(Icons.check_circle,
                          color: AppTheme.successGreen),
                    ),
                    ListTile(
                      title: Text(AppStrings.businessRegistration),
                      trailing: const Icon(Icons.hourglass_empty,
                          color: AppTheme.warningYellow),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacing24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => context.go(
                      '/sellers/$sellerId/onboarding-complete?name=Traditional%20Crafts%20Nepal&email=seller@example.com',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successGreen,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: AppTheme.spacing12),
                      child: Text(
                        AppStrings.approve,
                        style: AppTheme.buttonText,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing16),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.go('/sellers'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: AppTheme.spacing12),
                      child: Text(AppStrings.reject),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// ONBOARDING COMPLETION & EMAIL
// ============================================================================

class OnboardingCompletionPage extends StatefulWidget {
  final String sellerId;
  final String sellerName;
  final String sellerEmail;

  const OnboardingCompletionPage({
    Key? key,
    required this.sellerId,
    required this.sellerName,
    required this.sellerEmail,
  }) : super(key: key);

  @override
  State<OnboardingCompletionPage> createState() =>
      _OnboardingCompletionPageState();
}

class _OnboardingCompletionPageState extends State<OnboardingCompletionPage> {
  late String generatedPassword;
  bool emailSent = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    // Generate only temporary password (seller will create their own username)
    generatedPassword = _generateTemporaryPassword();
  }

  String _generateTemporaryPassword() {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#';
    String password = '';
    for (int i = 0; i < 12; i++) {
      password += chars[(password.length.hashCode) % chars.length];
    }
    return 'TempPass${DateTime.now().millisecond}';
  }

  void _sendOnboardingEmail() {
    setState(() => isLoading = true);

    // Simulate email sending
    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        emailSent = true;
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Onboarding email sent to ${widget.sellerEmail}',
          ),
          backgroundColor: AppTheme.successGreen,
          duration: const Duration(seconds: 3),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, 'Seller Onboarding - ${widget.sellerName}'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Success message
            Card(
              color: AppTheme.successGreen.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: AppTheme.successGreen,
                      size: 32,
                    ),
                    const SizedBox(width: AppTheme.spacing12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Seller Verified Successfully',
                            style: AppTheme.headingMedium.copyWith(
                              color: AppTheme.successGreen,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${widget.sellerName} is now approved to start selling',
                            style: AppTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacing24),

            // Seller Information
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Seller Details',
                      style: AppTheme.headingMedium,
                    ),
                    const SizedBox(height: AppTheme.spacing12),
                    ListTile(
                      title: const Text('Business Name'),
                      subtitle: Text(widget.sellerName),
                    ),
                    ListTile(
                      title: const Text('Email'),
                      subtitle: Text(widget.sellerEmail),
                    ),
                    ListTile(
                      title: const Text('Seller ID'),
                      subtitle: Text(widget.sellerId),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacing24),

            // Temporary Password Only
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Temporary Login Password',
                      style: AppTheme.headingMedium,
                    ),
                    const SizedBox(height: AppTheme.spacing12),
                    Container(
                      padding: const EdgeInsets.all(AppTheme.spacing12),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'How It Works:',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            '1. Seller logs in with their email address\n'
                            '2. They enter this temporary password\n'
                            '3. On first login, they create their own unique username\n'
                            '4. They also create a strong password to replace this temporary one',
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacing16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Temporary Password',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              SelectableText(
                                generatedPassword,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Password copied'),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spacing12),
                    Container(
                      padding: const EdgeInsets.all(AppTheme.spacing12),
                      decoration: BoxDecoration(
                        color: Colors.amber[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info, color: Colors.amber[700]),
                          const SizedBox(width: AppTheme.spacing8),
                          Expanded(
                            child: Text(
                              'Seller will create their own username on first login',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.amber[900],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacing24),

            // Email Preview
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Onboarding Email Preview',
                      style: AppTheme.headingMedium,
                    ),
                    const SizedBox(height: AppTheme.spacing12),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      padding: const EdgeInsets.all(AppTheme.spacing12),
                      child: SelectableText(
                        OnboardingEmail.generateEmailBody(
                          widget.sellerName,
                          generatedPassword,
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.6,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacing24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.go('/sellers'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: AppTheme.spacing12),
                      child: const Text('Back to Sellers'),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing12),
                Expanded(
                  child: ElevatedButton(
                    onPressed:
                        isLoading || emailSent ? null : _sendOnboardingEmail,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successGreen,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: AppTheme.spacing12),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Text(
                              emailSent
                                  ? 'Email Sent ✓'
                                  : 'Send Onboarding Email',
                              style: AppTheme.buttonText,
                            ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacing12),
            if (emailSent)
              Container(
                padding: const EdgeInsets.all(AppTheme.spacing12),
                decoration: BoxDecoration(
                  color: AppTheme.successGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: AppTheme.successGreen),
                    const SizedBox(width: AppTheme.spacing8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Email Sent Successfully',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.successGreen,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Seller will receive sign-in instructions at ${widget.sellerEmail}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// PAYMENT MANAGEMENT
// ============================================================================

class PaymentManagementPage extends StatefulWidget {
  const PaymentManagementPage({Key? key}) : super(key: key);

  @override
  State<PaymentManagementPage> createState() => _PaymentManagementPageState();
}

class _PaymentManagementPageState extends State<PaymentManagementPage> {
  late List<PaymentRequest> paymentRequests;

  @override
  void initState() {
    super.initState();
    paymentRequests = _getDefaultPayments();
  }

  List<PaymentRequest> _getDefaultPayments() {
    return [
      PaymentRequest(
        id: '1',
        sellerId: '1',
        sellerName: 'Traditional Crafts Nepal',
        amount: 5000.0,
        status: 'initiated',
        transferType: 'manual',
        bankName: 'Nepal Bank Limited',
        accountNumber: '****1234',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        remarks: 'Payment for completed orders',
      ),
      PaymentRequest(
        id: '2',
        sellerId: '2',
        sellerName: 'Himalayan Textiles',
        amount: 3500.0,
        status: 'pending',
        transferType: 'manual',
        bankName: 'Everest Bank',
        accountNumber: '****5678',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      PaymentRequest(
        id: '3',
        sellerId: '4',
        sellerName: 'Golden Jewelry Works',
        amount: 7200.0,
        status: 'completed',
        transferType: 'automatic',
        bankName: 'Standard Chartered Bank',
        accountNumber: '****9999',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        completedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      PaymentRequest(
        id: '4',
        sellerId: '5',
        sellerName: 'Modern Art Gallery',
        amount: 2100.0,
        status: 'rejected',
        transferType: 'manual',
        bankName: 'Bank of Kathmandu',
        accountNumber: '****4321',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        remarks: 'Account details were incorrect',
      ),
    ];
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return AppTheme.successGreen;
      case 'pending':
        return AppTheme.warningYellow;
      case 'initiated':
        return AppTheme.infoBluey;
      case 'rejected':
        return AppTheme.errorRed;
      default:
        return AppTheme.mediumGrey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'completed':
        return Icons.check_circle;
      case 'pending':
        return Icons.hourglass_empty;
      case 'initiated':
        return Icons.pending;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, 'Payment Management'),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: paymentRequests.length,
        itemBuilder: (context, i) {
          final payment = paymentRequests[i];
          return Card(
            margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacing12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              payment.sellerName,
                              style: AppTheme.headingSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Ref: ${payment.id}',
                              style: AppTheme.labelSmall.copyWith(
                                color: AppTheme.mediumGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color:
                              _getStatusColor(payment.status).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _getStatusIcon(payment.status),
                              size: 14,
                              color: _getStatusColor(payment.status),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              payment.status.toUpperCase(),
                              style: AppTheme.labelSmall.copyWith(
                                color: _getStatusColor(payment.status),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacing12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Amount',
                            style: AppTheme.labelSmall.copyWith(
                              color: AppTheme.mediumGrey,
                            ),
                          ),
                          Text(
                            'NPR ${payment.amount.toStringAsFixed(0)}',
                            style: AppTheme.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryBlue,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Type',
                            style: AppTheme.labelSmall.copyWith(
                              color: AppTheme.mediumGrey,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: payment.transferType == 'automatic'
                                  ? AppTheme.successGreen.withOpacity(0.15)
                                  : AppTheme.warningYellow.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              payment.transferType.toUpperCase(),
                              style: AppTheme.labelSmall.copyWith(
                                color: payment.transferType == 'automatic'
                                    ? AppTheme.successGreen
                                    : AppTheme.warningYellow,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacing12),
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spacing12),
                    decoration: BoxDecoration(
                      color: AppTheme.lightGrey,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bank',
                              style: AppTheme.labelSmall.copyWith(
                                color: AppTheme.mediumGrey,
                              ),
                            ),
                            Text(
                              payment.bankName,
                              style: AppTheme.bodySmall,
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Account',
                              style: AppTheme.labelSmall.copyWith(
                                color: AppTheme.mediumGrey,
                              ),
                            ),
                            Text(
                              payment.accountNumber,
                              style: AppTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacing12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Created: ${payment.createdAt.toString().split(' ')[0]}',
                        style: AppTheme.labelSmall.copyWith(
                          color: AppTheme.mediumGrey,
                        ),
                      ),
                      if (payment.status == 'initiated')
                        ElevatedButton.icon(
                          onPressed: () =>
                              _showStatusUpdateDialog(context, payment, i),
                          icon: const Icon(Icons.edit, size: 16),
                          label: const Text('Update Status'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryBlue,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (payment.remarks != null)
                    Padding(
                      padding: const EdgeInsets.only(
                        top: AppTheme.spacing12,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(AppTheme.spacing8),
                        decoration: BoxDecoration(
                          color: AppTheme.errorRed.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppTheme.errorRed.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info,
                              size: 16,
                              color: AppTheme.errorRed,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                payment.remarks!,
                                style: AppTheme.labelSmall.copyWith(
                                  color: AppTheme.errorRed,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showStatusUpdateDialog(
      BuildContext context, PaymentRequest payment, int index) {
    String selectedStatus = payment.status;
    final remarksCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update Payment Status - ${payment.sellerName}'),
        content: StatefulBuilder(
          builder: (context, setState) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current Status: ${payment.status.toUpperCase()}',
                  style: AppTheme.labelMedium,
                ),
                const SizedBox(height: AppTheme.spacing12),
                Text(
                  'New Status',
                  style: AppTheme.labelLarge,
                ),
                const SizedBox(height: AppTheme.spacing8),
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacing8),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.lightGrey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      RadioListTile<String>(
                        title: const Text('Pending'),
                        value: 'pending',
                        groupValue: selectedStatus,
                        onChanged: (value) =>
                            setState(() => selectedStatus = value!),
                      ),
                      RadioListTile<String>(
                        title: const Text('Completed'),
                        value: 'completed',
                        groupValue: selectedStatus,
                        onChanged: (value) =>
                            setState(() => selectedStatus = value!),
                      ),
                      RadioListTile<String>(
                        title: const Text('Rejected'),
                        value: 'rejected',
                        groupValue: selectedStatus,
                        onChanged: (value) =>
                            setState(() => selectedStatus = value!),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.spacing16),
                TextField(
                  controller: remarksCtrl,
                  decoration: InputDecoration(
                    labelText: 'Remarks (Optional)',
                    hintText: 'Add notes about this status change...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignLabelWithHint: true,
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                paymentRequests[index] = paymentRequests[index].copyWith(
                  status: selectedStatus,
                  completedAt:
                      selectedStatus == 'completed' ? DateTime.now() : null,
                  remarks:
                      remarksCtrl.text.trim().isEmpty ? null : remarksCtrl.text,
                );
              });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      'Payment status updated to ${selectedStatus.toUpperCase()}'),
                ),
              );
              Navigator.pop(context);
            },
            child: Text('Update'),
          ),
        ],
      ),
    );
  }
}

class DisputesPage extends StatelessWidget {
  const DisputesPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, AppStrings.disputes),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: 3,
        itemBuilder: (context, i) => Card(
          child: ListTile(
            leading: const Icon(Icons.warning, color: AppTheme.warningYellow),
            title: Text('Dispute ${i + 1}'),
            subtitle: Text(AppStrings.pending),
            trailing: ElevatedButton(
              onPressed: () {},
              child: Text(AppStrings.review),
            ),
          ),
        ),
      ),
    );
  }
}

class ReportsPage extends StatelessWidget {
  const ReportsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, AppStrings.reports),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.totalRevenue,
                      style: AppTheme.headingMedium,
                    ),
                    const SizedBox(height: AppTheme.spacing12),
                    Text(
                      'NPL 5,234,000',
                      style: AppTheme.headingSmall,
                    ),
                    const SizedBox(height: AppTheme.spacing8),
                    Text(
                      '${AppStrings.platformFee}: NPL 523,400',
                      style: AppTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacing16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.revenueGrowth,
                      style: AppTheme.headingMedium,
                    ),
                    const SizedBox(height: AppTheme.spacing12),
                    Text(
                      '${AppStrings.newUsers} (Month): +234',
                      style: AppTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppTheme.spacing8),
                    Text(
                      '${AppStrings.newSellers} (Month): +12',
                      style: AppTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppTheme.spacing8),
                    Text(
                      '${AppStrings.totalOrders}: 2,345',
                      style: AppTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// CATEGORIES MANAGEMENT
// ============================================================================

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({Key? key}) : super(key: key);

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  late List<Category> categories;

  @override
  void initState() {
    super.initState();
    categories = _getDefaultCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, AppStrings.categories),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCategoryDialog(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: categories.length,
        itemBuilder: (context, i) {
          final category = categories[i];
          return Card(
            margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
            elevation: 1,
            child: InkWell(
              onTap: () => _showEditCategoryDialog(context, i),
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacing12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryBlue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  _getIconForCategory(category.icon),
                                  color: AppTheme.primaryBlue,
                                ),
                              ),
                              const SizedBox(width: AppTheme.spacing12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      category.name,
                                      style: AppTheme.headingSmall,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      category.description,
                                      style: AppTheme.bodySmall.copyWith(
                                        color: AppTheme.mediumGrey,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spacing12),
                    // Keywords section
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: category.keywords.take(4).map((keyword) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryBlue.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            keyword,
                            style: AppTheme.labelSmall.copyWith(
                              color: AppTheme.primaryBlue,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    if (category.keywords.length > 4)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '+${category.keywords.length - 4} more keywords',
                          style: AppTheme.labelSmall.copyWith(
                            color: AppTheme.mediumGrey,
                          ),
                        ),
                      ),
                    const SizedBox(height: AppTheme.spacing8),
                    // Tags section
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: category.tags.map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryRed.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '#$tag',
                            style: AppTheme.labelSmall.copyWith(
                              color: AppTheme.primaryRed,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppTheme.spacing8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Created: ${category.createdAt.toString().split(' ')[0]}',
                          style: AppTheme.labelSmall.copyWith(
                            color: AppTheme.mediumGrey,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: category.isActive
                                ? AppTheme.successGreen.withOpacity(0.15)
                                : AppTheme.errorRed.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            category.isActive ? 'Active' : 'Inactive',
                            style: AppTheme.labelSmall.copyWith(
                              color: category.isActive
                                  ? AppTheme.successGreen
                                  : AppTheme.errorRed,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _getIconForCategory(String iconName) {
    switch (iconName) {
      case 'scarves':
        return Icons.checkroom;
      case 'diamond':
        return Icons.diamond;
      case 'pottery':
        return Icons.palette;
      case 'palette':
        return Icons.palette;
      case 'handyman':
        return Icons.handyman;
      default:
        return Icons.category;
    }
  }

  void _showAddCategoryDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final keywordsCtrl = TextEditingController();
    final tagsCtrl = TextEditingController();
    String selectedIcon = 'category';
    bool isActive = true;
    String? selectedParentId;
    String? imageUrl;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.addCategory),
        content: StatefulBuilder(
          builder: (context, setState) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Basic Information',
                  style: AppTheme.labelLarge,
                ),
                const SizedBox(height: AppTheme.spacing12),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: AppStrings.categoryName,
                    hintText: 'e.g., Shawls, Jewelry',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacing12),
                TextField(
                  controller: descCtrl,
                  decoration: InputDecoration(
                    labelText: AppStrings.categoryDescription,
                    hintText: 'Describe the category...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: AppTheme.spacing16),
                Text(
                  'Category Hierarchy',
                  style: AppTheme.labelLarge,
                ),
                const SizedBox(height: AppTheme.spacing8),
                DropdownButtonFormField<String?>(
                  value: selectedParentId,
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text('None (Top-level category)'),
                    ),
                    ...categories
                        .where((cat) => cat.parentCategoryId == null)
                        .map((cat) => DropdownMenuItem(
                              value: cat.id,
                              child: Text(cat.name),
                            ))
                        .toList(),
                  ],
                  onChanged: (value) =>
                      setState(() => selectedParentId = value),
                  decoration: InputDecoration(
                    labelText: 'Parent Category',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                // Image section only for top-level categories
                if (selectedParentId == null) ...[
                  const SizedBox(height: AppTheme.spacing16),
                  Text(
                    'Category Image',
                    style: AppTheme.labelLarge,
                  ),
                  const SizedBox(height: AppTheme.spacing8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppTheme.spacing16),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppTheme.mediumGrey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: imageUrl == null
                        ? Column(
                            children: [
                              Icon(Icons.image,
                                  size: 48, color: AppTheme.mediumGrey),
                              const SizedBox(height: 8),
                              Text('Background image for category page',
                                  style: AppTheme.bodySmall),
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.upload),
                                label: const Text('Upload Image'),
                                onPressed: () {
                                  // Placeholder for image upload
                                  // In a real app, use image_picker package
                                  setState(() {
                                    imageUrl =
                                        'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/categories/placeholder.jpg';
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Image uploaded')),
                                  );
                                },
                              ),
                            ],
                          )
                        : Column(
                            children: [
                              Container(
                                width: double.infinity,
                                height: 120,
                                decoration: BoxDecoration(
                                  color: AppTheme.lightGrey,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Icon(Icons.image,
                                    size: 48, color: AppTheme.mediumGrey),
                              ),
                              const SizedBox(height: 12),
                              Text('Image uploaded',
                                  style: AppTheme.bodySmall.copyWith(
                                    color: AppTheme.primaryBlue,
                                  )),
                              const SizedBox(height: 8),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.clear),
                                label: const Text('Remove Image'),
                                onPressed: () =>
                                    setState(() => imageUrl = null),
                              ),
                            ],
                          ),
                  ),
                ],
                const SizedBox(height: AppTheme.spacing16),
                Text(
                  'Search Metadata',
                  style: AppTheme.labelLarge,
                ),
                const SizedBox(height: AppTheme.spacing8),
                Text(
                  'Keywords (comma-separated)',
                  style: AppTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: keywordsCtrl,
                  decoration: InputDecoration(
                    hintText: 'e.g., shawl, wrap, wool, pashmina',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: AppTheme.spacing12),
                Text(
                  'Tags (comma-separated)',
                  style: AppTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: tagsCtrl,
                  decoration: InputDecoration(
                    hintText: 'e.g., textiles, clothing, accessories',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: AppTheme.spacing16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Active', style: AppTheme.labelMedium),
                    Switch(
                      value: isActive,
                      onChanged: (value) => setState(() => isActive = value),
                      activeColor: AppTheme.primaryBlue,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Category name is required')),
                );
                return;
              }

              final newCategory = Category(
                id: '${categories.length + 1}',
                name: nameCtrl.text.trim(),
                description: descCtrl.text.trim(),
                icon: selectedIcon,
                imageUrl: imageUrl,
                keywords: keywordsCtrl.text
                    .split(',')
                    .map((k) => k.trim())
                    .where((k) => k.isNotEmpty)
                    .toList(),
                tags: tagsCtrl.text
                    .split(',')
                    .map((t) => t.trim())
                    .where((t) => t.isNotEmpty)
                    .toList(),
                parentCategoryId: selectedParentId,
                isActive: isActive,
                displayOrder: categories.length + 1,
                createdAt: DateTime.now(),
              );

              setState(() => categories.add(newCategory));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(
                        'Category "${newCategory.name}" created successfully')),
              );
            },
            child: Text(AppStrings.add),
          ),
        ],
      ),
    );
  }

  void _showEditCategoryDialog(BuildContext context, int index) {
    final category = categories[index];
    final nameCtrl = TextEditingController(text: category.name);
    final descCtrl = TextEditingController(text: category.description);
    final keywordsCtrl =
        TextEditingController(text: category.keywords.join(', '));
    final tagsCtrl = TextEditingController(text: category.tags.join(', '));
    bool isActive = category.isActive;
    String? selectedParentId = category.parentCategoryId;
    String? imageUrl = category.imageUrl;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        insetPadding: const EdgeInsets.all(AppTheme.spacing16),
        titlePadding: const EdgeInsets.fromLTRB(AppTheme.spacing24,
            AppTheme.spacing16, AppTheme.spacing8, AppTheme.spacing16),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${AppStrings.editCategory}: ${category.name}'),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
            maxWidth: 600,
          ),
          child: StatefulBuilder(
            builder: (context, setState) => SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Basic Information',
                    style: AppTheme.labelLarge,
                  ),
                  const SizedBox(height: AppTheme.spacing12),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: AppStrings.categoryName,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacing12),
                  TextField(
                    controller: descCtrl,
                    decoration: InputDecoration(
                      labelText: AppStrings.categoryDescription,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: AppTheme.spacing16),
                  Text(
                    'Category Hierarchy',
                    style: AppTheme.labelLarge,
                  ),
                  const SizedBox(height: AppTheme.spacing8),
                  DropdownButtonFormField<String?>(
                    value: selectedParentId,
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text('None (Top-level category)'),
                      ),
                      ...categories
                          .asMap()
                          .entries
                          .where((e) =>
                              e.value.parentCategoryId == null &&
                              e.key != index)
                          .map((e) => DropdownMenuItem(
                                value: e.value.id,
                                child: Text(e.value.name),
                              ))
                          .toList(),
                    ],
                    onChanged: (value) =>
                        setState(() => selectedParentId = value),
                    decoration: InputDecoration(
                      labelText: 'Parent Category',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  // Image section only for top-level categories
                  if (selectedParentId == null) ...[
                    const SizedBox(height: AppTheme.spacing16),
                    Text(
                      'Category Image',
                      style: AppTheme.labelLarge,
                    ),
                    const SizedBox(height: AppTheme.spacing8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppTheme.spacing16),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppTheme.mediumGrey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: imageUrl == null
                          ? Column(
                              children: [
                                Icon(Icons.image,
                                    size: 48, color: AppTheme.mediumGrey),
                                const SizedBox(height: 8),
                                Text('Background image for category page',
                                    style: AppTheme.bodySmall),
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  icon: const Icon(Icons.upload),
                                  label: const Text('Upload Image'),
                                  onPressed: () {
                                    // Placeholder for image upload
                                    // In a real app, use image_picker package
                                    setState(() {
                                      imageUrl =
                                          'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/categories/placeholder.jpg';
                                    });
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text('Image uploaded')),
                                    );
                                  },
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                Container(
                                  width: double.infinity,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    color: AppTheme.lightGrey,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Icon(Icons.image,
                                      size: 48, color: AppTheme.mediumGrey),
                                ),
                                const SizedBox(height: 12),
                                Text('Image uploaded',
                                    style: AppTheme.bodySmall.copyWith(
                                      color: AppTheme.primaryBlue,
                                    )),
                                const SizedBox(height: 8),
                                ElevatedButton.icon(
                                  icon: const Icon(Icons.clear),
                                  label: const Text('Remove Image'),
                                  onPressed: () =>
                                      setState(() => imageUrl = null),
                                ),
                              ],
                            ),
                    ),
                  ],
                  const SizedBox(height: AppTheme.spacing16),
                  Text(
                    'Search Metadata',
                    style: AppTheme.labelLarge,
                  ),
                  const SizedBox(height: AppTheme.spacing8),
                  Text(
                    'Keywords (comma-separated)',
                    style: AppTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  TextField(
                    controller: keywordsCtrl,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: AppTheme.spacing12),
                  Text(
                    'Tags (comma-separated)',
                    style: AppTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  TextField(
                    controller: tagsCtrl,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: AppTheme.spacing16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Active', style: AppTheme.labelMedium),
                      Switch(
                        value: isActive,
                        onChanged: (value) => setState(() => isActive = value),
                        activeColor: AppTheme.primaryBlue,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        actionsPadding: const EdgeInsets.all(AppTheme.spacing16),
        actions: [
          // Delete button (less prominent)
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _deleteCategory(index);
            },
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            label: const Text('Delete', style: TextStyle(color: Colors.red)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.red),
            ),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Category name is required')),
                );
                return;
              }

              final updatedCategory = category.copyWith(
                name: nameCtrl.text.trim(),
                description: descCtrl.text.trim(),
                imageUrl: imageUrl,
                keywords: keywordsCtrl.text
                    .split(',')
                    .map((k) => k.trim())
                    .where((k) => k.isNotEmpty)
                    .toList(),
                tags: tagsCtrl.text
                    .split(',')
                    .map((t) => t.trim())
                    .where((t) => t.isNotEmpty)
                    .toList(),
                parentCategoryId: selectedParentId,
                isActive: isActive,
              );

              setState(() => categories[index] = updatedCategory);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Category updated successfully')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
            ),
            child: Text(AppStrings.update),
          ),
        ],
      ),
    );
  }

  void _deleteCategory(int index) {
    final categoryName = categories[index].name;
    setState(() => categories.removeAt(index));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Category "$categoryName" deleted')),
    );
  }
}

// ============================================================================
// CRAFTSMAN MANAGEMENT PAGE
// ============================================================================

class CraftsmanManagementPage extends StatefulWidget {
  const CraftsmanManagementPage({Key? key}) : super(key: key);

  @override
  State<CraftsmanManagementPage> createState() =>
      _CraftsmanManagementPageState();
}

class _CraftsmanManagementPageState extends State<CraftsmanManagementPage> {
  late List<Craftsman> craftsmen;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    craftsmen = _getDefaultCraftsmen();
  }

  void _addCraftsman() {
    showDialog(
      context: context,
      builder: (context) => CraftsmanFormDialog(
        onSave: (craftsman) {
          setState(() {
            craftsmen.add(craftsman);
          });
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Craftsman added successfully')),
          );
        },
      ),
    );
  }

  void _editCraftsman(Craftsman craftsman) {
    showDialog(
      context: context,
      builder: (context) => CraftsmanFormDialog(
        initialCraftsman: craftsman,
        onSave: (updated) {
          setState(() {
            final index = craftsmen.indexWhere((c) => c.id == craftsman.id);
            if (index >= 0) {
              craftsmen[index] = updated;
            }
          });
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Craftsman updated successfully')),
          );
        },
        onDelete: () => _deleteCraftsman(craftsman.id),
      ),
    );
  }

  void _deleteCraftsman(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Craftsman?'),
        content: const Text(
            'This action cannot be undone. All associated products will remain.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                craftsmen.removeWhere((c) => c.id == id);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Craftsman deleted')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = craftsmen
        .where((c) =>
            c.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
            c.bio.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: buildAppBar(context, 'Craftsmen Management'),
      body: Column(
        children: [
          // Search and add button
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacing16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (value) => setState(() => searchQuery = value),
                    decoration: InputDecoration(
                      hintText: 'Search craftsmen...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing12),
                ElevatedButton.icon(
                  onPressed: _addCraftsman,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Craftsman'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
          // Craftsmen list
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      searchQuery.isEmpty
                          ? 'No craftsmen yet'
                          : 'No craftsmen matching "$searchQuery"',
                      style: AppTheme.bodyMedium,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(AppTheme.spacing16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final craftsman = filtered[index];
                      return Card(
                        margin:
                            const EdgeInsets.only(bottom: AppTheme.spacing12),
                        child: InkWell(
                          onTap: () => _editCraftsman(craftsman),
                          child: Padding(
                            padding: const EdgeInsets.all(AppTheme.spacing12),
                            child: Row(
                              children: [
                                // Profile image
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: AppTheme.lightGrey,
                                    borderRadius: BorderRadius.circular(8),
                                    image: craftsman.profileImageUrl != null
                                        ? DecorationImage(
                                            image: NetworkImage(
                                                craftsman.profileImageUrl!),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                  ),
                                  child: craftsman.profileImageUrl == null
                                      ? Icon(
                                          Icons.person,
                                          color: AppTheme.mediumGrey,
                                          size: 40,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: AppTheme.spacing16),
                                // Craftsman info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        craftsman.name,
                                        style: AppTheme.labelMedium.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        craftsman.bio,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTheme.bodySmall.copyWith(
                                          color: AppTheme.mediumGrey,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 4,
                                        children: craftsman.specialties
                                            .map((specialty) => Chip(
                                                  label: Text(
                                                    specialty,
                                                    style: AppTheme.labelSmall,
                                                  ),
                                                  backgroundColor: AppTheme
                                                      .primaryBlue
                                                      .withOpacity(0.1),
                                                ))
                                            .toList(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// CRAFTSMAN FORM DIALOG
// ============================================================================

class CraftsmanFormDialog extends StatefulWidget {
  final Craftsman? initialCraftsman;
  final Function(Craftsman) onSave;
  final Function()? onDelete;

  const CraftsmanFormDialog({
    Key? key,
    this.initialCraftsman,
    required this.onSave,
    this.onDelete,
  }) : super(key: key);

  @override
  State<CraftsmanFormDialog> createState() => _CraftsmanFormDialogState();
}

class _CraftsmanFormDialogState extends State<CraftsmanFormDialog> {
  late TextEditingController nameController;
  late TextEditingController bioController;
  late List<String> specialties;
  final specialtyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final craftsman = widget.initialCraftsman ?? Craftsman.empty();
    nameController = TextEditingController(text: craftsman.name);
    bioController = TextEditingController(text: craftsman.bio);
    specialties = List.from(craftsman.specialties);
  }

  @override
  void dispose() {
    nameController.dispose();
    bioController.dispose();
    specialtyController.dispose();
    super.dispose();
  }

  void _addSpecialty() {
    if (specialtyController.text.isNotEmpty) {
      setState(() {
        specialties.add(specialtyController.text);
        specialtyController.clear();
      });
    }
  }

  void _save() {
    if (nameController.text.isEmpty || bioController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    final craftsman = (widget.initialCraftsman ?? Craftsman.empty()).copyWith(
      id: widget.initialCraftsman?.id ??
          'craft_${DateTime.now().millisecondsSinceEpoch}',
      name: nameController.text,
      bio: bioController.text,
      specialties: specialties,
      createdAt: widget.initialCraftsman?.createdAt ?? DateTime.now(),
    );

    widget.onSave(craftsman);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(AppTheme.spacing16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
          maxWidth: 600,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with title and close button
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.initialCraftsman == null
                        ? 'Add Craftsman'
                        : 'Edit Craftsman',
                    style: AppTheme.headingMedium,
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppTheme.spacing24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Name',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacing16),
                    TextField(
                      controller: bioController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: 'Bio',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacing16),
                    Text('Specialties', style: AppTheme.labelMedium),
                    const SizedBox(height: AppTheme.spacing8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: specialtyController,
                            decoration: InputDecoration(
                              hintText: 'Add specialty...',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacing8),
                        ElevatedButton.icon(
                          onPressed: _addSpecialty,
                          icon: const Icon(Icons.add),
                          label: const Text('Add'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spacing12),
                    if (specialties.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        children: specialties
                            .map((specialty) => Chip(
                                  label: Text(specialty),
                                  onDeleted: () {
                                    setState(
                                        () => specialties.remove(specialty));
                                  },
                                ))
                            .toList(),
                      ),
                    const SizedBox(height: AppTheme.spacing16),
                  ],
                ),
              ),
            ),
            // Footer with buttons
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Delete button (less prominent, only show on edit)
                  if (widget.initialCraftsman != null)
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onDelete?.call();
                      },
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      label: const Text('Delete',
                          style: TextStyle(color: Colors.red)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                  ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryBlue,
                    ),
                    child: const Text('Save'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// COMPANY MANAGEMENT PAGE
// ============================================================================

class CompanyManagementPage extends StatefulWidget {
  const CompanyManagementPage({Key? key}) : super(key: key);

  @override
  State<CompanyManagementPage> createState() => _CompanyManagementPageState();
}

class _CompanyManagementPageState extends State<CompanyManagementPage> {
  late List<Company> companies;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    companies = _getDefaultCompanies();
  }

  void _addCompany() {
    showDialog(
      context: context,
      builder: (context) => CompanyFormDialog(
        onSave: (company) {
          setState(() {
            company = company.copyWith(
              id: 'comp_${companies.length + 1}',
              createdAt: DateTime.now(),
            );
            companies.add(company);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Company "${company.name}" added successfully')),
          );
        },
      ),
    );
  }

  void _editCompany(Company company) {
    showDialog(
      context: context,
      builder: (context) => CompanyFormDialog(
        initialCompany: company,
        onSave: (updated) {
          setState(() {
            final index = companies.indexWhere((c) => c.id == company.id);
            if (index != -1) {
              companies[index] = updated;
            }
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Company updated successfully')),
          );
        },
        onDelete: () => _deleteCompany(company.id),
      ),
    );
  }

  void _deleteCompany(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Company?'),
        content: const Text(
            'This action cannot be undone. Associated products will remain.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                companies.removeWhere((c) => c.id == id);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Company deleted')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = companies
        .where((c) =>
            c.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
            c.description.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: buildAppBar(context, 'Companies Management'),
      body: Column(
        children: [
          // Search and add button
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacing16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (value) => setState(() => searchQuery = value),
                    decoration: InputDecoration(
                      hintText: 'Search companies...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing12),
                ElevatedButton.icon(
                  onPressed: _addCompany,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Company'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
          // Companies list
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      searchQuery.isEmpty
                          ? 'No companies yet'
                          : 'No companies matching "$searchQuery"',
                      style: AppTheme.bodyMedium,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(AppTheme.spacing16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final company = filtered[index];
                      return Card(
                        margin:
                            const EdgeInsets.only(bottom: AppTheme.spacing12),
                        child: InkWell(
                          onTap: () => _editCompany(company),
                          child: Padding(
                            padding: const EdgeInsets.all(AppTheme.spacing12),
                            child: Row(
                              children: [
                                // Logo
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: AppTheme.lightGrey,
                                    borderRadius: BorderRadius.circular(8),
                                    image: company.logoUrl != null
                                        ? DecorationImage(
                                            image:
                                                NetworkImage(company.logoUrl!),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                  ),
                                  child: company.logoUrl == null
                                      ? Icon(
                                          Icons.business,
                                          color: AppTheme.mediumGrey,
                                          size: 40,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: AppTheme.spacing16),
                                // Company info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        company.name,
                                        style: AppTheme.labelMedium.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        company.description,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTheme.bodySmall.copyWith(
                                          color: AppTheme.mediumGrey,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      if (company.website != null)
                                        Text(
                                          'Website: ${company.website}',
                                          style: AppTheme.bodySmall.copyWith(
                                            color: AppTheme.primaryBlue,
                                          ),
                                        ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${company.productsIds.length} products',
                                        style: AppTheme.bodySmall.copyWith(
                                          color: AppTheme.mediumGrey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// COMPANY FORM DIALOG
// ============================================================================

class CompanyFormDialog extends StatefulWidget {
  final Company? initialCompany;
  final Function(Company) onSave;
  final Function()? onDelete;

  const CompanyFormDialog({
    Key? key,
    this.initialCompany,
    required this.onSave,
    this.onDelete,
  }) : super(key: key);

  @override
  State<CompanyFormDialog> createState() => _CompanyFormDialogState();
}

class _CompanyFormDialogState extends State<CompanyFormDialog> {
  late TextEditingController nameCtrl;
  late TextEditingController descriptionCtrl;
  late TextEditingController websiteCtrl;
  String? logoUrl;

  @override
  void initState() {
    super.initState();
    final company = widget.initialCompany;
    nameCtrl = TextEditingController(text: company?.name ?? '');
    descriptionCtrl = TextEditingController(text: company?.description ?? '');
    websiteCtrl = TextEditingController(text: company?.website ?? '');
    logoUrl = company?.logoUrl;
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    descriptionCtrl.dispose();
    websiteCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Company name is required')),
      );
      return;
    }

    final company = Company(
      id: widget.initialCompany?.id ?? '',
      name: nameCtrl.text.trim(),
      description: descriptionCtrl.text.trim(),
      logoUrl: logoUrl,
      website: websiteCtrl.text.trim().isEmpty ? null : websiteCtrl.text.trim(),
      productsIds: widget.initialCompany?.productsIds ?? [],
      createdAt: widget.initialCompany?.createdAt ?? DateTime.now(),
    );

    widget.onSave(company);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(AppTheme.spacing24,
          AppTheme.spacing16, AppTheme.spacing8, AppTheme.spacing16),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(widget.initialCompany == null ? 'Add Company' : 'Edit Company'),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: 'Company Name',
                hintText: 'e.g., Himalayan Heritage Ltd.',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacing12),
            TextField(
              controller: descriptionCtrl,
              decoration: InputDecoration(
                labelText: 'Description',
                hintText: 'Describe the company...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: AppTheme.spacing12),
            TextField(
              controller: websiteCtrl,
              decoration: InputDecoration(
                labelText: 'Website (Optional)',
                hintText: 'https://example.com',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacing16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTheme.spacing12),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.mediumGrey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: logoUrl == null
                  ? Column(
                      children: [
                        Icon(Icons.business,
                            size: 48, color: AppTheme.mediumGrey),
                        const SizedBox(height: 8),
                        Text('Company logo', style: AppTheme.bodySmall),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.upload),
                          label: const Text('Upload Logo'),
                          onPressed: () {
                            setState(() {
                              logoUrl =
                                  'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/companies/logo.png';
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Logo uploaded')),
                            );
                          },
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        Container(
                          width: double.infinity,
                          height: 100,
                          decoration: BoxDecoration(
                            color: AppTheme.lightGrey,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Icon(Icons.business,
                              size: 48, color: AppTheme.mediumGrey),
                        ),
                        const SizedBox(height: 12),
                        Text('Logo uploaded',
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.primaryBlue,
                            )),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.clear),
                          label: const Text('Remove Logo'),
                          onPressed: () => setState(() => logoUrl = null),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
      actions: [
        // Delete button (less prominent, only show on edit)
        if (widget.initialCompany != null)
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              widget.onDelete?.call();
            },
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            label: const Text('Delete', style: TextStyle(color: Colors.red)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.red),
            ),
          )
        else
          const SizedBox.shrink(),
        const Spacer(),
        ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryBlue,
          ),
          child: Text(widget.initialCompany == null ? 'Add' : 'Update'),
        ),
      ],
    );
  }
}

// ============================================================================
// COMPANY PROFILE PAGE (Placeholder for future expansion)
// ============================================================================

class CompanyProfilePage extends StatelessWidget {
  final String companyId;

  const CompanyProfilePage({Key? key, required this.companyId})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final companies = _getDefaultCompanies();
    final company = companies.firstWhere((c) => c.id == companyId,
        orElse: () => companies.first);

    return Scaffold(
      appBar: buildAppBar(context, company.name),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo
            if (company.logoUrl != null)
              Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: AppTheme.lightGrey,
                  image: DecorationImage(
                    image: NetworkImage(company.logoUrl!),
                    fit: BoxFit.cover,
                  ),
                ),
              )
            else
              Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: AppTheme.lightGrey,
                ),
                child:
                    Icon(Icons.business, size: 80, color: AppTheme.mediumGrey),
              ),
            const SizedBox(height: AppTheme.spacing24),
            Text(company.name, style: AppTheme.headingLarge),
            const SizedBox(height: AppTheme.spacing8),
            Text(company.description, style: AppTheme.bodyMedium),
            if (company.website != null) ...[
              const SizedBox(height: AppTheme.spacing16),
              Text('Website', style: AppTheme.labelMedium),
              const SizedBox(height: 4),
              Text(company.website!,
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.primaryBlue,
                  )),
            ],
            const SizedBox(height: AppTheme.spacing24),
            Text('Products (${company.productsIds.length})',
                style: AppTheme.labelMedium),
            const SizedBox(height: AppTheme.spacing12),
            if (company.productsIds.isEmpty)
              Text('No products yet', style: AppTheme.bodySmall)
            else
              Wrap(
                spacing: 8,
                children: company.productsIds
                    .map((id) => Chip(label: Text(id)))
                    .toList(),
              ),
            const SizedBox(height: AppTheme.spacing24),
            Text('Created on ${company.createdAt.toString().split(' ')[0]}',
                style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGrey)),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// PRODUCTS LIST PAGE
// ============================================================================

class ProductsListPage extends StatefulWidget {
  const ProductsListPage({Key? key}) : super(key: key);

  @override
  State<ProductsListPage> createState() => _ProductsListPageState();
}

class _ProductsListPageState extends State<ProductsListPage> {
  late List<Product> products;
  String searchQuery = '';
  String selectedCategory = 'all';

  // Static list to persist products across page recreations
  static List<Product>? _persistedProducts;

  @override
  void initState() {
    super.initState();
    // Use persisted products if available, otherwise load from defaults
    _persistedProducts ??= _getDefaultProducts();
    products = _persistedProducts!;
  }

  @override
  Widget build(BuildContext context) {
    final categories = _getDefaultCategories();
    final filtered = products.where((p) {
      final matchesSearch =
          p.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
              p.description.toLowerCase().contains(searchQuery.toLowerCase());
      final matchesCategory =
          selectedCategory == 'all' || p.category == selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      appBar: buildAppBar(context, 'Products'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/products/create'),
        backgroundColor: AppTheme.primaryBlue,
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),
      body: Column(
        children: [
          // Search and filters
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacing16),
            child: Column(
              children: [
                TextField(
                  onChanged: (value) => setState(() => searchQuery = value),
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacing12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: selectedCategory == 'all',
                        onSelected: (selected) {
                          setState(() => selectedCategory = 'all');
                        },
                      ),
                      const SizedBox(width: 8),
                      ...categories.map((cat) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(cat.name),
                              selected: selectedCategory == cat.id,
                              onSelected: (selected) {
                                setState(() => selectedCategory = cat.id);
                              },
                            ),
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Products list
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      searchQuery.isEmpty
                          ? 'No products yet'
                          : 'No products matching "$searchQuery"',
                      style: AppTheme.bodyMedium,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(AppTheme.spacing16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final product = filtered[index];
                      final craftsmen = _getDefaultCraftsmen();
                      final craftsmenNames = craftsmen
                          .where((c) => product.craftsmanIds.contains(c.id))
                          .map((c) => c.name)
                          .toList();
                      final coverPhoto = product.photoUrls.isNotEmpty &&
                              product.coverPhotoIndex >= 0 &&
                              product.coverPhotoIndex < product.photoUrls.length
                          ? product.photoUrls[product.coverPhotoIndex]
                          : null;

                      return Card(
                        margin:
                            const EdgeInsets.only(bottom: AppTheme.spacing12),
                        child: InkWell(
                          onTap: () {
                            context.go('/products/${product.id}/edit');
                          },
                          child: Row(
                            children: [
                              // Product image
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  color: AppTheme.lightGrey,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(4),
                                    bottomLeft: Radius.circular(4),
                                  ),
                                  image: coverPhoto != null
                                      ? DecorationImage(
                                          image: NetworkImage(coverPhoto),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: coverPhoto == null
                                    ? Icon(
                                        Icons.image,
                                        color: AppTheme.mediumGrey,
                                      )
                                    : null,
                              ),
                              const SizedBox(width: AppTheme.spacing12),
                              // Product info
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppTheme.spacing12,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name,
                                        style: AppTheme.labelMedium.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        product.shortDescription ??
                                            product.description,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTheme.bodySmall.copyWith(
                                          color: AppTheme.mediumGrey,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'By: ${craftsmenNames.join(", ")}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTheme.labelSmall.copyWith(
                                          color: AppTheme.primaryBlue,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '\$${product.price.toStringAsFixed(2)} | Stock: ${product.stock}',
                                        style: AppTheme.labelSmall.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// PRODUCT CREATE/EDIT PAGE
// ============================================================================

class ProductCreateEditPage extends StatefulWidget {
  final Product? initialProduct;

  const ProductCreateEditPage({Key? key, this.initialProduct})
      : super(key: key);

  @override
  State<ProductCreateEditPage> createState() => _ProductCreateEditPageState();
}

class _ProductCreateEditPageState extends State<ProductCreateEditPage> {
  late TextEditingController nameController;
  late TextEditingController shortDescController;
  late TextEditingController descController;
  late TextEditingController priceController;
  late TextEditingController stockController;
  late TextEditingController materialsController;
  late TextEditingController specificationsController;
  late TextEditingController detailsKeyController;
  late TextEditingController detailsValueController;
  late TextEditingController companyController;

  late List<String> photoUrls;
  late int coverPhotoIndex;
  late String? selectedCompanyId;
  late List<String> selectedCraftsmenIds;
  late String selectedCategory;
  late Map<String, String> details;
  late List<Category> categories;

  // Form change tracking
  late String originalName;
  late String originalDesc;
  late String originalShortDesc;
  late String originalPrice;
  late String originalStock;
  late String originalMaterials;
  late String originalSpecifications;
  late String originalCompanyId;
  late List<String> originalCraftsmenIds;
  late String originalCategory;
  late List<String> originalPhotoUrls;
  late int originalCoverPhotoIndex;
  late Map<String, String> originalDetails;

  @override
  void initState() {
    super.initState();
    categories = _getDefaultCategories();
    final product = widget.initialProduct;

    nameController = TextEditingController(text: product?.name ?? '');
    shortDescController =
        TextEditingController(text: product?.shortDescription ?? '');
    descController = TextEditingController(text: product?.description ?? '');
    priceController =
        TextEditingController(text: product?.price.toString() ?? '');
    stockController =
        TextEditingController(text: product?.stock.toString() ?? '');
    materialsController = TextEditingController(text: product?.materials ?? '');
    specificationsController =
        TextEditingController(text: product?.specifications ?? '');
    detailsKeyController = TextEditingController();
    detailsValueController = TextEditingController();
    companyController = TextEditingController(text: product?.companyId ?? '');

    photoUrls = product?.photoUrls ?? [];
    coverPhotoIndex =
        product?.coverPhotoIndex ?? (photoUrls.isNotEmpty ? 0 : -1);
    selectedCompanyId = product?.companyId;
    selectedCraftsmenIds = product?.craftsmanIds ?? [];
    selectedCategory =
        product?.category ?? (categories.isNotEmpty ? categories[0].id : '');
    details = Map.from(product?.details ?? {});

    // Store original values for change detection
    originalName = nameController.text;
    originalShortDesc = shortDescController.text;
    originalDesc = descController.text;
    originalPrice = priceController.text;
    originalStock = stockController.text;
    originalMaterials = materialsController.text;
    originalSpecifications = specificationsController.text;
    originalCompanyId = selectedCompanyId ?? '';
    originalCraftsmenIds = List.from(selectedCraftsmenIds);
    originalCategory = selectedCategory;
    originalPhotoUrls = List.from(photoUrls);
    originalCoverPhotoIndex = coverPhotoIndex;
    originalDetails = Map.from(details);
  }

  @override
  void dispose() {
    nameController.dispose();
    shortDescController.dispose();
    descController.dispose();
    priceController.dispose();
    stockController.dispose();
    materialsController.dispose();
    specificationsController.dispose();
    detailsKeyController.dispose();
    detailsValueController.dispose();
    companyController.dispose();
    super.dispose();
  }

  void _addDetail() {
    if (detailsKeyController.text.isNotEmpty &&
        detailsValueController.text.isNotEmpty) {
      setState(() {
        details[detailsKeyController.text] = detailsValueController.text;
        detailsKeyController.clear();
        detailsValueController.clear();
      });
    }
  }

  void _save() {
    // Validate required fields
    List<String> missingFields = [];
    if (nameController.text.isEmpty) missingFields.add('name');
    if (descController.text.isEmpty) missingFields.add('description');
    if (priceController.text.isEmpty) missingFields.add('price');
    if (photoUrls.isEmpty) missingFields.add('at least one photo');
    // Craftsmen is now optional

    if (missingFields.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('Please fill required fields: ${missingFields.join(", ")}'),
          duration: const Duration(seconds: 4),
        ),
      );
      return;
    }

    final product = Product(
      id: widget.initialProduct?.id ??
          'prod_${DateTime.now().millisecondsSinceEpoch}',
      companyId: selectedCompanyId,
      craftsmanIds: selectedCraftsmenIds,
      name: nameController.text,
      description: descController.text,
      shortDescription:
          shortDescController.text.isEmpty ? null : shortDescController.text,
      price: double.tryParse(priceController.text) ?? 0,
      category: selectedCategory,
      photoUrls: photoUrls,
      coverPhotoIndex: coverPhotoIndex,
      stock: int.tryParse(stockController.text) ?? 0,
      createdAt: widget.initialProduct?.createdAt ?? DateTime.now(),
      lastUpdatedAt: DateTime.now(),
      materials:
          materialsController.text.isEmpty ? null : materialsController.text,
      specifications: specificationsController.text.isEmpty
          ? null
          : specificationsController.text,
      details: details.isEmpty ? null : details,
    );

    // Update the persisted products list
    if (widget.initialProduct != null) {
      // Editing - update in persisted list
      final index = _ProductsListPageState._persistedProducts!
          .indexWhere((p) => p.id == product.id);
      if (index >= 0) {
        _ProductsListPageState._persistedProducts![index] = product;
      }
    } else {
      // Creating - add to persisted list
      _ProductsListPageState._persistedProducts!.add(product);
    }

    // Navigate back to products list
    context.go('/products');
  }

  bool _isFormChanged() {
    // Helper function to compare lists
    bool listsEqual<T>(List<T> a, List<T> b) {
      if (a.length != b.length) return false;
      for (int i = 0; i < a.length; i++) {
        if (a[i] != b[i]) return false;
      }
      return true;
    }

    // Helper function to compare maps
    bool mapsEqual<K, V>(Map<K, V> a, Map<K, V> b) {
      if (a.length != b.length) return false;
      for (var key in a.keys) {
        if (a[key] != b[key]) return false;
      }
      return true;
    }

    return originalName != nameController.text ||
        originalShortDesc != shortDescController.text ||
        originalDesc != descController.text ||
        originalPrice != priceController.text ||
        originalStock != stockController.text ||
        originalMaterials != materialsController.text ||
        originalSpecifications != specificationsController.text ||
        originalCompanyId != (selectedCompanyId ?? '') ||
        !listsEqual(originalCraftsmenIds, selectedCraftsmenIds) ||
        originalCategory != selectedCategory ||
        !listsEqual(originalPhotoUrls, photoUrls) ||
        originalCoverPhotoIndex != coverPhotoIndex ||
        !mapsEqual(originalDetails, details);
  }

  void _handleBack() {
    if (_isFormChanged()) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Unsaved Changes'),
          content:
              const Text('You have unsaved changes. Do you want to save them?'),
          actions: [
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Keep Editing'),
            ),
            TextButton(
              onPressed: () {
                context.pop();
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/products');
                }
              },
              child: const Text('Discard'),
            ),
            ElevatedButton(
              onPressed: () {
                context.pop();
                _save();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      );
    } else {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/products');
      }
    }
  }

  void _deleteProduct() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // Remove product from persisted list
              if (widget.initialProduct != null) {
                _ProductsListPageState._persistedProducts!
                    .removeWhere((p) => p.id == widget.initialProduct!.id);
              }
              context.pop(); // Close dialog
              context.go('/products'); // Navigate to products list
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final craftsmen = _getDefaultCraftsmen();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _handleBack,
        ),
        title: Text(
          widget.initialProduct == null ? 'Add Product' : 'Edit Product',
        ),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Basic Information Section
            Text('Basic Information', style: AppTheme.headingMedium),
            const SizedBox(height: AppTheme.spacing16),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Product Name *',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: AppTheme.spacing12),
            TextField(
              controller: shortDescController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Short Description (shown in list)',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: AppTheme.spacing12),
            TextField(
              controller: descController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Full Description *',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: AppTheme.spacing24),
            // Pricing & Inventory
            Text('Pricing & Inventory', style: AppTheme.headingMedium),
            const SizedBox(height: AppTheme.spacing16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Price (NPR) *',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing12),
                Expanded(
                  child: TextField(
                    controller: stockController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Stock Quantity',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacing24),
            // Category & Creator
            Text('Category & Creator', style: AppTheme.headingMedium),
            const SizedBox(height: AppTheme.spacing16),
            DropdownButtonFormField<String>(
              value: selectedCategory,
              items: categories
                  .map((cat) =>
                      DropdownMenuItem(value: cat.id, child: Text(cat.name)))
                  .toList(),
              onChanged: (value) =>
                  setState(() => selectedCategory = value ?? ''),
              decoration: InputDecoration(
                labelText: 'Category',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: AppTheme.spacing12),
            Text('Company (Optional)', style: AppTheme.labelMedium),
            const SizedBox(height: AppTheme.spacing8),
            TextField(
              controller: companyController,
              decoration: InputDecoration(
                hintText: 'Enter company ID or name...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                suffixIcon: selectedCompanyId != null
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            selectedCompanyId = null;
                            companyController.clear();
                          });
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                setState(() {
                  selectedCompanyId = value.isNotEmpty ? value : null;
                });
              },
            ),
            if (selectedCompanyId != null) ...[
              const SizedBox(height: 8),
              Chip(
                label: Text('Company: $selectedCompanyId'),
                onDeleted: () {
                  setState(() {
                    selectedCompanyId = null;
                    companyController.clear();
                  });
                },
                backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
                deleteIconColor: AppTheme.primaryBlue,
              ),
            ],
            const SizedBox(height: AppTheme.spacing12),
            Text('Craftsmen (Optional)', style: AppTheme.labelMedium),
            const SizedBox(height: AppTheme.spacing8),
            Autocomplete<String>(
              optionsBuilder: (TextEditingValue textEditingValue) {
                if (textEditingValue.text.isEmpty) {
                  return craftsmen.map((c) => c.id);
                }
                final searchTerm = textEditingValue.text.toLowerCase();
                return craftsmen
                    .where((c) => c.name.toLowerCase().contains(searchTerm))
                    .map((c) => c.id);
              },
              displayStringForOption: (String id) {
                return craftsmen.firstWhere((c) => c.id == id).name;
              },
              onSelected: (String id) {
                setState(() {
                  if (!selectedCraftsmenIds.contains(id)) {
                    selectedCraftsmenIds.add(id);
                  }
                });
              },
              fieldViewBuilder: (context, textEditingController, focusNode,
                  onFieldSubmitted) {
                return TextField(
                  controller: textEditingController,
                  focusNode: focusNode,
                  decoration: InputDecoration(
                    hintText: 'Search and select craftsmen...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onSubmitted: (_) => onFieldSubmitted(),
                );
              },
            ),
            const SizedBox(height: AppTheme.spacing12),
            if (selectedCraftsmenIds.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Selected Craftsmen:', style: AppTheme.labelSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: selectedCraftsmenIds.map((id) {
                      final craftsman = craftsmen.firstWhere((c) => c.id == id);
                      return Chip(
                        label: Text(craftsman.name),
                        onDeleted: () {
                          setState(() {
                            selectedCraftsmenIds.remove(id);
                          });
                        },
                        backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
                        deleteIconColor: AppTheme.primaryBlue,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppTheme.spacing12),
                ],
              ),
            const SizedBox(height: AppTheme.spacing24),
            // Photos
            Text('Photos *', style: AppTheme.headingMedium),
            const SizedBox(height: AppTheme.spacing16),
            PhotoUploadWidget(
              initialPhotos: photoUrls,
              initialCoverIndex: coverPhotoIndex,
              onPhotosChanged: (photos, coverIndex) {
                setState(() {
                  photoUrls = photos;
                  this.coverPhotoIndex = coverIndex;
                });
              },
            ),
            const SizedBox(height: AppTheme.spacing24),
            // Product Details
            Text('Product Details', style: AppTheme.headingMedium),
            const SizedBox(height: AppTheme.spacing16),
            TextField(
              controller: materialsController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Materials',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: AppTheme.spacing12),
            TextField(
              controller: specificationsController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Specifications (e.g., dimensions, weight)',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: AppTheme.spacing16),
            Text('Custom Details', style: AppTheme.labelMedium),
            const SizedBox(height: AppTheme.spacing12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: detailsKeyController,
                    decoration: InputDecoration(
                      hintText: 'Key (e.g., Origin)',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing8),
                Expanded(
                  child: TextField(
                    controller: detailsValueController,
                    decoration: InputDecoration(
                      hintText: 'Value',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing8),
                ElevatedButton.icon(
                  onPressed: _addDetail,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
            if (details.isNotEmpty) ...[
              const SizedBox(height: AppTheme.spacing12),
              Wrap(
                spacing: 8,
                children: details.entries
                    .map((entry) => Chip(
                          label: Text('${entry.key}: ${entry.value}'),
                          onDeleted: () {
                            setState(() => details.remove(entry.key));
                          },
                        ))
                    .toList(),
              ),
            ],
            const SizedBox(height: AppTheme.spacing32),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Delete button (only show on edit)
            if (widget.initialProduct != null)
              OutlinedButton.icon(
                onPressed: _deleteProduct,
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label:
                    const Text('Delete', style: TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                ),
              )
            else
              const SizedBox.shrink(),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacing32,
                  vertical: AppTheme.spacing12,
                ),
              ),
              child: const Text('Save Product'),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// CRAFTSMAN PROFILE PAGE (For Buyer App)
// ============================================================================

class CraftsmanProfilePage extends StatelessWidget {
  final String craftsmanId;

  const CraftsmanProfilePage({Key? key, required this.craftsmanId})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final allCraftsmen = _getDefaultCraftsmen();
    final craftsman = allCraftsmen.firstWhere(
      (c) => c.id == craftsmanId,
      orElse: () => allCraftsmen.first,
    );

    // Get products by this craftsman
    final allProducts = _getDefaultProducts();
    final craftsmanProducts = allProducts
        .where((p) => p.craftsmanIds.contains(craftsman.id))
        .toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App bar with profile image
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppTheme.primaryBlue,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.primaryBlue,
                      AppTheme.primaryBlue.withOpacity(0.8)
                    ],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        image: craftsman.profileImageUrl != null
                            ? DecorationImage(
                                image: NetworkImage(craftsman.profileImageUrl!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: craftsman.profileImageUrl == null
                          ? Icon(
                              Icons.person,
                              size: 60,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const SizedBox(height: AppTheme.spacing16),
                    Text(
                      craftsman.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Bio section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(craftsman.bio, style: AppTheme.bodyMedium),
                  const SizedBox(height: AppTheme.spacing24),
                  Text('Specialties', style: AppTheme.headingMedium),
                  const SizedBox(height: AppTheme.spacing12),
                  Wrap(
                    spacing: 8,
                    children: craftsman.specialties
                        .map((specialty) => Chip(
                              label: Text(specialty),
                              backgroundColor:
                                  AppTheme.primaryBlue.withOpacity(0.1),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: AppTheme.spacing24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Products', style: AppTheme.headingMedium),
                      Text(
                        '${craftsmanProducts.length} items',
                        style: AppTheme.labelSmall.copyWith(
                          color: AppTheme.mediumGrey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacing16),
                ],
              ),
            ),
          ),
          // Products list
          if (craftsmanProducts.isEmpty)
            SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacing32),
                  child: Text(
                    'No products from this craftsman yet',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.mediumGrey,
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacing16,
              ),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: AppTheme.spacing12,
                  mainAxisSpacing: AppTheme.spacing12,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final product = craftsmanProducts[index];
                    return ProductCard(product: product);
                  },
                  childCount: craftsmanProducts.length,
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: const SizedBox(height: AppTheme.spacing24),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// PRODUCT CARD WIDGET
// ============================================================================

class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({Key? key, required this.product}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final coverPhoto = product.photoUrls.isNotEmpty &&
            product.coverPhotoIndex >= 0 &&
            product.coverPhotoIndex < product.photoUrls.length
        ? product.photoUrls[product.coverPhotoIndex]
        : null;

    return Card(
      child: InkWell(
        onTap: () {
          // TODO: Navigate to product detail page in buyer app
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product image
            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppTheme.lightGrey,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(4),
                ),
                image: coverPhoto != null
                    ? DecorationImage(
                        image: NetworkImage(coverPhoto),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: coverPhoto == null
                  ? Icon(
                      Icons.image,
                      color: AppTheme.mediumGrey,
                    )
                  : null,
            ),
            // Product info
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacing12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.labelMedium,
                  ),
                  const SizedBox(height: 4),
                  if (product.shortDescription != null)
                    Text(
                      product.shortDescription!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.mediumGrey,
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    'NPR ${product.price.toStringAsFixed(0)}',
                    style: AppTheme.labelMedium.copyWith(
                      color: AppTheme.successGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// PRODUCTS REVIEW PAGE (Post-Upload Review Dashboard)
// ============================================================================

class ProductsReviewPage extends StatefulWidget {
  const ProductsReviewPage({Key? key}) : super(key: key);

  @override
  State<ProductsReviewPage> createState() => _ProductsReviewPageState();
}

class _ProductsReviewPageState extends State<ProductsReviewPage> {
  late List<Product> allProducts;
  late List<Product> filteredProducts;
  String selectedFilter = 'recent'; // recent, held, active
  final TextEditingController searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    allProducts = _getDefaultProducts();
    _filterProducts();
  }

  void _filterProducts() {
    var filtered = allProducts;

    // Filter by search
    if (searchCtrl.text.isNotEmpty) {
      final searchTerm = searchCtrl.text.toLowerCase();
      final allCraftsmen = _getDefaultCraftsmen();
      filtered = filtered.where((p) {
        final matchesName = p.name.toLowerCase().contains(searchTerm) ||
            p.description.toLowerCase().contains(searchTerm);
        final craftsmenNames = p.craftsmanIds
            .map((id) => allCraftsmen
                .firstWhere((c) => c.id == id, orElse: () => Craftsman.empty())
                .name)
            .join(' ')
            .toLowerCase();
        final matchesCraftsman = craftsmenNames.contains(searchTerm);
        return matchesName || matchesCraftsman;
      }).toList();
    }

    // Filter by status
    if (selectedFilter == 'recent') {
      // Show recently created or updated products (last 7 days)
      final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
      filtered =
          filtered.where((p) => p.createdAt.isAfter(sevenDaysAgo)).toList();
      // Sort by creation date (newest first)
      filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } else if (selectedFilter == 'held') {
      filtered = filtered.where((p) => p.status == 'held').toList();
      filtered.sort((a, b) {
        final aDate = a.lastUpdatedAt ?? a.createdAt;
        final bDate = b.lastUpdatedAt ?? b.createdAt;
        return bDate.compareTo(aDate);
      });
    } else if (selectedFilter == 'active') {
      filtered = filtered.where((p) => p.status == 'active').toList();
      filtered.sort((a, b) {
        final aDate = a.lastUpdatedAt ?? a.createdAt;
        final bDate = b.lastUpdatedAt ?? b.createdAt;
        return bDate.compareTo(aDate);
      });
    }

    setState(() {
      filteredProducts = filtered;
    });
  }

  Color _getProductStatusColor(String status) {
    switch (status) {
      case 'active':
        return AppTheme.successGreen;
      case 'inactive':
        return AppTheme.mediumGrey;
      case 'held':
        return AppTheme.warningYellow;
      default:
        return AppTheme.mediumGrey;
    }
  }

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, 'Products Review'),
      body: Column(
        children: [
          // Stats bar
          Container(
            padding: const EdgeInsets.all(AppTheme.spacing16),
            color: AppTheme.primaryBlue.withOpacity(0.05),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStat(
                  'Total Products',
                  allProducts.length.toString(),
                  AppTheme.primaryBlue,
                ),
                _buildStat(
                  'Active',
                  allProducts
                      .where((p) => p.status == 'active')
                      .length
                      .toString(),
                  AppTheme.successGreen,
                ),
                _buildStat(
                  'On Hold',
                  allProducts
                      .where((p) => p.status == 'held')
                      .length
                      .toString(),
                  AppTheme.warningYellow,
                ),
                _buildStat(
                  'Inactive',
                  allProducts
                      .where((p) => p.status == 'inactive')
                      .length
                      .toString(),
                  AppTheme.mediumGrey,
                ),
              ],
            ),
          ),
          // Search and filters
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacing16),
            child: Column(
              children: [
                // Search field
                TextField(
                  controller: searchCtrl,
                  onChanged: (_) => _filterProducts(),
                  decoration: InputDecoration(
                    hintText: 'Search products or sellers...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacing12,
                      vertical: AppTheme.spacing12,
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacing12),
                // Filter tabs
                Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip('recent', 'Recently Uploaded'),
                            const SizedBox(width: AppTheme.spacing8),
                            _buildFilterChip('active', 'Active'),
                            const SizedBox(width: AppTheme.spacing8),
                            _buildFilterChip('held', 'On Hold'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Products list
          Expanded(
            child: filteredProducts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 48,
                          color: AppTheme.mediumGrey,
                        ),
                        const SizedBox(height: AppTheme.spacing16),
                        Text(
                          'No products to review',
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.mediumGrey,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacing16,
                      vertical: AppTheme.spacing8,
                    ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      return _buildProductReviewTile(product);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTheme.labelSmall.copyWith(
            color: AppTheme.mediumGrey,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String status, String label) {
    final isSelected = selectedFilter == status;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          selectedFilter = status;
          _filterProducts();
        });
      },
      backgroundColor: Colors.transparent,
      selectedColor: AppTheme.primaryBlue.withOpacity(0.2),
      side: BorderSide(
        color: isSelected ? AppTheme.primaryBlue : AppTheme.lightGrey,
        width: isSelected ? 2 : 1,
      ),
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.primaryBlue : AppTheme.mediumGrey,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildProductReviewTile(Product product) {
    // Get craftsmen for this product
    final allCraftsmen = _getDefaultCraftsmen();
    final craftsmenNames = allCraftsmen
        .where((c) => product.craftsmanIds.contains(c.id))
        .map((c) => c.name)
        .toList();

    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: AppTheme.headingSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'by ${craftsmenNames.join(", ")}',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.mediumGrey,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getProductStatusColor(product.status)
                        .withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    product.status.toUpperCase(),
                    style: AppTheme.labelSmall.copyWith(
                      color: _getProductStatusColor(product.status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacing12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Price',
                      style: AppTheme.labelSmall.copyWith(
                        color: AppTheme.mediumGrey,
                      ),
                    ),
                    Text(
                      'NPR ${product.price.toStringAsFixed(0)}',
                      style: AppTheme.titleMedium.copyWith(
                        color: AppTheme.primaryBlue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stock',
                      style: AppTheme.labelSmall.copyWith(
                        color: AppTheme.mediumGrey,
                      ),
                    ),
                    Text(
                      '${product.stock} units',
                      style: AppTheme.titleMedium,
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Uploaded',
                      style: AppTheme.labelSmall.copyWith(
                        color: AppTheme.mediumGrey,
                      ),
                    ),
                    Text(
                      _formatDate(product.createdAt),
                      style: AppTheme.titleMedium,
                    ),
                  ],
                ),
              ],
            ),
            // Show hold reason if on hold
            if (product.status == 'inactive') ...[
              const SizedBox(height: AppTheme.spacing12),
              Container(
                padding: const EdgeInsets.all(AppTheme.spacing12),
                decoration: BoxDecoration(
                  color: AppTheme.warningYellow.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.warningYellow.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info,
                      color: AppTheme.warningYellow,
                      size: 20,
                    ),
                    const SizedBox(width: AppTheme.spacing8),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Product Status',
                            style: TextStyle(
                              color: AppTheme.warningYellow,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Product is currently inactive',
                            style: TextStyle(
                              color: AppTheme.warningYellow,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppTheme.spacing12),
            // Action buttons based on status
            if (product.status == 'active') ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _showQuickReviewDialog(product),
                      child: const Text('Review Details'),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacing8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Deactivate Product'),
                            content: const Text(
                              'This will put the product on hold and prevent it from being displayed to customers.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  // Product is already deactivated
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.warningYellow,
                                ),
                                child: const Text('Close'),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(Icons.pause_circle_outline, size: 18),
                      label: const Text('Hold Product'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.warningYellow,
                      ),
                    ),
                  ),
                ],
              ),
            ] else if (product.status == 'held') ...[
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Product released - now active'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Release Hold'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.successGreen,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacing8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // View product details
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Product is on hold'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit Product'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showQuickReviewDialog(Product product) {
    final craftsmen = _getDefaultCraftsmen();
    final craftsmenNames = product.craftsmanIds
        .map((id) => craftsmen
            .firstWhere((c) => c.id == id, orElse: () => Craftsman.empty())
            .name)
        .join(', ');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product.name),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (craftsmenNames.isNotEmpty)
                Text(
                  'Craftsmen: $craftsmenNames',
                  style: AppTheme.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              const SizedBox(height: AppTheme.spacing8),
              Text(
                product.description,
                style: AppTheme.bodySmall,
              ),
              const SizedBox(height: AppTheme.spacing16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Price',
                          style: AppTheme.labelSmall,
                        ),
                        Text(
                          'NPR ${product.price.toStringAsFixed(0)}',
                          style: AppTheme.bodyMedium.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Stock',
                          style: AppTheme.labelSmall,
                        ),
                        Text(
                          '${product.stock} units',
                          style: AppTheme.bodyMedium.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Category',
                          style: AppTheme.labelSmall,
                        ),
                        Text(
                          product.category,
                          style: AppTheme.bodyMedium.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacing16),
              Container(
                padding: const EdgeInsets.all(AppTheme.spacing12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Status',
                          style: AppTheme.labelSmall,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getProductStatusColor(product.status)
                                .withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            product.status.toUpperCase(),
                            style: AppTheme.labelSmall.copyWith(
                              color: _getProductStatusColor(product.status),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Uploaded',
                          style: AppTheme.labelSmall,
                        ),
                        Text(
                          _formatDate(product.createdAt),
                          style: AppTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Edit product in catalog
            },
            child: const Text('Edit Product'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '${weeks}w ago';
    } else {
      final months = (difference.inDays / 30).floor();
      return '${months}m ago';
    }
  }
}

// ============================================================================
// FEATURED PRODUCTS
// ============================================================================

class FeaturedProductsPage extends StatelessWidget {
  const FeaturedProductsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, 'Featured Products'),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddFeaturedDialog(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: 4,
        itemBuilder: (context, i) => Card(
          child: ListTile(
            leading: Container(
              width: 50,
              height: 50,
              color: AppTheme.lightGrey,
              child: const Icon(Icons.image),
            ),
            title: Text('Featured Product ${i + 1}'),
            subtitle: Text('Price: NPL ${(i + 1) * 1000}'),
            trailing: PopupMenuButton(
              itemBuilder: (context) => [
                PopupMenuItem(
                  child: Text(AppStrings.edit),
                  onTap: () {},
                ),
                PopupMenuItem(
                  child: Text(AppStrings.delete),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddFeaturedDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add to Featured'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(labelText: AppStrings.productName),
            ),
            const SizedBox(height: AppTheme.spacing16),
            TextField(
              decoration: InputDecoration(labelText: AppStrings.price),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppTheme.spacing16),
            TextField(
              decoration: InputDecoration(labelText: AppStrings.displayOrder),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.add),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// PROMOTED PRODUCTS
// ============================================================================

class PromotedProductsPage extends StatelessWidget {
  const PromotedProductsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, 'Promoted Products'),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showPromoteDialog(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: 3,
        itemBuilder: (context, i) => Card(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacing12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  title: Text('Promoted Product ${i + 1}'),
                  subtitle: Text('Seller: Artisan ${i + 1}'),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: Text(AppStrings.edit),
                        onTap: () {},
                      ),
                      PopupMenuItem(
                        child: Text(AppStrings.delete),
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacing16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Duration: Jan ${i + 15} - Jan ${i + 25}',
                          style: AppTheme.bodySmall),
                      const SizedBox(height: AppTheme.spacing8),
                      Text('Badge: Featured Deal', style: AppTheme.bodySmall),
                      const SizedBox(height: AppTheme.spacing8),
                      Text('Priority: ${['High', 'Medium', 'Low'][i]}',
                          style: AppTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showPromoteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Promote Product'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(labelText: AppStrings.productName),
            ),
            const SizedBox(height: AppTheme.spacing16),
            TextField(
              decoration: InputDecoration(labelText: AppStrings.startDate),
            ),
            const SizedBox(height: AppTheme.spacing16),
            TextField(
              decoration: InputDecoration(labelText: AppStrings.endDate),
            ),
            const SizedBox(height: AppTheme.spacing16),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(labelText: AppStrings.badge),
              value: 'Featured Deal',
              items: ['Featured Deal', 'Limited Time', 'Best Seller']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (_) {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.add),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// DIRECT INVENTORY
// ============================================================================

class DirectInventoryPage extends StatelessWidget {
  const DirectInventoryPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, 'nepalibazzar-yorleek Direct Inventory'),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddProductDialog(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: 5,
        itemBuilder: (context, i) => Card(
          child: ListTile(
            leading: Container(
              width: 50,
              height: 50,
              color: AppTheme.lightGrey,
              child: const Icon(Icons.image),
            ),
            title: Text('Direct Product ${i + 1}'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Price: NPL ${(i + 1) * 500}'),
                Text('Stock: ${(i + 1) * 10}'),
              ],
            ),
            trailing: PopupMenuButton(
              itemBuilder: (context) => [
                PopupMenuItem(
                  child: Text(AppStrings.edit),
                  onTap: () {},
                ),
                PopupMenuItem(
                  child: Text(AppStrings.delete),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddProductDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Direct Product'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(labelText: AppStrings.productName),
            ),
            const SizedBox(height: AppTheme.spacing16),
            TextField(
              decoration: InputDecoration(labelText: AppStrings.price),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppTheme.spacing16),
            TextField(
              decoration: InputDecoration(labelText: AppStrings.stock),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppTheme.spacing16),
            TextField(
              decoration:
                  InputDecoration(labelText: AppStrings.productDescription),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.create),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ANNOUNCEMENTS
// ============================================================================

class AnnouncementsPage extends StatelessWidget {
  const AnnouncementsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, AppStrings.announcements),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateAnnouncementDialog(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: 4,
        itemBuilder: (context, i) => Card(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacing12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  title: Text('Announcement ${i + 1}'),
                  subtitle: Text('Jan ${i + 10}, 2026'),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: Text(AppStrings.edit),
                        onTap: () {},
                      ),
                      PopupMenuItem(
                        child: Text(AppStrings.delete),
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacing16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'This is announcement text about platform updates...',
                        style: AppTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppTheme.spacing8),
                      Chip(
                        label: Text(['Sent', 'Scheduled', 'Draft'][i % 3]),
                        backgroundColor: [
                          AppTheme.successGreen,
                          AppTheme.warningYellow,
                          AppTheme.lightGrey,
                        ][i % 3],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCreateAnnouncementDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Announcement'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration:
                  InputDecoration(labelText: AppStrings.announcementTitle),
            ),
            const SizedBox(height: AppTheme.spacing16),
            TextField(
              decoration:
                  InputDecoration(labelText: AppStrings.announcementBody),
              maxLines: 4,
            ),
            const SizedBox(height: AppTheme.spacing16),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(labelText: AppStrings.targetAudience),
              value: AppStrings.allSellers,
              items: [AppStrings.allSellers, 'Specific Seller']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (_) {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.sendNow),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// SELLER PERFORMANCE
// ============================================================================

class SellerPerformancePage extends StatelessWidget {
  const SellerPerformancePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, 'Seller Performance'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filter Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Filter & Sort', style: AppTheme.headingMedium),
                    const SizedBox(height: AppTheme.spacing12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              labelText: 'Search seller...',
                              prefixIcon: const Icon(Icons.search),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacing12),
                        ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.filter_list),
                          label: Text(AppStrings.filter),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacing16),
            // Performance Table
            Text('Performance Overview', style: AppTheme.headingMedium),
            const SizedBox(height: AppTheme.spacing12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 8,
              itemBuilder: (context, i) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacing12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        title: Text('Seller ${i + 1}'),
                        subtitle: const Text('Business: Traditional Crafts'),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spacing16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildMetricRow(
                                'Total Sales', 'NPL ${(i + 1) * 5000}'),
                            const SizedBox(height: AppTheme.spacing8),
                            _buildMetricRow(
                                'Rating', '${4.0 + (i % 10) / 10}.0/5.0'),
                            const SizedBox(height: AppTheme.spacing8),
                            _buildMetricRow('Orders', '${(i + 1) * 15}'),
                            const SizedBox(height: AppTheme.spacing8),
                            _buildMetricRow(
                                'Response Time', '${(i % 5) + 1}h avg'),
                            const SizedBox(height: AppTheme.spacing8),
                            _buildMetricRow(
                                'Completion Rate', '${95 + (i % 5)}%'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTheme.bodyMedium),
        Text(value,
            style: AppTheme.labelLarge.copyWith(color: AppTheme.primaryRed)),
      ],
    );
  }
}

// ============================================================================
// SELLER ONBOARDING TUTORIAL (Seller Side)
// ============================================================================

class SellerOnboardingTutorialPage extends StatefulWidget {
  const SellerOnboardingTutorialPage({Key? key}) : super(key: key);

  @override
  State<SellerOnboardingTutorialPage> createState() =>
      _SellerOnboardingTutorialPageState();
}

class _SellerOnboardingTutorialPageState
    extends State<SellerOnboardingTutorialPage> {
  int currentStep = 0;

  final List<TutorialStep> tutorialSteps = [
    TutorialStep(
      title: 'Welcome to nepalibazzar-yorleek Seller Dashboard',
      description:
          'You are now part of nepalibazzar-yorleek, Nepal\'s premier online marketplace. This tutorial will guide you through creating your first product and starting to sell.',
      icon: Icons.home,
      details: [
        '✓ Complete seller setup',
        '✓ Create your first product',
        '✓ Set pricing and shipping',
        '✓ Start receiving orders',
      ],
    ),
    TutorialStep(
      title: 'Step 1: Complete Your Profile',
      description:
          'Set up your seller profile with business information, bank details, and payment preferences.',
      icon: Icons.person,
      details: [
        '• Click on "My Profile" in the sidebar',
        '• Upload your business logo',
        '• Add business description',
        '• Set up payment methods',
        '• Verify your bank account',
        '• Set commission preferences',
      ],
    ),
    TutorialStep(
      title: 'Step 2: Create Your First Product',
      description:
          'Adding products to the marketplace is simple. Follow these steps to list your first item.',
      icon: Icons.shopping_bag,
      details: [
        '1. Click "Add New Product" from dashboard',
        '2. Enter product name and description',
        '3. Select appropriate category and tags',
        '4. Upload product images (up to 10 images)',
        '5. Set product price',
        '6. Define product variants (color, size, etc.)',
        '7. Set stock quantity',
      ],
    ),
    TutorialStep(
      title: 'Step 3: Configure Pricing',
      description:
          'Set competitive prices based on your cost and market research. Remember to factor in shipping and fees.',
      icon: Icons.attach_money,
      details: [
        '• Base price: Your product cost + margin',
        '• Discount: Optional promotional discount',
        '• Shipping cost: Flat rate or weight-based',
        '• Tax: If applicable in your region',
        '• Tip: Use market research tools to set competitive prices',
        '• nepalibazzar-yorleek fee: Typically 8-15% per sale',
      ],
    ),
    TutorialStep(
      title: 'Step 4: Set Up Shipping',
      description:
          'Configure shipping options to reach customers across Nepal and beyond.',
      icon: Icons.local_shipping,
      details: [
        '• Choose shipping method:',
        '  - Standard Delivery (3-5 days)',
        '  - Express Delivery (1-2 days)',
        '  - Same Day (In Kathmandu)',
        '• Set shipping zones and rates',
        '• Offer free shipping on orders above NPR 5,000',
        '• Use nepalibazzar-yorleek partner couriers',
      ],
    ),
    TutorialStep(
      title: 'Step 5: Optimize Your Listing',
      description:
          'Improve your product visibility by following these optimization tips.',
      icon: Icons.trending_up,
      details: [
        '• Write clear, detailed descriptions',
        '• Use relevant keywords and tags',
        '• Use high-quality product images',
        '• Include size/color/material specifications',
        '• Respond quickly to customer inquiries',
        '• Maintain positive ratings and reviews',
        '• Update inventory regularly',
      ],
    ),
    TutorialStep(
      title: 'Step 6: Manage Orders',
      description:
          'Once customers start ordering, manage orders efficiently through the dashboard.',
      icon: Icons.assignment,
      details: [
        '• View orders in "My Orders" section',
        '• Confirm order within 6 hours',
        '• Pack and ship the product',
        '• Update tracking information',
        '• Communicate with customers',
        '• Handle returns and refunds',
        '• Monitor performance metrics',
      ],
    ),
    TutorialStep(
      title: 'Step 7: Grow Your Business',
      description:
          'Use these strategies to increase sales and expand your business on nepalibazzar-yorleek.',
      icon: Icons.rocket_launch,
      details: [
        '✓ Add more products regularly',
        '✓ Run seasonal promotions',
        '✓ Participate in flash sales',
        '✓ Offer bulk discounts',
        '✓ Encourage customer reviews',
        '✓ Monitor competitor pricing',
        '✓ Use analytics to understand trends',
        '✓ Expand to new categories',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final step = tutorialSteps[currentStep];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primaryRed,
        title: const Text(
          'Getting Started Tutorial',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Progress indicator
            Container(
              margin: const EdgeInsets.only(bottom: AppTheme.spacing24),
              child: Column(
                children: [
                  // Step indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(tutorialSteps.length, (index) {
                      return Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: index <= currentStep
                              ? AppTheme.primaryRed
                              : Colors.grey[300],
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: index <= currentStep
                                  ? Colors.white
                                  : Colors.grey[600],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppTheme.spacing8),
                  Text(
                    'Step ${currentStep + 1} of ${tutorialSteps.length}',
                    style: AppTheme.bodySmall,
                  ),
                ],
              ),
            ),

            // Icon and title
            Icon(step.icon, size: 64, color: AppTheme.primaryRed),
            const SizedBox(height: AppTheme.spacing16),
            Text(
              step.title,
              textAlign: TextAlign.center,
              style: AppTheme.headingMedium,
            ),
            const SizedBox(height: AppTheme.spacing12),

            // Description
            Container(
              padding: const EdgeInsets.all(AppTheme.spacing12),
              decoration: BoxDecoration(
                color: AppTheme.primaryRed.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                step.description,
                textAlign: TextAlign.center,
                style: AppTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: AppTheme.spacing24),

            // Details
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(step.details.length, (index) {
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index < step.details.length - 1
                            ? AppTheme.spacing12
                            : 0,
                      ),
                      child: Text(
                        step.details[index],
                        style: AppTheme.bodySmall,
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacing32),

            // Action buttons
            Row(
              children: [
                if (currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() => currentStep--);
                      },
                      child: const Padding(
                        padding:
                            EdgeInsets.symmetric(vertical: AppTheme.spacing12),
                        child: Text('← Previous'),
                      ),
                    ),
                  ),
                if (currentStep > 0) const SizedBox(width: AppTheme.spacing12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryRed,
                    ),
                    onPressed: () {
                      if (currentStep < tutorialSteps.length - 1) {
                        setState(() => currentStep++);
                      } else {
                        // Tutorial complete
                        _showCompletionDialog();
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: AppTheme.spacing12),
                      child: Text(
                        currentStep == tutorialSteps.length - 1
                            ? 'Start Selling →'
                            : 'Next →',
                        style: AppTheme.buttonText,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Congratulations!'),
        content: const Text(
          'You\'ve completed the nepalibazzar-yorleek seller tutorial. You\'re now ready to create your first product and start selling!\n\nGood luck with your business!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Review Again'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate to product creation or dashboard
            },
            child: const Text('Go to Dashboard'),
          ),
        ],
      ),
    );
  }
}

class TutorialStep {
  final String title;
  final String description;
  final IconData icon;
  final List<String> details;

  TutorialStep({
    required this.title,
    required this.description,
    required this.icon,
    required this.details,
  });
}
