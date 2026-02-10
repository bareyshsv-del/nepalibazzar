package repository

import (
	"errors"
	"sync"

	"nepalibazzar-yorleek/internal/domain"

	"github.com/google/uuid"
)

// InMemoryCategoryRepository is an in-memory implementation of CategoryRepository
type InMemoryCategoryRepository struct {
	categories map[string]*domain.Category
	auditLogs  map[string][]*domain.CategoryAuditLog
	mu         sync.RWMutex
}

// NewInMemoryCategoryRepository creates a new in-memory category repository
func NewInMemoryCategoryRepository() *InMemoryCategoryRepository {
	return &InMemoryCategoryRepository{
		categories: make(map[string]*domain.Category),
		auditLogs:  make(map[string][]*domain.CategoryAuditLog),
	}
}

// SaveCategory saves a category
func (r *InMemoryCategoryRepository) SaveCategory(category *domain.Category) error {
	if category == nil {
		return errors.New("category cannot be nil")
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	// Generate ID if not set
	if category.ID == "" {
		category.ID = uuid.New().String()
	}

	r.categories[category.ID] = category
	return nil
}

// GetCategoryByID retrieves a category by ID
func (r *InMemoryCategoryRepository) GetCategoryByID(id string) (*domain.Category, error) {
	if id == "" {
		return nil, errors.New("category ID cannot be empty")
	}

	r.mu.RLock()
	defer r.mu.RUnlock()

	category, exists := r.categories[id]
	if !exists {
		return nil, errors.New("category not found")
	}

	return category, nil
}

// GetCategoryBySlug retrieves a category by slug
func (r *InMemoryCategoryRepository) GetCategoryBySlug(slug string) (*domain.Category, error) {
	if slug == "" {
		return nil, errors.New("slug cannot be empty")
	}

	r.mu.RLock()
	defer r.mu.RUnlock()

	for _, category := range r.categories {
		if category.Slug == slug {
			return category, nil
		}
	}

	return nil, errors.New("category not found")
}

// GetCategoryTree retrieves the full category hierarchy
func (r *InMemoryCategoryRepository) GetCategoryTree() ([]*domain.CategoryHierarchyNode, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	// Get root categories (level 1)
	var roots []*domain.Category
	for _, cat := range r.categories {
		if cat.Level == 1 && cat.IsActive {
			roots = append(roots, cat)
		}
	}

	// Build hierarchy
	var result []*domain.CategoryHierarchyNode
	for _, root := range roots {
		node := r.buildCategoryNode(root)
		result = append(result, node)
	}

	return result, nil
}

// buildCategoryNode recursively builds a category hierarchy node
func (r *InMemoryCategoryRepository) buildCategoryNode(cat *domain.Category) *domain.CategoryHierarchyNode {
	node := &domain.CategoryHierarchyNode{
		ID:           cat.ID,
		Name:         cat.Name,
		Slug:         cat.Slug,
		Level:        cat.Level,
		IsActive:     cat.IsActive,
		DisplayOrder: cat.DisplayOrder,
		Description:  cat.Description,
		IconName:     cat.IconName,
		ImageURL:     cat.ImageURL,
		FullPath:     cat.Name,
		Depth:        cat.Level,
		CreatedAt:    cat.CreatedAt,
		UpdatedAt:    cat.UpdatedAt,
	}

	// Get children
	var children []*domain.CategoryHierarchyNode
	for _, potentialChild := range r.categories {
		if potentialChild.ParentCategoryID != nil &&
			*potentialChild.ParentCategoryID == cat.ID &&
			potentialChild.IsActive {
			childNode := r.buildCategoryNode(potentialChild)
			children = append(children, childNode)
		}
	}

	if len(children) > 0 {
		node.Children = children
	}

	return node
}

// GetChildCategories retrieves all children of a category
func (r *InMemoryCategoryRepository) GetChildCategories(parentID string) ([]*domain.Category, error) {
	if parentID == "" {
		return nil, errors.New("parent ID cannot be empty")
	}

	r.mu.RLock()
	defer r.mu.RUnlock()

	var children []*domain.Category
	for _, cat := range r.categories {
		if cat.ParentCategoryID != nil && *cat.ParentCategoryID == parentID && cat.IsActive {
			children = append(children, cat)
		}
	}

	return children, nil
}

// GetCategoriesByLevel retrieves all categories at a specific level
func (r *InMemoryCategoryRepository) GetCategoriesByLevel(level int) ([]*domain.Category, error) {
	if level < 1 || level > 3 {
		return nil, errors.New("level must be between 1 and 3")
	}

	r.mu.RLock()
	defer r.mu.RUnlock()

	var result []*domain.Category
	for _, cat := range r.categories {
		if cat.Level == level && cat.IsActive {
			result = append(result, cat)
		}
	}

	return result, nil
}

// ListActiveCategories retrieves all active categories
func (r *InMemoryCategoryRepository) ListActiveCategories() ([]*domain.Category, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	var result []*domain.Category
	for _, cat := range r.categories {
		if cat.IsActive {
			result = append(result, cat)
		}
	}

	return result, nil
}

// ValidateCategoryPath validates the path for a new category
func (r *InMemoryCategoryRepository) ValidateCategoryPath(parentID *string, level int) error {
	if parentID == nil {
		if level != 1 {
			return errors.New("root categories must be level 1")
		}
		return nil
	}

	parent, err := r.GetCategoryByID(*parentID)
	if err != nil {
		return errors.New("parent category not found")
	}

	if !parent.IsActive {
		return errors.New("parent category is not active")
	}

	if parent.Level >= 3 {
		return errors.New("maximum category depth reached")
	}

	if parent.Level+1 != level {
		return errors.New("invalid category level")
	}

	return nil
}

// CheckCategoryHasProducts checks if a category has any products
func (r *InMemoryCategoryRepository) CheckCategoryHasProducts(categoryID string) (bool, error) {
	// TODO: Implement when product repository is available
	return false, nil
}

// GetProductCountByCategory gets the product count for a category
func (r *InMemoryCategoryRepository) GetProductCountByCategory(categoryID string) (int, error) {
	// TODO: Implement when product repository is available
	return 0, nil
}

// UpdateCategory updates a category
func (r *InMemoryCategoryRepository) UpdateCategory(category *domain.Category) error {
	if category == nil {
		return errors.New("category cannot be nil")
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.categories[category.ID]; !exists {
		return errors.New("category not found")
	}

	r.categories[category.ID] = category
	return nil
}

// ReorderCategories reorders categories
func (r *InMemoryCategoryRepository) ReorderCategories(categoryID string, newDisplayOrder int) error {
	r.mu.Lock()
	defer r.mu.Unlock()

	category, exists := r.categories[categoryID]
	if !exists {
		return errors.New("category not found")
	}

	category.DisplayOrder = newDisplayOrder
	r.categories[categoryID] = category
	return nil
}

// ActivateCategory activates a category
func (r *InMemoryCategoryRepository) ActivateCategory(categoryID string) error {
	r.mu.Lock()
	defer r.mu.Unlock()

	category, exists := r.categories[categoryID]
	if !exists {
		return errors.New("category not found")
	}

	category.IsActive = true
	r.categories[categoryID] = category
	return nil
}

// DeactivateCategory deactivates a category
func (r *InMemoryCategoryRepository) DeactivateCategory(categoryID string) error {
	r.mu.Lock()
	defer r.mu.Unlock()

	category, exists := r.categories[categoryID]
	if !exists {
		return errors.New("category not found")
	}

	category.IsActive = false
	r.categories[categoryID] = category
	return nil
}

// GetCategoryProductCounts gets product counts for all categories
func (r *InMemoryCategoryRepository) GetCategoryProductCounts() ([]*domain.CategoryProductCount, error) {
	// TODO: Implement when product repository is available
	return []*domain.CategoryProductCount{}, nil
}

// SaveCategoryAuditLog saves an audit log
func (r *InMemoryCategoryRepository) SaveCategoryAuditLog(log *domain.CategoryAuditLog) error {
	if log == nil {
		return errors.New("audit log cannot be nil")
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.auditLogs[log.CategoryID]; !exists {
		r.auditLogs[log.CategoryID] = make([]*domain.CategoryAuditLog, 0)
	}

	r.auditLogs[log.CategoryID] = append(r.auditLogs[log.CategoryID], log)
	return nil
}

// GetCategoryAuditLogs retrieves audit logs for a category
func (r *InMemoryCategoryRepository) GetCategoryAuditLogs(categoryID string, limit int) ([]*domain.CategoryAuditLog, error) {
	if categoryID == "" {
		return nil, errors.New("category ID cannot be empty")
	}

	r.mu.RLock()
	defer r.mu.RUnlock()

	logs, exists := r.auditLogs[categoryID]
	if !exists {
		return []*domain.CategoryAuditLog{}, nil
	}

	if limit <= 0 || limit > len(logs) {
		return logs, nil
	}

	return logs[len(logs)-limit:], nil
}
