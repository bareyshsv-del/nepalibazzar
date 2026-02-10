package handlers

import (
	"fmt"
	"net/http"
	"os"
	"path/filepath"
	"strings"
	"time"

	"nepalibazzar-yorleek/internal/application"
	"nepalibazzar-yorleek/internal/domain"

	"github.com/gin-gonic/gin"
)

// CategoryHandler handles HTTP requests for category management
type CategoryHandler struct {
	categoryService *application.CategoryService
}

// NewCategoryHandler creates a new category handler
func NewCategoryHandler(categoryService *application.CategoryService) *CategoryHandler {
	return &CategoryHandler{
		categoryService: categoryService,
	}
}

// ============================================================================
// REQUEST & RESPONSE MODELS
// ============================================================================

// CreateCategoryRequest represents the payload for creating a category
type CreateCategoryRequest struct {
	Name             string  `json:"name" binding:"required"`
	ParentCategoryID *string `json:"parent_category_id"`
	DisplayOrder     int     `json:"display_order"`
	Description      *string `json:"description"`
	IconName         *string `json:"icon_name"`
}

// UpdateCategoryRequest represents the payload for updating a category
type UpdateCategoryRequest struct {
	Name         *string `json:"name"`
	Description  *string `json:"description"`
	IconName     *string `json:"icon_name"`
	IsActive     *bool   `json:"is_active"`
	DisplayOrder *int    `json:"display_order"`
}

// CategoryResponse represents a category in API responses
type CategoryResponse struct {
	ID               string  `json:"id"`
	Name             string  `json:"name"`
	Slug             string  `json:"slug"`
	ParentCategoryID *string `json:"parent_category_id"`
	Level            int     `json:"level"`
	IsActive         bool    `json:"is_active"`
	DisplayOrder     int     `json:"display_order"`
	Description      *string `json:"description"`
	IconName         *string `json:"icon_name"`
	ImageURL         *string `json:"image_url"`
	CreatedAt        string  `json:"created_at"`
	UpdatedAt        string  `json:"updated_at"`
}

// CategoryHierarchyResponse represents a category node in the hierarchy tree
type CategoryHierarchyResponse struct {
	ID           string                       `json:"id"`
	Name         string                       `json:"name"`
	Slug         string                       `json:"slug"`
	Level        int                          `json:"level"`
	IsActive     bool                         `json:"is_active"`
	DisplayOrder int                          `json:"display_order"`
	Description  *string                      `json:"description"`
	IconName     *string                      `json:"icon_name"`
	ImageURL     *string                      `json:"image_url"`
	FullPath     string                       `json:"full_path"`
	Depth        int                          `json:"depth"`
	Children     []*CategoryHierarchyResponse `json:"children"`
	CreatedAt    string                       `json:"created_at"`
	UpdatedAt    string                       `json:"updated_at"`
}

// CategoryImpactResponse shows the impact of category changes
type CategoryImpactResponse struct {
	CategoryID       string   `json:"category_id"`
	CategoryName     string   `json:"category_name"`
	ProductCount     int      `json:"product_count"`
	AffectedProducts []string `json:"affected_products"`
	CanDeactivate    bool     `json:"can_deactivate"`
}

// ============================================================================
// HANDLERS
// ============================================================================

// CreateCategory handles POST /api/v1/admin/categories
// @Summary Create a new category
// @Security Bearer
// @Param request body CreateCategoryRequest true "Category data"
// @Success 201 {object} CategoryResponse
// @Failure 400 {object} ErrorResponse
// @Failure 401 {object} ErrorResponse
func (h *CategoryHandler) CreateCategory(c *gin.Context) {
	adminUserID := c.GetString("admin_user_id")
	if adminUserID == "" {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "unauthorized"})
		return
	}

	var req CreateCategoryRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	input := &application.CreateCategoryInput{
		Name:             req.Name,
		ParentCategoryID: req.ParentCategoryID,
		DisplayOrder:     req.DisplayOrder,
		Description:      req.Description,
		IconName:         req.IconName,
	}

	category, err := h.categoryService.CreateCategory(c.Request.Context(), input, adminUserID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	response := categoryToResponse(category)
	c.JSON(http.StatusCreated, response)
}

