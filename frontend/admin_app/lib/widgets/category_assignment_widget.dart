import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category_model.dart';
import '../theme/app_theme.dart';

/// Widget for assigning categories to products
class CategoryAssignmentWidget extends ConsumerStatefulWidget {
  final String productId;
  final List<CategoryHierarchyNode> categories;
  final List<String> selectedCategoryIds;
  final Function(List<String> categoryIds) onAssignmentChanged;
  final bool allowMultiple;

  const CategoryAssignmentWidget({
    Key? key,
    required this.productId,
    required this.categories,
    required this.selectedCategoryIds,
    required this.onAssignmentChanged,
    this.allowMultiple = true,
  }) : super(key: key);

  @override
  ConsumerState<CategoryAssignmentWidget> createState() =>
      _CategoryAssignmentWidgetState();
}

class _CategoryAssignmentWidgetState
    extends ConsumerState<CategoryAssignmentWidget> {
  late Set<String> _selectedIds;
  bool _showOnlyLeafCategories = false;

  @override
  void initState() {
    super.initState();
    _selectedIds = Set.from(widget.selectedCategoryIds);
  }

  List<CategoryHierarchyNode> _getLeafCategories(
      List<CategoryHierarchyNode> nodes) {
    final leaves = <CategoryHierarchyNode>[];
    for (final node in nodes) {
      if (!node.hasChildren && node.isActive) {
        leaves.add(node);
      } else if (node.hasChildren) {
        leaves.addAll(_getLeafCategories(node.children!));
      }
    }
    return leaves;
  }

  void _toggleCategory(String categoryId) {
    setState(() {
      if (_selectedIds.contains(categoryId)) {
        _selectedIds.remove(categoryId);
      } else {
        if (!widget.allowMultiple) {
          _selectedIds.clear();
        }
        _selectedIds.add(categoryId);
      }
    });
    widget.onAssignmentChanged(_selectedIds.toList());
  }

  @override
  Widget build(BuildContext context) {
    final categoriesToShow = _showOnlyLeafCategories
        ? _getLeafCategories(widget.categories)
        : widget.categories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Categories',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (widget.allowMultiple)
              FilterChip(
                label: Text('Leaf only'),
                selected: _showOnlyLeafCategories,
                onSelected: (value) =>
                    setState(() => _showOnlyLeafCategories = value),
              ),
          ],
        ),
        SizedBox(height: 12),
        // Category selection tree
        if (_showOnlyLeafCategories)
          Column(
            children: categoriesToShow
                .map((category) => _buildCategoryCheckbox(category))
                .toList(),
          )
        else
          _buildCategoryTree(widget.categories),
        SizedBox(height: 16),
        // Selected categories display
        if (_selectedIds.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selected: ${_selectedIds.length}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _selectedIds
                    .map((id) => Chip(
                          label: Text(_getCategoryName(id)),
                          onDeleted: () => _toggleCategory(id),
                        ))
                    .toList(),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildCategoryTree(List<CategoryHierarchyNode> nodes) {
    return Column(
      children: nodes.map((node) => _buildCategoryNode(node, 0)).toList(),
    );
  }

  Widget _buildCategoryNode(CategoryHierarchyNode node, int level) {
    final isSelected = _selectedIds.contains(node.id);
    final hasChildren = node.hasChildren;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(left: level * 16.0),
          child: InkWell(
            onTap: hasChildren || node.isActive
                ? () => _toggleCategory(node.id)
                : null,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Checkbox(
                    value: isSelected,
                    onChanged: (hasChildren || node.isActive)
                        ? (_) => _toggleCategory(node.id)
                        : null,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          node.name,
                          style: TextStyle(
                            fontSize: 14,
                            color: node.isActive
                                ? Colors.black87
                                : Colors.grey.shade400,
                            decoration: node.isActive
                                ? TextDecoration.none
                                : TextDecoration.lineThrough,
                          ),
                        ),
                        if (hasChildren)
                          Text(
                            '${node.children?.length ?? 0} subcategories',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (hasChildren)
                    Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: Icon(
                        Icons.navigate_next,
                        color: Colors.grey.shade400,
                        size: 20,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (hasChildren)
          ...node.children!
              .map((child) => _buildCategoryNode(child, level + 1))
              .toList(),
      ],
    );
  }

  Widget _buildCategoryCheckbox(CategoryHierarchyNode node) {
    final isSelected = _selectedIds.contains(node.id);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: CheckboxListTile(
        value: isSelected,
        title: Text(node.name),
        subtitle: Text(node.fullPath),
        onChanged: (_) => _toggleCategory(node.id),
        controlAffinity: ListTileControlAffinity.leading,
      ),
    );
  }

  String _getCategoryName(String categoryId) {
    String? findName(List<CategoryHierarchyNode> nodes) {
      for (final node in nodes) {
        if (node.id == categoryId) return node.name;
        if (node.hasChildren) {
          final found = findName(node.children!);
          if (found != null) return found;
        }
      }
      return null;
    }

    return findName(widget.categories) ?? categoryId;
  }
}

