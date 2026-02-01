/// Product model representing items for sale
class Product {
  final String id;

  /// Optional company that manufactures this product
  final String? companyId;

  /// Multiple craftsmen can be associated with a product
  final List<String> craftsmanIds;

  final String name;
  final String description;
  final String? shortDescription;

  /// Price in USD
  final double price;

  /// Category ID
  final String category;

  /// Firebase Storage URLs for product photos (ordered)
  final List<String> photoUrls;

  /// Index of cover photo in photoUrls
  final int coverPhotoIndex;

  /// Stock quantity available
  final int stock;

  /// Product status: 'active', 'draft', 'archived'
  final String status;

  /// Timestamp when product was created
  final DateTime createdAt;

  /// Timestamp of last update
  final DateTime? lastUpdatedAt;

  /// Technical specifications of the product
  final String? specifications;

  /// Materials used in the product
  final String? materials;

  /// Additional key-value product details
  final Map<String, String>? details;

  const Product({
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

  /// Factory constructor for empty product
  factory Product.empty() {
    return Product(
      id: '',
      craftsmanIds: [],
      name: '',
      description: '',
      price: 0,
      category: '',
      photoUrls: [],
      coverPhotoIndex: 0,
      stock: 0,
      createdAt: DateTime.now(),
    );
  }

  /// Create a copy with modified fields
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

  /// Get cover photo URL
  String? get coverPhotoUrl =>
      photoUrls.isNotEmpty && coverPhotoIndex < photoUrls.length
          ? photoUrls[coverPhotoIndex]
          : null;

  /// Check if product has a company
  bool get hasCompany => companyId != null && companyId!.isNotEmpty;

  /// Format price as USD
  String get formattedPrice => '\$${price.toStringAsFixed(2)}';

  @override
  String toString() => 'Product(id: $id, name: $name, price: $price)';
}