// GetCategoryTree handles GET /api/v1/admin/categories/tree
// @Summary Get full category hierarchy tree
// @Success 200 {array} CategoryHierarchyResponse
// @Failure 500 {object} ErrorResponse
func (h *CategoryHandler) GetCategoryTree(c *gin.Context) {
	tree, err := h.categoryService.GetCategoryTree(c.Request.Context())
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	responses := make([]*CategoryHierarchyResponse, len(tree))
	for i, node := range tree {
		responses[i] = hierarchyNodeToResponse(node)
	}

	c.JSON(http.StatusOK, responses)
}

// GetCategoriesFlat handles GET /api/v1/admin/categories/list/all
// @Summary Get all categories as a flat list
// @Success 200 {array} CategoryResponse
// @Failure 500 {object} ErrorResponse
func (h *CategoryHandler) GetCategoriesFlat(c *gin.Context) {
	categories, err := h.categoryService.GetAllCategories(c.Request.Context())
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	responses := make([]*CategoryResponse, len(categories))
	for i, cat := range categories {
		responses[i] = categoryToResponse(cat)
	}

	c.JSON(http.StatusOK, responses)
}

// GetCategory handles GET /api/v1/admin/categories/:id
// @Summary Get a single category by ID
// @Success 200 {object} CategoryResponse
// @Failure 404 {object} ErrorResponse
// @Failure 500 {object} ErrorResponse
func (h *CategoryHandler) GetCategory(c *gin.Context) {
	categoryID := c.Param("id")
	if categoryID == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Category ID is required"})
		return
	}

	category, err := h.categoryService.GetCategoryByID(c.Request.Context(), categoryID)
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "Category not found"})
		return
	}

	response := &CategoryResponse{
		ID:               category.ID,
		Name:             category.Name,
		Slug:             category.Slug,
		ParentCategoryID: category.ParentCategoryID,
		Level:            category.Level,
		IsActive:         category.IsActive,
		DisplayOrder:     category.DisplayOrder,
		Description:      category.Description,
		IconName:         category.IconName,
		ImageURL:         category.ImageURL,
		CreatedAt:        category.CreatedAt.Format("2006-01-02T15:04:05Z07:00"),
		UpdatedAt:        category.UpdatedAt.Format("2006-01-02T15:04:05Z07:00"),
	}

	c.JSON(http.StatusOK, response)
}

// UpdateCategory handles PUT /api/v1/admin/categories/:id
// @Summary Update a category
// @Security Bearer
// @Param id path string true "Category ID"
// @Param request body UpdateCategoryRequest true "Updated category data"
// @Success 200 {object} CategoryResponse
// @Failure 400 {object} ErrorResponse
// @Failure 401 {object} ErrorResponse
// @Failure 404 {object} ErrorResponse
func (h *CategoryHandler) UpdateCategory(c *gin.Context) {
	adminUserID := c.GetString("admin_user_id")
	if adminUserID == "" {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "unauthorized"})
		return
	}

	categoryID := c.Param("id")

	var req UpdateCategoryRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	input := &application.UpdateCategoryInput{
		Name:         req.Name,
		Description:  req.Description,
		IconName:     req.IconName,
		IsActive:     req.IsActive,
		DisplayOrder: req.DisplayOrder,
	}

	category, err := h.categoryService.UpdateCategory(c.Request.Context(), categoryID, input, adminUserID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	response := categoryToResponse(category)
	c.JSON(http.StatusOK, response)
}

