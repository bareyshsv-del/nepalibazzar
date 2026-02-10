import 'package:freezed_annotation/freezed_annotation.dart';

part 'vendor_model.freezed.dart';
part 'vendor_model.g.dart';

/// Rich text block for biography content
@freezed
class RichTextBlock with _$RichTextBlock {
  const factory RichTextBlock({
    required String type, // 'paragraph', 'heading', 'image', 'divider'
    required String content,
    @JsonKey(name: 'image_url') String? imageUrl,
  }) = _RichTextBlock;

  factory RichTextBlock.fromJson(Map<String, dynamic> json) =>
      _$RichTextBlockFromJson(json);
}

/// Vendor biography with rich text and images
@freezed
class VendorBiography with _$VendorBiography {
  const factory VendorBiography({
    required String intro, // Short introduction (< 500 chars)
    required List<RichTextBlock> biography, // Rich text blocks
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _VendorBiography;

  factory VendorBiography.fromJson(Map<String, dynamic> json) =>
      _$VendorBiographyFromJson(json);

  const VendorBiography._();

  /// Empty biography template
  static VendorBiography empty() => VendorBiography(
        intro: '',
        biography: [],
        updatedAt: DateTime.now(),
      );
}

/// Craftsman (individual vendor) model
@freezed
class Craftsman with _$Craftsman {
  const factory Craftsman({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    required String name,
    String? bio,
    @JsonKey(name: 'specialized_in') List<String>? specializedIn,
    @JsonKey(name: 'experience_years') int? experienceYears,
    List<String>? certifications,
    double? rating,
    @JsonKey(name: 'review_count') int? reviewCount,
    List<String>? portfolio,
    @JsonKey(name: 'vendor_biography') VendorBiography? vendorBiography,
    String? status,
    @JsonKey(name: 'verified_at') DateTime? verifiedAt,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _Craftsman;

  factory Craftsman.fromJson(Map<String, dynamic> json) =>
      _$CraftsmanFromJson(json);

  const Craftsman._();
}

/// Company (business vendor) model
@freezed
class Company with _$Company {
  const factory Company({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'seller_id') String? sellerId,
    required String name,
    @JsonKey(name: 'registration_number') required String registrationNumber,
    @JsonKey(name: 'business_type') required String businessType,
    String? website,
    @JsonKey(name: 'phone_number') required String phoneNumber,
    required String email,
    required String address,
    required String city,
    String? state,
    @JsonKey(name: 'zip_code') required String zipCode,
    required String country,
    @JsonKey(name: 'founded_year') int? foundedYear,
    @JsonKey(name: 'employee_count') int? employeeCount,
    String? description,
    @JsonKey(name: 'logo_url') String? logoUrl,
    @JsonKey(name: 'cover_image_url') String? coverImageUrl,
    @JsonKey(name: 'vendor_biography') VendorBiography? vendorBiography,
    String? status,
    @JsonKey(name: 'verified_at') DateTime? verifiedAt,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _Company;

  factory Company.fromJson(Map<String, dynamic> json) =>
      _$CompanyFromJson(json);

  const Company._();

  /// Check if company is verified
  bool get isVerified => status == 'VERIFIED' && verifiedAt != null;

  /// Check if company can operate
  bool get canOperate => isVerified;
}

/// Enum for vendor type
enum VendorType {
  craftsman,
  company,
}

/// Generic vendor that can be either craftsman or company
class Vendor {
  final VendorType type;
  final String id;
  final String name;
  final String? description;
  final VendorBiography? biography;
  final String? logoUrl;
  final String? coverImageUrl;
  final String? status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Vendor({
    required this.type,
    required this.id,
    required this.name,
    this.description,
    this.biography,
    this.logoUrl,
    this.coverImageUrl,
    this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create from Craftsman
  factory Vendor.fromCraftsman(Craftsman craftsman) => Vendor(
        type: VendorType.craftsman,
        id: craftsman.id,
        name: craftsman.name,
        description: craftsman.bio,
        biography: craftsman.vendorBiography,
        status: craftsman.status,
        createdAt: craftsman.createdAt,
        updatedAt: craftsman.updatedAt,
      );

  /// Create from Company
  factory Vendor.fromCompany(Company company) => Vendor(
        type: VendorType.company,
        id: company.id,
        name: company.name,
        description: company.description,
        biography: company.vendorBiography,
        logoUrl: company.logoUrl,
        coverImageUrl: company.coverImageUrl,
        status: company.status,
        createdAt: company.createdAt,
        updatedAt: company.updatedAt,
      );
}