/// Quick category selector (for filters, etc.)
class QuickCategorySelector extends StatefulWidget {
  final List<CategoryHierarchyNode> categories;
  final Function(CategoryHierarchyNode) onSelected;
  final bool showOnlyLeaf;

  const QuickCategorySelector({
    Key? key,
    required this.categories,
    required this.onSelected,
    this.showOnlyLeaf = true,
  }) : super(key: key);

  @override
  State<QuickCategorySelector> createState() => _QuickCategorySelectorState();
}

class _QuickCategorySelectorState extends State<QuickCategorySelector> {
  final _searchController = TextEditingController();
  List<CategoryHierarchyNode> _filteredCategories = [];

  @override
  void initState() {
    super.initState();
    _filteredCategories = _getDisplayCategories();
    _searchController.addListener(_filterCategories);
  }

  List<CategoryHierarchyNode> _getDisplayCategories() {
    if (!widget.showOnlyLeaf) return widget.categories;

    final leaves = <CategoryHierarchyNode>[];
    void collectLeaves(List<CategoryHierarchyNode> nodes) {
      for (final node in nodes) {
        if (!node.hasChildren && node.isActive) {
          leaves.add(node);
        } else if (node.hasChildren) {
          collectLeaves(node.children!);
        }
      }
    }

    collectLeaves(widget.categories);
    return leaves;
  }

  void _filterCategories() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCategories = _getDisplayCategories()
          .where((cat) =>
              cat.name.toLowerCase().contains(query) ||
              cat.fullPath.toLowerCase().contains(query))
          .toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search categories...',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 16),
          ),
        ),
        SizedBox(height: 12),
        SizedBox(
          height: 300,
          child: ListView.builder(
            itemCount: _filteredCategories.length,
            itemBuilder: (context, index) {
              final category = _filteredCategories[index];
              return ListTile(
                title: Text(category.name),
                subtitle: Text(category.fullPath),
                trailing: Icon(Icons.arrow_forward),
                onTap: () {
                  widget.onSelected(category);
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Category breadcrumb navigator
class CategoryBreadcrumb extends StatelessWidget {
  final List<CategoryHierarchyNode> breadcrumbPath;
  final Function(CategoryHierarchyNode) onNavigate;

  const CategoryBreadcrumb({
    Key? key,
    required this.breadcrumbPath,
    required this.onNavigate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          TextButton.icon(
            onPressed: () => onNavigate(CategoryHierarchyNode.root()),
            icon: Icon(Icons.home, size: 18),
            label: Text('All'),
          ),
          ...breadcrumbPath.map((category) {
            final index = breadcrumbPath.indexOf(category);
            return Row(
              children: [
                Icon(Icons.chevron_right, size: 18),
                TextButton(
                  onPressed: () => onNavigate(category),
                  child: Text(category.name),
                ),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }
}
