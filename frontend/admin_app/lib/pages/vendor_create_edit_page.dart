import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/vendor_model.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/admin_scaffold.dart';
import '../widgets/rich_text_editor.dart';

// Providers for vendor management
final craftsmanDetailProvider =
    FutureProvider.family<Map<String, dynamic>, String>(
        (ref, craftsmanId) async {
  final apiService = await ref.watch(apiServiceProvider.future);
  return await apiService.getCraftsman(craftsmanId);
});

final companyDetailProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, companyId) async {
  final apiService = await ref.watch(apiServiceProvider.future);
  return await apiService.getCompany(companyId);
});

class VendorCreateEditPage extends ConsumerStatefulWidget {
  final String? vendorId;
  final VendorType? vendorType; // 'craftsman' or 'company'

  const VendorCreateEditPage({
    Key? key,
    this.vendorId,
    this.vendorType,
  }) : super(key: key);

  @override
  ConsumerState<VendorCreateEditPage> createState() =>
      _VendorCreateEditPageState();
}

class _VendorCreateEditPageState extends ConsumerState<VendorCreateEditPage> {
  late VendorType selectedType;
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;

  // Craftsman form controllers
  late TextEditingController craftsmanNameController;
  late TextEditingController craftsmanBioController;
  late TextEditingController craftsmanExperienceController;
  List<String> craftsmanSpecializations = [];
  List<String> craftsmanCertifications = [];
  List<String> craftsmanPortfolio = [];
  List<RichTextBlock> craftsmanBiography = [];

  // Company form controllers
  late TextEditingController companyNameController;
  late TextEditingController companyRegNumberController;
  late TextEditingController companyPhoneController;
  late TextEditingController companyEmailController;
  late TextEditingController companyAddressController;
  late TextEditingController companyCityController;
  late TextEditingController companyStateController;
  late TextEditingController companyZipController;
  late TextEditingController companyCountryController;
  late TextEditingController companyWebsiteController;
  late TextEditingController companyDescriptionController;
  String selectedBusinessType = 'Sole Proprietor';
  List<RichTextBlock> companyBiography = [];

  @override
  void initState() {
    super.initState();
    selectedType = widget.vendorType ?? VendorType.craftsman;
    _initializeCraftsmanControllers();
    _initializeCompanyControllers();
  }

  void _initializeCraftsmanControllers() {
    craftsmanNameController = TextEditingController();
    craftsmanBioController = TextEditingController();
    craftsmanExperienceController = TextEditingController();
    craftsmanSpecializations = [];
    craftsmanCertifications = [];
    craftsmanPortfolio = [];
    craftsmanBiography = [];
  }

  void _initializeCompanyControllers() {
    companyNameController = TextEditingController();
    companyRegNumberController = TextEditingController();
    companyPhoneController = TextEditingController();
    companyEmailController = TextEditingController();
    companyAddressController = TextEditingController();
    companyCityController = TextEditingController();
    companyStateController = TextEditingController();
    companyZipController = TextEditingController();
    companyCountryController = TextEditingController();
    companyWebsiteController = TextEditingController();
    companyDescriptionController = TextEditingController();
    selectedBusinessType = 'Sole Proprietor';
    companyBiography = [];
  }

  @override
  void dispose() {
    // Craftsman controllers
    craftsmanNameController.dispose();
    craftsmanBioController.dispose();
    craftsmanExperienceController.dispose();

    // Company controllers
    companyNameController.dispose();
    companyRegNumberController.dispose();
    companyPhoneController.dispose();
    companyEmailController.dispose();
    companyAddressController.dispose();
    companyCityController.dispose();
    companyStateController.dispose();
    companyZipController.dispose();
    companyCountryController.dispose();
    companyWebsiteController.dispose();
    companyDescriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (selectedType == VendorType.craftsman) {
      await _saveCraftsman();
    } else {
      await _saveCompany();
    }
  }

