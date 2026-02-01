import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category_model.dart';
import '../theme/app_theme.dart';

/// Dashboard showing category statistics and metrics
class CategoryAnalyticsDashboard extends ConsumerWidget {
  final List<CategoryHierarchyNode> categories;
  final Map<String, CategoryStatistics> categoryStats;

  const CategoryAnalyticsDashboard({
    Key? key,
    required this.categories,
    required this.categoryStats,
  }) : super(key: key);

  CategoryStatistics _calculateStats(CategoryHierarchyNode node) {
    int productCount = 0;
    int subcategoryCount = node.children?.length ?? 0;
    bool isActive = node.isActive;

    void countProducts(CategoryHierarchyNode n) {
      productCount += categoryStats[n.id]?.productCount ?? 0;
      if (n.hasChildren) {
        for (final child in n.children!) {
          countProducts(child);
        }
      }
    }

    countProducts(node);

    return CategoryStatistics(
      categoryId: node.id,
      categoryName: node.name,
      productCount: productCount,
      subcategoryCount: subcategoryCount,
      isActive: isActive,
      lastModified: DateTime.now(),
    );
  }

  int _getTotalProducts() {
    return categories.fold(0, (sum, cat) {
      int count = categoryStats[cat.id]?.productCount ?? 0;
      if (cat.hasChildren) {
        void countChildren(List<CategoryHierarchyNode> nodes) {
          for (final node in nodes) {
            count += categoryStats[node.id]?.productCount ?? 0;
            if (node.hasChildren) {
              countChildren(node.children!);
            }
          }
        }

        countChildren(cat.children!);
      }
      return sum + count;
    });
  }

  int _getTotalCategories() {
    int count = 0;

    void countAll(List<CategoryHierarchyNode> nodes) {
      count += nodes.length;
      for (final node in nodes) {
        if (node.hasChildren) {
          countAll(node.children!);
        }
      }
    }

    countAll(categories);
    return count;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalProducts = _getTotalProducts();
    final totalCategories = _getTotalCategories();
    final activeCategories = categories.fold(0, (sum, cat) {
      int count = cat.isActive ? 1 : 0;
      if (cat.hasChildren) {
        void countActive(List<CategoryHierarchyNode> nodes) {
          for (final node in nodes) {
            if (node.isActive) count++;
            if (node.hasChildren) {
              countActive(node.children!);
            }
          }
        }

        countActive(cat.children!);
      }
      return sum + count;
    });

    return Column(
      children: [
        // Summary cards
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: 'Total Products',
                value: totalProducts.toString(),
                icon: Icons.shopping_bag,
                color: AppColors.primary,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                title: 'Total Categories',
                value: totalCategories.toString(),
                icon: Icons.category,
                color: Colors.orange,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                title: 'Active',
                value: activeCategories.toString(),
                icon: Icons.check_circle,
                color: Colors.green,
              ),
            ),
          ],
        ),
        SizedBox(height: 24),
        // Top categories by product count
        Text(
          'Top Categories',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12),
        _buildTopCategoriesList(),
      ],
    );
  }

  Widget _buildTopCategoriesList() {
    final flatList = _flattenCategories(categories);
    flatList.sort((a, b) {
      final statsA = categoryStats[a.id]?.productCount ?? 0;
      final statsB = categoryStats[b.id]?.productCount ?? 0;
      return statsB.compareTo(statsA);
    });

    return Column(
      children: flatList.take(10).map((category) {
        final stats = categoryStats[category.id];
        final productCount = stats?.productCount ?? 0;

        return Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    Text(
                      category.fullPath,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$productCount products',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  List<CategoryHierarchyNode> _flattenCategories(
      List<CategoryHierarchyNode> nodes) {
    final result = <CategoryHierarchyNode>[];
    for (final node in nodes) {
      result.add(node);
      if (node.hasChildren) {
        result.addAll(_flattenCategories(node.children!));
      }
    }
    return result;
  }
}

/// Individual stat card
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 28),
              ],
            ),
            SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            SizedBox(height: 4),
            Text(
              title,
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
}

/// Category health check widget
class CategoryHealthCheckWidget extends StatelessWidget {
  final List<CategoryHierarchyNode> categories;
  final Map<String, CategoryStatistics> stats;

  const CategoryHealthCheckWidget({
    Key? key,
    required this.categories,
    required this.stats,
  }) : super(key: key);

  List<HealthIssue> _findIssues() {
    final issues = <HealthIssue>[];

    void checkNode(CategoryHierarchyNode node) {
      // Check for orphaned categories (has no products and no children)
      if (!node.hasChildren && (stats[node.id]?.productCount ?? 0) == 0) {
        issues.add(
          HealthIssue(
            severity: IssueSeverity.warning,
            message: 'Category "${node.name}" has no products or subcategories',
            categoryId: node.id,
          ),
        );
      }

      // Check for deeply nested categories
      final pathParts = node.fullPath.split('>').length;
      if (pathParts > 4) {
        issues.add(
          HealthIssue(
            severity: IssueSeverity.info,
            message:
                'Category "${node.name}" is deeply nested (${pathParts} levels)',
            categoryId: node.id,
          ),
        );
      }

      if (node.hasChildren) {
        for (final child in node.children!) {
          checkNode(child);
        }
      }
    }

    for (final category in categories) {
      checkNode(category);
    }

    return issues;
  }

  @override
  Widget build(BuildContext context) {
    final issues = _findIssues();

    if (issues.isEmpty) {
      return Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.green),
        ),
        child: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 12),
            Text(
              'All categories are healthy',
              style: TextStyle(color: Colors.green),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Health Issues Found: ${issues.length}',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.orange,
          ),
        ),
        SizedBox(height: 12),
        ...issues.map((issue) {
          Color bgColor;
          Color textColor;
          IconData icon;

          switch (issue.severity) {
            case IssueSeverity.error:
              bgColor = Colors.red.shade50;
              textColor = Colors.red;
              icon = Icons.error;
            case IssueSeverity.warning:
              bgColor = Colors.orange.shade50;
              textColor = Colors.orange;
              icon = Icons.warning;
            case IssueSeverity.info:
              bgColor = Colors.blue.shade50;
              textColor = Colors.blue;
              icon = Icons.info;
          }

          return Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: textColor),
              ),
              child: Row(
                children: [
                  Icon(icon, color: textColor, size: 20),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      issue.message,
                      style: TextStyle(color: textColor, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ],
    );
  }
}

/// Health issue data class
class HealthIssue {
  final IssueSeverity severity;
  final String message;
  final String categoryId;

  HealthIssue({
    required this.severity,
    required this.message,
    required this.categoryId,
  });
}

enum IssueSeverity { error, warning, info }

/// Category statistics model
class CategoryStatistics {
  final String categoryId;
  final String categoryName;
  final int productCount;
  final int subcategoryCount;
  final bool isActive;
  final DateTime lastModified;

  CategoryStatistics({
    required this.categoryId,
    required this.categoryName,
    required this.productCount,
    required this.subcategoryCount,
    required this.isActive,
    required this.lastModified,
  });
}