// DeactivateCategory handles DELETE /api/v1/admin/categories/:id
// @Summary Deactivate a category
// @Security Bearer
// @Param id path string true "Category ID"
// @Success 204
// @Failure 400 {object} ErrorResponse
// @Failure 401 {object} ErrorResponse
// @Failure 404 {object} ErrorResponse
func (h *CategoryHandler) DeactivateCategory(c *gin.Context) {
	adminUserID := c.GetString("admin_user_id")
	if adminUserID == "" {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "unauthorized"})
		return
	}

	categoryID := c.Param("id")
	reason := c.Query("reason")

	err := h.categoryService.DeactivateCategory(c.Request.Context(), categoryID, adminUserID, &reason)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	c.Status(http.StatusNoContent)
}

// ReorderCategories handles POST /api/v1/admin/categories/:id/reorder
// @Summary Change display order of a category
// @Security Bearer
// @Param id path string true "Category ID"
// @Param order query int true "New display order"
// @Success 204
// @Failure 400 {object} ErrorResponse
// @Failure 401 {object} ErrorResponse
func (h *CategoryHandler) ReorderCategories(c *gin.Context) {
	adminUserID := c.GetString("admin_user_id")
	if adminUserID == "" {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "unauthorized"})
		return
	}

	categoryID := c.Param("id")
	orderStr := c.Query("order")

	var displayOrder int
	if orderStr == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "order parameter required"})
		return
	}

	// Parse order to int
	_, err := fmt.Sscanf(orderStr, "%d", &displayOrder)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid order value"})
		return
	}

	// Call service to reorder
	err = h.categoryService.ReorderCategories(c.Request.Context(), categoryID, displayOrder, adminUserID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	c.Status(http.StatusNoContent)
}

// PreviewCategoryImpact handles GET /api/v1/admin/categories/:id/impact
// @Summary Preview the impact of deactivating a category
// @Security Bearer
// @Param id path string true "Category ID"
// @Success 200 {object} CategoryImpactResponse
// @Failure 401 {object} ErrorResponse
// @Failure 404 {object} ErrorResponse
func (h *CategoryHandler) PreviewCategoryImpact(c *gin.Context) {
	adminUserID := c.GetString("admin_user_id")
	if adminUserID == "" {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "unauthorized"})
		return
	}

	categoryID := c.Param("id")

	impact, err := h.categoryService.PreviewCategoryDeactivation(c.Request.Context(), categoryID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	response := &CategoryImpactResponse{
		CategoryID:       impact.CategoryID,
		CategoryName:     impact.CategoryName,
		ProductCount:     impact.ProductCount,
		AffectedProducts: impact.AffectedProductIDs,
		CanDeactivate:    impact.ProductCount == 0,
	}

	c.JSON(http.StatusOK, response)
}

// ============================================================================
// RESPONSE MAPPING HELPERS
// ============================================================================

func categoryToResponse(cat *domain.Category) *CategoryResponse {
	return &CategoryResponse{
		ID:               cat.ID,
		Name:             cat.Name,
		Slug:             cat.Slug,
		ParentCategoryID: cat.ParentCategoryID,
		Level:            cat.Level,
		IsActive:         cat.IsActive,
		DisplayOrder:     cat.DisplayOrder,
		Description:      cat.Description,
		IconName:         cat.IconName,
		CreatedAt:        cat.CreatedAt.Format("2006-01-02T15:04:05Z"),
		UpdatedAt:        cat.UpdatedAt.Format("2006-01-02T15:04:05Z"),
	}
}

func hierarchyNodeToResponse(node *domain.CategoryHierarchyNode) *CategoryHierarchyResponse {
	response := &CategoryHierarchyResponse{
		ID:           node.ID,
		Name:         node.Name,
		Slug:         node.Slug,
		Level:        node.Level,
		IsActive:     node.IsActive,
		DisplayOrder: node.DisplayOrder,
		Description:  node.Description,
		IconName:     node.IconName,
		ImageURL:     node.ImageURL,
		FullPath:     node.FullPath,
		Depth:        node.Depth,
		CreatedAt:    node.CreatedAt.Format("2006-01-02T15:04:05Z"),
		UpdatedAt:    node.UpdatedAt.Format("2006-01-02T15:04:05Z"),
	}

	if node.Children != nil && len(node.Children) > 0 {
		response.Children = make([]*CategoryHierarchyResponse, len(node.Children))
		for i, child := range node.Children {
			response.Children[i] = hierarchyNodeToResponse(child)
		}
	}

	return response
}