  Future<void> _saveCraftsman() async {
    if (craftsmanNameController.text.isEmpty) {
      setState(() => _error = 'Please enter craftsman name');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final apiService = await ref.read(apiServiceProvider.future);

      final vendorBio = craftsmanBiography.isNotEmpty
          ? {
              'intro': craftsmanBioController.text,
              'biography': craftsmanBiography
                  .map((b) => {
                        'type': b.type,
                        'content': b.content,
                        if (b.imageUrl != null) 'image_url': b.imageUrl,
                      })
                  .toList(),
              'updated_at': DateTime.now()
                  .toUtc()
                  .toIso8601String()
                  .replaceAll(RegExp(r'\.\d+Z$'), 'Z'),
            }
          : null;

      if (widget.vendorId != null) {
        await apiService.updateCraftsman(
          widget.vendorId!,
          name: craftsmanNameController.text,
          bio: craftsmanBioController.text,
          specializedIn: craftsmanSpecializations.isNotEmpty
              ? craftsmanSpecializations
              : null,
          experienceYears: int.tryParse(craftsmanExperienceController.text),
          certifications: craftsmanCertifications.isNotEmpty
              ? craftsmanCertifications
              : null,
          portfolio: craftsmanPortfolio.isNotEmpty ? craftsmanPortfolio : null,
          vendorBiography: vendorBio,
        );
      } else {
        await apiService.addCraftsman(
          name: craftsmanNameController.text,
          bio: craftsmanBioController.text,
          specializedIn: craftsmanSpecializations.isNotEmpty
              ? craftsmanSpecializations
              : null,
          experienceYears: int.tryParse(craftsmanExperienceController.text),
          certifications: craftsmanCertifications.isNotEmpty
              ? craftsmanCertifications
              : null,
          portfolio: craftsmanPortfolio.isNotEmpty ? craftsmanPortfolio : null,
          vendorBiography: vendorBio,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Craftsman saved successfully!')),
        );
        context.go('/admin/vendors');
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _saveCompany() async {
    if (companyNameController.text.isEmpty ||
        companyRegNumberController.text.isEmpty ||
        companyEmailController.text.isEmpty) {
      setState(() => _error = 'Please fill in all required fields');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final apiService = await ref.read(apiServiceProvider.future);

      final vendorBio = companyBiography.isNotEmpty
          ? {
              'intro': companyDescriptionController.text,
              'biography': companyBiography
                  .map((b) => {
                        'type': b.type,
                        'content': b.content,
                        if (b.imageUrl != null) 'image_url': b.imageUrl,
                      })
                  .toList(),
              'updated_at': DateTime.now()
                  .toUtc()
                  .toIso8601String()
                  .replaceAll(RegExp(r'\.\d+Z$'), 'Z'),
            }
          : null;

      if (widget.vendorId != null) {
        await apiService.updateCompany(
          widget.vendorId!,
          name: companyNameController.text,
          phoneNumber: companyPhoneController.text,
          email: companyEmailController.text,
          address: companyAddressController.text,
          city: companyCityController.text,
          state: companyStateController.text,
          zipCode: companyZipController.text,
          country: companyCountryController.text,
          website: companyWebsiteController.text.isNotEmpty
              ? companyWebsiteController.text
              : null,
          description: companyDescriptionController.text,
          vendorBiography: vendorBio,
        );
      } else {
        await apiService.addCompany(
          name: companyNameController.text,
          registrationNumber: companyRegNumberController.text,
          businessType: selectedBusinessType,
          phoneNumber: companyPhoneController.text,
          email: companyEmailController.text,
          address: companyAddressController.text,
          city: companyCityController.text,
          zipCode: companyZipController.text,
          country: companyCountryController.text,
          state: companyStateController.text.isNotEmpty
              ? companyStateController.text
              : null,
          website: companyWebsiteController.text.isNotEmpty
              ? companyWebsiteController.text
              : null,
          description: companyDescriptionController.text,
          vendorBiography: vendorBio,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Company saved successfully!')),
        );
        context.go('/admin/vendors');
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.vendorId != null;
    final isCreating = !isEditing;

    // If editing, try to load vendor data
    if (isEditing && !_isInitialized && selectedType == VendorType.craftsman) {
      return ref.watch(craftsmanDetailProvider(widget.vendorId!)).when(
            loading: () => AdminScaffold(
              title: 'Edit Craftsman',
              currentRoute: '/admin/vendors',
              body: Center(child: CircularProgressIndicator()),
            ),
            error: (err, stack) => AdminScaffold(
              title: 'Edit Craftsman',
              currentRoute: '/admin/vendors',
              body: Center(child: Text('Error loading craftsman: $err')),
            ),
            data: (craftsman) {
              if (!_isInitialized) {
                _loadCraftsmanData(craftsman);
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  setState(() => _isInitialized = true);
                });
              }
              return _buildForm(isCreating);
            },
          );
    }

    if (isEditing && !_isInitialized && selectedType == VendorType.company) {
      return ref.watch(companyDetailProvider(widget.vendorId!)).when(
            loading: () => AdminScaffold(
              title: 'Edit Company',
              currentRoute: '/admin/vendors',
              body: Center(child: CircularProgressIndicator()),
            ),
            error: (err, stack) => AdminScaffold(
              title: 'Edit Company',
              currentRoute: '/admin/vendors',
              body: Center(child: Text('Error loading company: $err')),
            ),
            data: (company) {
              if (!_isInitialized) {
                _loadCompanyData(company);
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  setState(() => _isInitialized = true);
                });
              }
              return _buildForm(isCreating);
            },
          );
    }

    return _buildForm(isCreating);
  }

  void _loadCraftsmanData(Map<String, dynamic> data) {
    craftsmanNameController.text = data['name'] ?? '';
    craftsmanBioController.text = data['bio'] ?? '';
    craftsmanExperienceController.text =
        (data['experience_years'] ?? '').toString();

    if (data['specialized_in'] is List) {
      craftsmanSpecializations =
          List<String>.from(data['specialized_in'] as List);
    }

    if (data['certifications'] is List) {
      craftsmanCertifications =
          List<String>.from(data['certifications'] as List);
    }

    if (data['portfolio'] is List) {
      craftsmanPortfolio = List<String>.from(data['portfolio'] as List);
    }

    if (data['vendor_biography'] is Map) {
      final bio = data['vendor_biography'] as Map<String, dynamic>;
      craftsmanBioController.text = bio['intro'] ?? '';
      if (bio['biography'] is List) {
        craftsmanBiography = (bio['biography'] as List)
            .map((b) => RichTextBlock(
                  type: b['type'] ?? 'paragraph',
                  content: b['content'] ?? '',
                  imageUrl: b['image_url'],
                ))
            .toList();
      }
    }
  }

  void _loadCompanyData(Map<String, dynamic> data) {
    companyNameController.text = data['name'] ?? '';
    companyRegNumberController.text = data['registration_number'] ?? '';
    companyPhoneController.text = data['phone_number'] ?? '';
    companyEmailController.text = data['email'] ?? '';
    companyAddressController.text = data['address'] ?? '';
    companyCityController.text = data['city'] ?? '';
    companyStateController.text = data['state'] ?? '';
    companyZipController.text = data['zip_code'] ?? '';
    companyCountryController.text = data['country'] ?? '';
    companyWebsiteController.text = data['website'] ?? '';
    companyDescriptionController.text = data['description'] ?? '';
    selectedBusinessType = data['business_type'] ?? 'Sole Proprietor';

    if (data['vendor_biography'] is Map) {
      final bio = data['vendor_biography'] as Map<String, dynamic>;
      companyDescriptionController.text = bio['intro'] ?? '';
      if (bio['biography'] is List) {
        companyBiography = (bio['biography'] as List)
            .map((b) => RichTextBlock(
                  type: b['type'] ?? 'paragraph',
                  content: b['content'] ?? '',
                  imageUrl: b['image_url'],
                ))
            .toList();
      }
    }
  }

  Widget _buildForm(bool isCreating) {
    final title = isCreating ? 'Add New Vendor' : 'Edit Vendor';

    return AdminScaffold(
      title: title,
      currentRoute: '/admin/vendors',
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Container(
            constraints: BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.displayMedium,
                ),
                SizedBox(height: 8),
                Text(
                  isCreating
                      ? 'Create a new vendor profile with biography'
                      : 'Edit vendor profile and biography',
                  style: AppTypography.bodyMedium?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: 32),
                // Vendor Type Selection (only for creating)
                if (isCreating) ...[
                  Text(
                    'Select Vendor Type',
                    style: AppTypography.titleMedium,
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildVendorTypeCard(
                          VendorType.craftsman,
                          Icons.person,
                          'Individual Craftsman',
                          'An artisan or individual vendor',
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _buildVendorTypeCard(
                          VendorType.company,
                          Icons.business,
                          'Company',
                          'A registered business entity',
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 32),
                ],
                // Error message
                if (_error != null)
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      border: Border.all(color: Colors.red.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _error!,
                      style: TextStyle(color: Colors.red.shade700),
                    ),
                  ),
                if (_error != null) SizedBox(height: 16),
                // Craftsman Form
                if (selectedType == VendorType.craftsman) _buildCraftsmanForm(),
                // Company Form
                if (selectedType == VendorType.company) _buildCompanyForm(),
                SizedBox(height: 32),
                // Action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: _isLoading
                          ? null
                          : () => context.go('/admin/vendors'),
                      child: Text('Cancel'),
                    ),
                    SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                      ),
                      child: _isLoading
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation(Colors.white),
                              ),
                            )
                          : Text('Save Vendor'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVendorTypeCard(
    VendorType type,
    IconData icon,
    String title,
    String subtitle,
  ) {
    final isSelected = selectedType == type;
    return GestureDetector(
      onTap: () => setState(() => selectedType = type),
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isSelected ? AppColors.primary.withOpacity(0.05) : null,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: isSelected ? AppColors.primary : Colors.grey.shade600,
            ),
            SizedBox(height: 12),
            Text(
              title,
              style: AppTypography.titleSmall?.copyWith(
                color: isSelected ? AppColors.primary : Colors.black87,
              ),
            ),
            SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCraftsmanForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Basic Info Section
        Text('Basic Information', style: AppTypography.titleMedium),
        SizedBox(height: 12),
        _buildTextField(
          controller: craftsmanNameController,
          label: 'Name',
          hint: 'Enter craftsman full name',
          required: true,
        ),
        SizedBox(height: 12),
        _buildTextField(
          controller: craftsmanBioController,
          label: 'Short Bio',
          hint: 'Brief introduction (< 500 characters)',
          maxLines: 3,
        ),
        SizedBox(height: 12),
        _buildTextField(
          controller: craftsmanExperienceController,
          label: 'Years of Experience',
          hint: 'Enter number',
          keyboardType: TextInputType.number,
        ),
        SizedBox(height: 24),
        // Specializations
        Text('Specializations', style: AppTypography.titleMedium),
        SizedBox(height: 12),
        _buildTagInput(
          tags: craftsmanSpecializations,
          onAdd: (tag) => setState(() => craftsmanSpecializations.add(tag)),
          onRemove: (tag) =>
              setState(() => craftsmanSpecializations.remove(tag)),
          hint: 'e.g., Woodcarving, Metalwork',
        ),
        SizedBox(height: 24),
        // Certifications
        Text('Certifications', style: AppTypography.titleMedium),
        SizedBox(height: 12),
        _buildTagInput(
          tags: craftsmanCertifications,
          onAdd: (tag) => setState(() => craftsmanCertifications.add(tag)),
          onRemove: (tag) =>
              setState(() => craftsmanCertifications.remove(tag)),
          hint: 'e.g., ISO Certified',
        ),
        SizedBox(height: 24),
        // Portfolio
        Text('Portfolio Images', style: AppTypography.titleMedium),
        SizedBox(height: 12),
        _buildTagInput(
          tags: craftsmanPortfolio,
          onAdd: (tag) => setState(() => craftsmanPortfolio.add(tag)),
          onRemove: (tag) => setState(() => craftsmanPortfolio.remove(tag)),
          hint: 'Image URLs or /uploads/path',
        ),
        SizedBox(height: 24),
        // Rich Text Biography
        RichTextEditor(
          initialBlocks: craftsmanBiography,
          onChanged: (blocks) => setState(() => craftsmanBiography = blocks),
          label: 'Detailed Biography',
        ),
      ],
    );
  }

  Widget _buildCompanyForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Basic Info Section
        Text('Basic Information', style: AppTypography.titleMedium),
        SizedBox(height: 12),
        _buildTextField(
          controller: companyNameController,
          label: 'Company Name',
          hint: 'Enter company name',
          required: true,
        ),
        SizedBox(height: 12),
        _buildTextField(
          controller: companyRegNumberController,
          label: 'Registration Number',
          hint: 'Company registration number',
          required: true,
        ),
        SizedBox(height: 12),
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButton<String>(
            value: selectedBusinessType,
            isExpanded: true,
            underline: SizedBox(),
            items: [
              'Sole Proprietor',
              'Partnership',
              'Limited Liability Company',
              'Corporation',
              'Cooperative',
              'Other',
            ]
                .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                .toList(),
            onChanged: (value) => setState(
                () => selectedBusinessType = value ?? 'Sole Proprietor'),
          ),
        ),
        SizedBox(height: 24),
        // Contact Info Section
        Text('Contact Information', style: AppTypography.titleMedium),
        SizedBox(height: 12),
        _buildTextField(
          controller: companyEmailController,
          label: 'Email',
          hint: 'company@example.com',
          required: true,
          keyboardType: TextInputType.emailAddress,
        ),
        SizedBox(height: 12),
        _buildTextField(
          controller: companyPhoneController,
          label: 'Phone Number',
          hint: 'Contact phone number',
          required: true,
        ),
        SizedBox(height: 12),
        _buildTextField(
          controller: companyWebsiteController,
          label: 'Website',
          hint: 'https://example.com',
          keyboardType: TextInputType.url,
        ),
        SizedBox(height: 24),
        // Address Section
        Text('Address', style: AppTypography.titleMedium),
        SizedBox(height: 12),
        _buildTextField(
          controller: companyAddressController,
          label: 'Street Address',
          hint: 'Full street address',
          required: true,
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: companyCityController,
                label: 'City',
                hint: 'City',
                required: true,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                controller: companyStateController,
                label: 'State/Province',
                hint: 'State',
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: companyZipController,
                label: 'ZIP Code',
                hint: 'ZIP Code',
                required: true,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                controller: companyCountryController,
                label: 'Country',
                hint: 'Country',
                required: true,
              ),
            ),
          ],
        ),
        SizedBox(height: 24),
        // Company Description
        Text('About Company', style: AppTypography.titleMedium),
        SizedBox(height: 12),
        _buildTextField(
          controller: companyDescriptionController,
          label: 'Description',
          hint: 'Company description and overview',
          maxLines: 4,
        ),
        SizedBox(height: 24),
        // Rich Text Biography
        RichTextEditor(
          initialBlocks: companyBiography,
          onChanged: (blocks) => setState(() => companyBiography = blocks),
          label: 'Company Biography & Story',
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool required = false,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label,
                style: AppTypography.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                )),
            if (required) Text(' *', style: TextStyle(color: Colors.red)),
          ],
        ),
        SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
      ],
    );
  }

  Widget _buildTagInput({
    required List<String> tags,
    required Function(String) onAdd,
    required Function(String) onRemove,
    required String hint,
  }) {
    final TextEditingController tagController = TextEditingController();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: tagController,
                      decoration: InputDecoration(
                        hintText: hint,
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onSubmitted: (value) {
                        if (value.isNotEmpty) {
                          onAdd(value);
                          tagController.clear();
                        }
                      },
                    ),
                  ),
                  SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      if (tagController.text.isNotEmpty) {
                        onAdd(tagController.text);
                        tagController.clear();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                    child: Text('Add'),
                  ),
                ],
              ),
              if (tags.isNotEmpty) ...[
                SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: tags
                      .map((tag) => Chip(
                            label: Text(tag),
                            onDeleted: () => onRemove(tag),
                          ))
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
