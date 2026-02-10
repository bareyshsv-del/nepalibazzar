package application

import (
	"context"
	"errors"
	"fmt"
	"strings"
	"time"

	"nepalibazzar-yorleek/internal/domain"
)

// CategoryService handles business logic for category management
type CategoryService struct {
	categoryRepo domain.CategoryRepository
	productRepo  domain.ProductRepository
}

// NewCategoryService creates a new category service
func NewCategoryService(
	categoryRepo domain.CategoryRepository,
	productRepo domain.ProductRepository,
) *CategoryService {
	return &CategoryService{
		categoryRepo: categoryRepo,
		productRepo:  productRepo,
	}
}

// CreateCategoryInput represents the input for creating a category
type CreateCategoryInput struct {
	Name             string
	ParentCategoryID *string
	DisplayOrder     int
	Description      *string
	IconName         *string
}

// CreateCategory creates a new category with validation
func (s *CategoryService) CreateCategory(ctx context.Context, input *CreateCategoryInput, adminUserID string) (*domain.Category, error) {
	// Validation
	if input.Name == "" {
		return nil, errors.New("category name is required")
	}

	if len(strings.TrimSpace(input.Name)) < 2 {
		return nil, errors.New("category name must be at least 2 characters")
	}

	// Determine level based on parent
	var level int
	if input.ParentCategoryID == nil {
		level = 1
	} else {
		parent, err := s.categoryRepo.GetCategoryByID(*input.ParentCategoryID)
		if err != nil {
			return nil, fmt.Errorf("parent category not found: %w", err)
		}

		if !parent.IsActive {
			return nil, errors.New("cannot create subcategory under inactive category")
		}

		if parent.Level >= 3 {
			return nil, errors.New("maximum category depth (3 levels) reached")
		}

		level = parent.Level + 1
	}

	// Validate path
	if err := s.categoryRepo.ValidateCategoryPath(input.ParentCategoryID, level); err != nil {
		return nil, err
	}

	// Create slug from name
	slug := generateSlug(input.Name)

	category := &domain.Category{
		ID:               generateUUID(),
		Name:             strings.TrimSpace(input.Name),
		Slug:             slug,
		ParentCategoryID: input.ParentCategoryID,
		Level:            level,
		IsActive:         true,
		DisplayOrder:     input.DisplayOrder,
		Description:      input.Description,
		IconName:         input.IconName,
		CreatedAt:        time.Now(),
		UpdatedAt:        time.Now(),
	}

	// Save category
	if err := s.categoryRepo.SaveCategory(category); err != nil {
		return nil, fmt.Errorf("failed to save category: %w", err)
	}

	// Log audit
	s.logCategoryAudit(
		ctx,
		category.ID,
		adminUserID,
		domain.CategoryActionCreate,
		nil,
		map[string]interface{}{
			"name":               category.Name,
			"level":              category.Level,
			"parent_category_id": category.ParentCategoryID,
		},
		nil,
	)

	return category, nil
}

// UpdateCategoryInput represents the input for updating a category
type UpdateCategoryInput struct {
	Name         *string
	Description  *string
	IconName     *string
	IsActive     *bool
	DisplayOrder *int
}

// UpdateCategory updates an existing category
func (s *CategoryService) UpdateCategory(ctx context.Context, categoryID string, input *UpdateCategoryInput, adminUserID string) (*domain.Category, error) {
	category, err := s.categoryRepo.GetCategoryByID(categoryID)
	if err != nil {
		return nil, fmt.Errorf("category not found: %w", err)
	}

	oldValues := map[string]interface{}{
		"name":          category.Name,
		"description":   category.Description,
		"icon_name":     category.IconName,
		"is_active":     category.IsActive,
		"display_order": category.DisplayOrder,
	}

	newValues := oldValues

	// Update name if provided
	if input.Name != nil && *input.Name != "" {
		if len(strings.TrimSpace(*input.Name)) < 2 {
			return nil, errors.New("category name must be at least 2 characters")
		}
		category.Name = strings.TrimSpace(*input.Name)
		category.Slug = generateSlug(*input.Name)
		newValues["name"] = category.Name
		newValues["slug"] = category.Slug
	}

	// Update other fields
	if input.Description != nil {
		category.Description = input.Description
		newValues["description"] = input.Description
	}

	if input.IconName != nil {
		category.IconName = input.IconName
		newValues["icon_name"] = input.IconName
	}

	if input.DisplayOrder != nil {
		category.DisplayOrder = *input.DisplayOrder
		newValues["display_order"] = category.DisplayOrder
	}

	if input.IsActive != nil {
		category.IsActive = *input.IsActive
		newValues["is_active"] = category.IsActive
	}

	category.UpdatedAt = time.Now()

	// Save updated category
	if err := s.categoryRepo.UpdateCategory(category); err != nil {
		return nil, fmt.Errorf("failed to update category: %w", err)
	}

	// Log audit
	action := domain.CategoryActionUpdate
	if input.IsActive != nil && *input.IsActive != oldValues["is_active"] {
		if *input.IsActive {
			action = domain.CategoryActionActivate
		} else {
			action = domain.CategoryActionDeactivate
		}
	}

	s.logCategoryAudit(ctx, categoryID, adminUserID, action, oldValues, newValues, nil)

	return category, nil
}

