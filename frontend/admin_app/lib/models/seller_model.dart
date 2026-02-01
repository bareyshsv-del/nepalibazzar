/// Seller model representing marketplace vendors
class Seller {
  final String id;
  final String businessName;
  final String email;
  final String phone;
  final String region;

  /// Status: 'approved', 'pending', 'rejected', 'suspended'
  final String status;

  /// Account balance in USD
  final double balance;

  /// Registration timestamp
  final DateTime registeredAt;

  /// Verification status
  final bool isVerified;

  /// Username created by seller on first login
  final String? username;

  /// Last time seller updated a product
  final DateTime? lastProductUpdate;

  /// Rating from 1-5 stars
  final double rating;

  /// Total number of sales
  final int totalSales;

  /// Total number of reviews
  final int totalReviews;

  const Seller({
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

  /// Create a copy with modified fields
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

  /// Check if seller is verified and active
  bool get isApproved => isVerified && status == 'approved';

  /// Check if seller has created a username
  bool get hasUsername => username != null && username!.isNotEmpty;

  /// Format balance as USD
  String get formattedBalance =>
      '\$${balance.toStringAsFixed(2).replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), ',')}';

  @override
  String toString() => 'Seller(id: $id, businessName: $businessName)';
}
