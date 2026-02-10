import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../theme/app_theme.dart';

/// Dialog for creating a new category with parent selection and metadata
class CategoryCreationDialog extends StatefulWidget {
  final List<CategoryHierarchyNode> availableParents;
  final Function(String name, String? parentId, String? description,
      String? icon, List<String> metadata) onSave;

  const CategoryCreationDialog({
    Key? key,
    required this.availableParents,
    required this.onSave,
  }) : super(key: key);

  @override
  State<CategoryCreationDialog> createState() => _CategoryCreationDialogState();
}

class _CategoryCreationDialogState extends State<CategoryCreationDialog> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _metadataController;
  late TextEditingController _iconController;

  String? _selectedParentId;
  int _calculatedLevel = 1;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _descriptionController = TextEditingController();
    _metadataController = TextEditingController();
    _iconController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _metadataController.dispose();
    _iconController.dispose();
    super.dispose();
  }

  List<String> _getChildAvailableParents() {
    // Get all leaf nodes (categories without children or with manageable levels)
    List<CategoryHierarchyNode> leaves = [];
    for (var cat in widget.availableParents) {
      leaves.addAll(cat.getLeafCategories());
    }
    // Only show Level 1 and Level 2 categories as parents (max 3 levels)
    return leaves.where((cat) => cat.level < 3).map((cat) => cat.id).toList();
  }

  void _onParentChanged(String? parentId) {
    setState(() {
      _selectedParentId = parentId;
      if (parentId == null) {
        _calculatedLevel = 1;
      } else {
        // Find the parent and calculate new level
        final parent = _findCategoryById(parentId);
        _calculatedLevel = parent != null ? parent.level + 1 : 1;
      }
    });
  }

  CategoryHierarchyNode? _findCategoryById(String id) {
    for (var cat in widget.availableParents) {
      final found = _searchCategory(cat, id);
      if (found != null) return found;
    }
    return null;
  }

  CategoryHierarchyNode? _searchCategory(
      CategoryHierarchyNode node, String id) {
    if (node.id == id) return node;
    if (node.hasChildren) {
      for (var child in node.children!) {
        final found = _searchCategory(child, id);
        if (found != null) return found;
      }
    }
    return null;
  }

  String _getLevelName(int level) {
    switch (level) {
      case 1:
        return 'Level 1 (Top-level Category)';
      case 2:
        return 'Level 2 (Subcategory)';
      case 3:
        return 'Level 3 (Product Category)';
      default:
        return 'Category';
    }
  }

  List<String> _parseMetadata(String metadata) {
    return metadata
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Create New Category'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category Name
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Category Name *',
                border: OutlineInputBorder(),
                hintText: 'e.g., Pashmina Shawls',
              ),
            ),
            SizedBox(height: 16),

            // Parent Category Selection
            DropdownButtonFormField<String?>(
              value: _selectedParentId,
              decoration: InputDecoration(
                labelText: 'Parent Category',
                border: OutlineInputBorder(),
                hintText: 'Leave empty for top-level',
              ),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text('None (Top-level)'),
                ),
                ...widget.availableParents
                    .expand((cat) => _buildCategoryDropdownItems(cat, 0))
                    .toList(),
              ],
              onChanged: _onParentChanged,
            ),
            SizedBox(height: 16),

            // Category Level Display
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Category Level:',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  Chip(
                    label: Text(_getLevelName(_calculatedLevel)),
                    backgroundColor: Colors.blue.shade100,
                    labelStyle: TextStyle(color: Colors.blue.shade900),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),

            // Description
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
                hintText: 'Brief description of this category',
              ),
              maxLines: 2,
            ),
            SizedBox(height: 16),

            // Searchable Metadata / Keywords
            TextField(
              controller: _metadataController,
              decoration: InputDecoration(
                labelText: 'Searchable Keywords',
                border: OutlineInputBorder(),
                hintText: 'e.g., wool, handmade, kashmir, embroidered',
                helperText:
                    'Separate with commas - used for search & discovery',
              ),
              maxLines: 2,
            ),
            SizedBox(height: 16),

            // Icon Name
            TextField(
              controller: _iconController,
              decoration: InputDecoration(
                labelText: 'Icon Name',
                border: OutlineInputBorder(),
                hintText: 'e.g., shopping_bag, category, favorite',
              ),
            ),
            SizedBox(height: 16),

            // Info Box
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Category Hierarchy Rules:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.amber.shade900,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Maximum 3 levels deep\n'
                    '• Level 1: Top categories (no parent)\n'
                    '• Level 2: Subcategories (Level 1 parent)\n'
                    '• Level 3: Products assigned here\n'
                    '• Keywords help with search discovery',
                    style:
                        TextStyle(fontSize: 12, color: Colors.amber.shade800),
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
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_nameController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Category name is required'),
                  backgroundColor: Colors.red,
                ),
              );
              return;
            }

            final metadata = _parseMetadata(_metadataController.text);

            widget.onSave(
              _nameController.text,
              _selectedParentId,
              _descriptionController.text.isEmpty
                  ? null
                  : _descriptionController.text,
              _iconController.text.isEmpty ? null : _iconController.text,
              metadata,
            );

            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: Text('Create Category'),
        ),
      ],
    );
  }

  List<DropdownMenuItem<String?>> _buildCategoryDropdownItems(
    CategoryHierarchyNode category,
    int depth,
  ) {
    if (category.level >= 3) return [];

    final items = <DropdownMenuItem<String?>>[];
    final prefix = '  ' * depth;

    items.add(
      DropdownMenuItem<String?>(
        value: category.id,
        child: Text('$prefix${category.name} (L${category.level})'),
      ),
    );

    if (category.hasChildren) {
      for (var child in category.children!) {
        items.addAll(_buildCategoryDropdownItems(child, depth + 1));
      }
    }

    return items;
  }
}

/// Dialog for editing an existing category
class CategoryEditDialog extends StatefulWidget {
  final CategoryHierarchyNode category;
  final List<CategoryHierarchyNode> availableParents;
  final Function(String name, String? description, String? icon, bool isActive)
      onSave;

  const CategoryEditDialog({
    Key? key,
    required this.category,
    required this.availableParents,
    required this.onSave,
  }) : super(key: key);

  @override
  State<CategoryEditDialog> createState() => _CategoryEditDialogState();
}

class _CategoryEditDialogState extends State<CategoryEditDialog> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _iconController;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category.name);
    _descriptionController =
        TextEditingController(text: widget.category.description ?? '');
    _iconController =
        TextEditingController(text: widget.category.iconName ?? '');
    _isActive = widget.category.isActive;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _iconController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Edit Category'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Category Name
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Category Name',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),

            // Description
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            SizedBox(height: 16),

            // Icon Name
            TextField(
              controller: _iconController,
              decoration: InputDecoration(
                labelText: 'Icon Name',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),

            // Active Status
            CheckboxListTile(
              title: Text('Active'),
              value: _isActive,
              onChanged: (value) {
                setState(() => _isActive = value ?? true);
              },
              activeColor: AppColors.primary,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_nameController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Category name is required'),
                  backgroundColor: Colors.red,
                ),
              );
              return;
            }

            widget.onSave(
              _nameController.text,
              _descriptionController.text.isEmpty
                  ? null
                  : _descriptionController.text,
              _iconController.text.isEmpty ? null : _iconController.text,
              _isActive,
            );

            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: Text('Save Changes'),
        ),
      ],
    );
  }
}
