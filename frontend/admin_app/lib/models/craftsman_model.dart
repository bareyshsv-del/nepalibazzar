/// Craftsman model representing artisans who create products
class Craftsman {
  final String id;
  final String name;
  final String bio;

  /// Firebase Storage URL for profile image
  final String? profileImageUrl;

  /// List of specialties (e.g., ["Weaving", "Dyeing", "Embroidery"])
  final List<String> specialties;

  /// Timestamp when craftsman was created
  final DateTime createdAt;

  /// Whether the craftsman is active
  final bool isActive;

  const Craftsman({
    required this.id,
    required this.name,
    required this.bio,
    this.profileImageUrl,
    required this.specialties,
    required this.createdAt,
    this.isActive = true,
  });

  /// Factory constructor for empty craftsman
  factory Craftsman.empty() {
    return Craftsman(
      id: '',
      name: '',
      bio: '',
      specialties: [],
      createdAt: DateTime.now(),
    );
  }

  /// Create a copy with modified fields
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

  @override
  String toString() => 'Craftsman(id: $id, name: $name)';
}
