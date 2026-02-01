/// Company model representing businesses/manufacturers
class Company {
  final String id;
  final String name;
  final String description;

  /// Firebase Storage URL for company logo
  final String? logoUrl;

  /// Company website URL
  final String? website;

  /// List of product IDs offered by this company
  final List<String> productsIds;

  /// Timestamp when company was created
  final DateTime createdAt;

  /// Whether the company is active
  final bool isActive;

  const Company({
    required this.id,
    required this.name,
    required this.description,
    this.logoUrl,
    this.website,
    required this.productsIds,
    required this.createdAt,
    this.isActive = true,
  });

  /// Factory constructor for empty company
  factory Company.empty() {
    return Company(
      id: '',
      name: '',
      description: '',
      productsIds: [],
      createdAt: DateTime.now(),
    );
  }

  /// Create a copy with modified fields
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

  @override
  String toString() => 'Company(id: $id, name: $name)';
}