// DeactivateCategory deactivates a category if it has no products
func (s *CategoryService) DeactivateCategory(ctx context.Context, categoryID string, adminUserID string, reason *string) error {
	// Check if category has products
	hasProducts, err := s.categoryRepo.CheckCategoryHasProducts(categoryID)
	if err != nil {
		return fmt.Errorf("failed to check category products: %w", err)
	}

	if hasProducts {
		return errors.New("cannot deactivate category with active products - reassign products first")
	}

	// Deactivate category
	if err := s.categoryRepo.DeactivateCategory(categoryID); err != nil {
		return fmt.Errorf("failed to deactivate category: %w", err)
	}

	// Log audit
	s.logCategoryAudit(
		ctx,
		categoryID,
		adminUserID,
		domain.CategoryActionDeactivate,
		map[string]interface{}{"is_active": true},
		map[string]interface{}{"is_active": false},
		reason,
	)

	return nil
}

// ReorderCategories reorders categories at the same level
func (s *CategoryService) ReorderCategories(ctx context.Context, categoryID string, newDisplayOrder int, adminUserID string) error {
	category, err := s.categoryRepo.GetCategoryByID(categoryID)
	if err != nil {
		return fmt.Errorf("category not found: %w", err)
	}

	oldOrder := category.DisplayOrder

	if err := s.categoryRepo.ReorderCategories(categoryID, newDisplayOrder); err != nil {
		return fmt.Errorf("failed to reorder categories: %w", err)
	}

	// Log audit
	s.logCategoryAudit(
		ctx,
		categoryID,
		adminUserID,
		domain.CategoryActionReorder,
		map[string]interface{}{"display_order": oldOrder},
		map[string]interface{}{"display_order": newDisplayOrder},
		nil,
	)

	return nil
}

// GetCategoryTree retrieves the full category hierarchy
func (s *CategoryService) GetCategoryTree(ctx context.Context) ([]*domain.CategoryHierarchyNode, error) {
	return s.categoryRepo.GetCategoryTree()
}

// GetCategoryByID returns a single category by ID
func (s *CategoryService) GetCategoryByID(ctx context.Context, categoryID string) (*domain.Category, error) {
	return s.categoryRepo.GetCategoryByID(categoryID)
}

// GetCategoryProductCount returns product count for a category
func (s *CategoryService) GetCategoryProductCount(ctx context.Context, categoryID string) (int, error) {
	return s.categoryRepo.GetProductCountByCategory(categoryID)
}

// GetAllCategories returns all active categories as a flat list
func (s *CategoryService) GetAllCategories(ctx context.Context) ([]*domain.Category, error) {
	return s.categoryRepo.ListActiveCategories()
}

// GetCategoryImpactPreview shows what products would be affected by deactivation
type CategoryImpactPreview struct {
	CategoryID         string
	CategoryName       string
	ProductCount       int
	AffectedProductIDs []string
}

// PreviewCategoryDeactivation shows impact before deactivation
func (s *CategoryService) PreviewCategoryDeactivation(ctx context.Context, categoryID string) (*CategoryImpactPreview, error) {
	category, err := s.categoryRepo.GetCategoryByID(categoryID)
	if err != nil {
		return nil, fmt.Errorf("category not found: %w", err)
	}

	count, err := s.categoryRepo.GetProductCountByCategory(categoryID)
	if err != nil {
		return nil, fmt.Errorf("failed to get product count: %w", err)
	}

	// TODO: Get list of affected product IDs
	// This would require additional repository method

	return &CategoryImpactPreview{
		CategoryID:   categoryID,
		CategoryName: category.Name,
		ProductCount: count,
	}, nil
}

// Helper functions

func (s *CategoryService) logCategoryAudit(
	ctx context.Context,
	categoryID string,
	adminUserID string,
	action domain.CategoryAuditAction,
	oldValues map[string]interface{},
	newValues map[string]interface{},
	reason *string,
) {
	log := &domain.CategoryAuditLog{
		ID:          generateUUID(),
		CategoryID:  categoryID,
		AdminUserID: adminUserID,
		Action:      action,
		OldValues:   oldValues,
		NewValues:   newValues,
		Reason:      reason,
		CreatedAt:   time.Now(),
	}

	// Save audit log (ignore errors - logging shouldn't block operations)
	_ = s.categoryRepo.SaveCategoryAuditLog(log)
}

// generateSlug creates a URL-friendly slug from a name
func generateSlug(name string) string {
	slug := strings.ToLower(name)
	slug = strings.TrimSpace(slug)
	slug = strings.ReplaceAll(slug, " ", "-")
	slug = strings.ReplaceAll(slug, "_", "-")
	// Remove non-alphanumeric characters except hyphens
	var result strings.Builder
	for _, r := range slug {
		if (r >= 'a' && r <= 'z') || (r >= '0' && r <= '9') || r == '-' {
			result.WriteRune(r)
		}
	}
	return strings.Trim(result.String(), "-")
}

// UpdateCategoryImage updates a category's image URL
func (s *CategoryService) UpdateCategoryImage(ctx context.Context, categoryID, imageURL string) (*domain.Category, error) {
	// Get the existing category
	category, err := s.categoryRepo.GetCategoryByID(categoryID)
	if err != nil {
		return nil, fmt.Errorf("failed to get category: %w", err)
	}

	if category == nil {
		return nil, errors.New("category not found")
	}

	// Update the image URL
	category.ImageURL = &imageURL
	category.UpdatedAt = time.Now()

	// Save the updated category
	if err := s.categoryRepo.UpdateCategory(category); err != nil {
		return nil, fmt.Errorf("failed to update category: %w", err)
	}

	return category, nil
}

// generateUUID generates a UUID v4 (in real implementation, use actual UUID library)
func generateUUID() string {
	// This should use google.golang.org/uuid or similar
	// Placeholder implementation
	return fmt.Sprintf("cat_%d", time.Now().UnixNano())
}