// UploadCategoryImage handles category image uploads
func (h *CategoryHandler) UploadCategoryImage(c *gin.Context) {
	categoryID := c.Param("id")
	if categoryID == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Category ID is required"})
		return
	}

	// Get the file from multipart form
	file, err := c.FormFile("image")
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Image file is required"})
		return
	}

	// Validate file type
	allowedTypes := map[string]bool{
		"image/jpeg": true,
		"image/png":  true,
		"image/gif":  true,
		"image/webp": true,
	}

	if !allowedTypes[file.Header.Get("Content-Type")] {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid image format. Allowed: JPEG, PNG, GIF, WebP"})
		return
	}

	// Validate file size (max 5MB)
	if file.Size > 5*1024*1024 {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Image size must be less than 5MB"})
		return
	}

	// Save the file
	uploadDir := "./uploads/categories"
	// Extract just the filename (remove any path components)
	baseFilename := file.Filename
	if idx := strings.LastIndex(baseFilename, "\\"); idx != -1 {
		baseFilename = baseFilename[idx+1:]
	}
	if idx := strings.LastIndex(baseFilename, "/"); idx != -1 {
		baseFilename = baseFilename[idx+1:]
	}
	// Generate a unique filename with category ID and timestamp
	timestamp := time.Now().UnixNano() / 1000000 // milliseconds
	filename := fmt.Sprintf("%s_%d_%s", categoryID, timestamp, baseFilename)

	// Use absolute path for file operations on Windows
	absUploadDir, err := filepath.Abs(uploadDir)
	if err != nil {
		fmt.Printf("Error getting absolute path: %v\n", err)
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to process upload directory"})
		return
	}

	filePath := filepath.Join(absUploadDir, filename)

	// Ensure directory exists
	if err := createDirIfNotExists(absUploadDir); err != nil {
		fmt.Printf("Error creating upload directory: %v\n", err)
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to create upload directory"})
		return
	}

	// Save file to disk
	if err := c.SaveUploadedFile(file, filePath); err != nil {
		fmt.Printf("Error saving file to %s: %v\n", filePath, err)
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to upload image"})
		return
	}

	fmt.Printf("✅ File saved successfully to: %s\n", filePath)

	// Update category with image URL
	imageURL := fmt.Sprintf("/uploads/categories/%s", filename)
	fmt.Printf("📸 Updating category %s with image URL: %s\n", categoryID, imageURL)
	updatedCategory, err := h.categoryService.UpdateCategoryImage(c.Request.Context(), categoryID, imageURL)
	if err != nil {
		// Delete the file if database update fails
		deleteFile(filePath)
		fmt.Printf("❌ Error updating category: %v\n", err)
		c.JSON(http.StatusInternalServerError, gin.H{"error": fmt.Sprintf("Failed to update category: %v", err)})
		return
	}

	fmt.Printf("✅ Category updated successfully. Image URL in DB: %v\n", updatedCategory.ImageURL)
	// Return success response
	c.JSON(http.StatusOK, gin.H{
		"message":   "Image uploaded successfully",
		"image_url": imageURL,
		"category":  updatedCategory,
	})
}

// Helper function to create directory if it doesn't exist
func createDirIfNotExists(dir string) error {
	if _, err := os.Stat(dir); os.IsNotExist(err) {
		return os.MkdirAll(dir, 0755)
	}
	return nil
}

// Helper function to delete a file
func deleteFile(filepath string) error {
	return os.Remove(filepath)
}
