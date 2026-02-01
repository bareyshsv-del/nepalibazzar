import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category_model.dart';
import '../theme/app_theme.dart';

/// Displays a category tree with expand/collapse functionality
class CategoryTreeView extends ConsumerWidget {
  final List<CategoryHierarchyNode> categories;
  final Function(CategoryHierarchyNode) onCategorySelected;
  final bool showActions;

  const CategoryTreeView({
    Key? key,
    required this.categories,
    required this.onCategorySelected,
    this.showActions = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      child: Column(
        children: categories
            .map((category) => CategoryTreeNode(
                  node: category,
                  onSelected: onCategorySelected,
                  showActions: showActions,
                  level: 0,
                ))
            .toList(),
      ),
    );
  }
}

/// Individual category node in the tree
class CategoryTreeNode extends StatefulWidget {
  final CategoryHierarchyNode node;
  final Function(CategoryHierarchyNode) onSelected;
  final bool showActions;
  final int level;

  const CategoryTreeNode({
    Key? key,
    required this.node,
    required this.onSelected,
    this.showActions = true,
    this.level = 0,
  }) : super(key: key);

  @override
  State<CategoryTreeNode> createState() => _CategoryTreeNodeState();
}

class _CategoryTreeNodeState extends State<CategoryTreeNode> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final hasChildren = widget.node.hasChildren;
    final isInactive = !widget.node.isActive;

    return Column(
      children: [
        Container(
          margin: EdgeInsets.only(left: widget.level * 24.0),
          child: ExpansionTile(
            onExpansionChanged: (expanded) {
              setState(() => _isExpanded = expanded);
            },
            title: Row(
              children: [
                // Status indicator
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isInactive ? Colors.grey : Colors.green,
                  ),
                ),
                SizedBox(width: 12),
                // Category name
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.node.name,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: isInactive
                              ? Colors.grey.shade600
                              : Colors.black87,
                          decoration: isInactive
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      Text(
                        widget.node.fullPath,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                // Category level badge
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'L${widget.node.level}',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            trailing: hasChildren
                ? Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.primary,
                  )
                : null,
            children: hasChildren
                ? widget.node.children!
                    .map((child) => CategoryTreeNode(
                          node: child,
                          onSelected: widget.onSelected,
                          showActions: widget.showActions,
                          level: widget.level + 1,
                        ))
                    .toList()
                : [],
          ),
        ),
        // Action buttons
        if (widget.showActions)
          Padding(
            padding: EdgeInsets.only(left: (widget.level + 1) * 24.0),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: () => widget.onSelected(widget.node),
                  icon: Icon(Icons.edit, size: 16),
                  label: Text('Edit'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                  ),
                ),
                SizedBox(width: 8),
                if (!widget.node.hasChildren)
                  TextButton.icon(
                    onPressed: () => widget.onSelected(widget.node),
                    icon: Icon(Icons.delete, size: 16),
                    label: Text('Deactivate'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Category creation dialog
class CategoryCreationDialog extends StatefulWidget {
  final List<CategoryHierarchyNode> availableParents;
  final Function(
      String name, String? parentId, String? description, String? icon) onSave;

  const CategoryCreationDialog({
    Key? key,
    required this.availableParents,
    required this.onSave,
  }) : super(key: key);

  @override
  State<CategoryCreationDialog> createState() => _CategoryCreationDialogState();
}

class _CategoryCreationDialogState extends State<CategoryCreationDialog> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _iconController = TextEditingController();
  String? _selectedParentId;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _iconController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Category name is required')),
      );
      return;
    }

    setState(() => _isLoading = true);

    widget.onSave(
      _nameController.text,
      _selectedParentId,
      _descriptionController.text.isEmpty ? null : _descriptionController.text,
      _iconController.text.isEmpty ? null : _iconController.text,
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Create New Category'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Category Name *',
                hintText: 'e.g., Textiles & Wearables',
                border: OutlineInputBorder(),
              ),
              enabled: !_isLoading,
            ),
            SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedParentId,
              decoration: InputDecoration(
                labelText: 'Parent Category',
                hintText: 'Select parent (optional for top-level)',
                border: OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text('Top-level category'),
                ),
                ...widget.availableParents.map((parent) {
                  return DropdownMenuItem(
                    value: parent.id,
                    child: Text('  ${parent.fullPath}'),
                  );
                }).toList(),
              ],
              onChanged: _isLoading
                  ? null
                  : (value) => setState(() => _selectedParentId = value),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Description',
                hintText: 'Category description (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              enabled: !_isLoading,
            ),
            SizedBox(height: 16),
            TextField(
              controller: _iconController,
              decoration: InputDecoration(
                labelText: 'Icon Name',
                hintText: 'e.g., shopping_bag, category',
                border: OutlineInputBorder(),
              ),
              enabled: !_isLoading,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _handleSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
          ),
          child: _isLoading
              ? SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text('Create', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}

/// Category edit dialog
class CategoryEditDialog extends StatefulWidget {
  final CategoryHierarchyNode category;
  final List<CategoryHierarchyNode> availableParents;
  final Function(
      String? name, String? description, String? icon, bool? isActive) onSave;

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
  bool _isLoading = false;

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

  void _handleSave() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Category name is required')),
      );
      return;
    }

    setState(() => _isLoading = true);

    widget.onSave(
      _nameController.text != widget.category.name
          ? _nameController.text
          : null,
      _descriptionController.text != (widget.category.description ?? '')
          ? _descriptionController.text
          : null,
      _iconController.text != (widget.category.iconName ?? '')
          ? _iconController.text
          : null,
      _isActive != widget.category.isActive ? _isActive : null,
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Edit Category'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Category Name',
                border: OutlineInputBorder(),
              ),
              enabled: !_isLoading,
            ),
            SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              enabled: !_isLoading,
            ),
            SizedBox(height: 16),
            TextField(
              controller: _iconController,
              decoration: InputDecoration(
                labelText: 'Icon Name',
                border: OutlineInputBorder(),
              ),
              enabled: !_isLoading,
            ),
            SizedBox(height: 16),
            CheckboxListTile(
              title: Text('Active'),
              value: _isActive,
              onChanged: _isLoading
                  ? null
                  : (value) => setState(() => _isActive = value ?? true),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _handleSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
          ),
          child: _isLoading
              ? SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text('Save', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}

/// Category impact preview dialog (before deactivation)
class CategoryImpactDialog extends StatelessWidget {
  final CategoryImpactPreview impact;
  final Function() onConfirm;

  const CategoryImpactDialog({
    Key? key,
    required this.impact,
    required this.onConfirm,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Deactivate Category?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Category: ${impact.categoryName}',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          if (impact.productCount > 0) ...[
            Text(
              'This will affect ${impact.productCount} product(s):',
              style: TextStyle(color: Colors.red),
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Please reassign these products to other categories first.',
                style: TextStyle(color: Colors.red.shade800, fontSize: 12),
              ),
            ),
          ] else ...[
            Text(
              'No products will be affected.',
              style: TextStyle(color: Colors.green),
            ),
            SizedBox(height: 8),
            Text(
              'This category can be safely deactivated.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        if (impact.canDeactivate)
          ElevatedButton(
            onPressed: onConfirm,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text(
              'Deactivate',
              style: TextStyle(color: Colors.white),
            ),
          ),
      ],
    );
  }
}
