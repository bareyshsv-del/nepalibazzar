import '../models/models.dart';

/// Service for providing mock data during development
class MockDataService {
  /// Get default categories with hierarchical structure
  static List<Category> getDefaultCategories() {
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

  /// Get default craftsmen
  static List<Craftsman> getDefaultCraftsmen() {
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

  /// Get default companies
  static List<Company> getDefaultCompanies() {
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

  /// Get default products
  static List<Product> getDefaultProducts() {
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

  /// Get default sellers
  static List<Seller> getDefaultSellers() {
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

  /// Get admin messages for a seller
  static List<AdminMessage> getAdminMessages(String sellerId) {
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

  /// Get seller reviews
  static List<SellerReview> getSellerReviews(String sellerId) {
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

  /// Get seller activities
  static List<SellerActivity> getSellerActivities(String sellerId) {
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
}
