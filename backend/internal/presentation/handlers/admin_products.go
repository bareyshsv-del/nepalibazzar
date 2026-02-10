package handlers

import (
	"fmt"
	"log"
	"net/http"
	"path/filepath"
	"strings"
	"time"

	"nepalibazzar-yorleek/internal/domain"
	"nepalibazzar-yorleek/internal/infrastructure/repository"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

// AdminProductHandler handles admin product operations
type AdminProductHandler struct {
	productRepo *repository.InMemoryProductRepository
}

// NewAdminProductHandler creates a new admin product handler
func NewAdminProductHandler(productRepo *repository.InMemoryProductRepository) *AdminProductHandler {
	return &AdminProductHandler{
		productRepo: productRepo,
	}
}

// CreateProduct creates a new product (admin only)
// POST /api/v1/admin/products
func (h *AdminProductHandler) CreateProduct(c *gin.Context) {
	var req CreateProductRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, ErrorResponse{
			Error:      "validation_error",
			StatusCode: http.StatusBadRequest,
			Message:    err.Error(),
		})
		return
	}

	// Create product in database
	// Use VendorID if provided, otherwise use OwnerID
	sellerID := req.OwnerID
	if req.VendorID != "" {
		sellerID = req.VendorID
	}

	product := &domain.Product{
		ID:                uuid.New().String(),
		Title:             req.Name,
		Description:       req.Description,
		BasePriceNPL:      req.Price,
		Currency:          "NPL",
		QuantityAvailable: req.Stock,
		PrimaryCategoryID: req.Category,
		SellerID:          sellerID,
		ThumbnailURL:      &req.ImageURL,
		Status:            domain.ProductStatusActive,
		Attributes:        req.Attributes,
		Media:             req.Media,
		OptionGroups:      req.OptionGroups,
	}

	log.Printf("Creating product: %+v", product)

	// Save product to repository
	if err := h.productRepo.SaveProduct(product); err != nil {
		c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error:      "save_error",
			StatusCode: http.StatusInternalServerError,
			Message:    "Failed to save product: " + err.Error(),
		})
		return
	}

	log.Printf("✅ Product saved to repository, persisting to file...")
	// Persist to file
	if err := h.productRepo.SaveToFile("data/products.json"); err != nil {
		log.Printf("⚠️ Warning: Failed to persist product to file: %v", err)
	}

	c.JSON(http.StatusCreated, SuccessResponse{
		Message: "Product created successfully",
		Data: ProductResponse{
			ID:            product.ID,
			Name:          product.Title,
			Description:   product.Description,
			Price:         product.BasePriceNPL,
			Stock:         product.QuantityAvailable,
			Category:      product.PrimaryCategoryID,
			OwnershipType: "NB_OWNED",
			OwnerID:       product.SellerID,
			ImageURL:      req.ImageURL,
			Attributes:    product.Attributes,
			Media:         product.Media,
			OptionGroups:  product.OptionGroups,
			CreatedAt:     product.CreatedAt,
			UpdatedAt:     product.UpdatedAt,
		},
	})
}

// ListProducts lists all products (admin can filter)
// GET /api/v1/admin/products?category=Textiles&page=1&page_size=10
func (h *AdminProductHandler) ListProducts(c *gin.Context) {
	page := 1
	pageSize := 10

	category := c.Query("category")

	// Fetch from database with filters
	log.Printf("Fetching products: category=%s, page=%d, page_size=%d", category, page, pageSize)

	// Get all products from repository
	products, err := h.productRepo.ListAllProducts()
	if err != nil {
		log.Printf("Error fetching products: %v", err)
		c.JSON(http.StatusInternalServerError, gin.H{
			"error": "Failed to fetch products",
		})
		return
	}

	// Convert domain products to response format
	var productResponses []ProductResponse
	for _, p := range products {
		productResponses = append(productResponses, ProductResponse{
			ID:            p.ID,
			Name:          p.Title,
			Description:   p.Description,
			Price:         p.BasePriceNPL,
			Stock:         p.QuantityAvailable,
			Category:      p.PrimaryCategoryID,
			OwnershipType: "NB_OWNED",
			OwnerID:       p.SellerID,
			ImageURL:      "", // Set if available
			Attributes:    p.Attributes,
			Media:         p.Media,
			OptionGroups:  p.OptionGroups,
			CreatedAt:     p.CreatedAt,
			UpdatedAt:     p.UpdatedAt,
		})
	}

	c.JSON(http.StatusOK, ProductListResponse{
		Products: productResponses,
		Total:    len(productResponses),
		Page:     page,
		PageSize: pageSize,
	})
}

// GetProduct retrieves a single product
// GET /api/v1/admin/products/:id
func (h *AdminProductHandler) GetProduct(c *gin.Context) {
	productID := c.Param("id")

	log.Printf("🔍 GetProduct called with ID: %s", productID)

	// Fetch product from repository
	product, err := h.productRepo.GetProductByID(productID)
	if err != nil {
		log.Printf("❌ Product not found for ID %s: %v", productID, err)
		c.JSON(http.StatusNotFound, ErrorResponse{
			Error:      "not_found",
			StatusCode: http.StatusNotFound,
			Message:    "Product not found",
		})
		return
	}

	log.Printf("📦 Product loaded: ID=%s, Title=%s, OptionGroups=%v", product.ID, product.Title, product.OptionGroups)

	imageURL := ""
	if product.ThumbnailURL != nil {
		imageURL = *product.ThumbnailURL
	}

	response := ProductResponse{
		ID:            product.ID,
		Name:          product.Title,
		Description:   product.Description,
		Price:         product.BasePriceNPL,
		Stock:         product.QuantityAvailable,
		Category:      product.PrimaryCategoryID,
		OwnershipType: "NB_OWNED",
		OwnerID:       product.SellerID,
		ImageURL:      imageURL,
		Attributes:    product.Attributes,
		Media:         product.Media,
		OptionGroups:  product.OptionGroups,
		CreatedAt:     product.CreatedAt,
		UpdatedAt:     product.UpdatedAt,
	}

	log.Printf("📤 Returning OptionGroups: %v", response.OptionGroups)
	c.JSON(http.StatusOK, response)
}

// UpdateProduct updates a product
// PUT /api/v1/admin/products/:id
func (h *AdminProductHandler) UpdateProduct(c *gin.Context) {
	productID := c.Param("id")
	var req UpdateProductRequest

	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, ErrorResponse{
			Error:      "validation_error",
			StatusCode: http.StatusBadRequest,
			Message:    err.Error(),
		})
		return
	}

	log.Printf("Updating product: %s", productID)

	// Get existing product
	product, err := h.productRepo.GetProductByID(productID)
	if err != nil {
		c.JSON(http.StatusNotFound, ErrorResponse{
			Error:      "not_found",
			StatusCode: http.StatusNotFound,
			Message:    "Product not found",
		})
		return
	}

	// Update fields
	if req.Name != "" {
		product.Title = req.Name
	}
	if req.Description != "" {
		product.Description = req.Description
	}
	if req.Price > 0 {
		product.BasePriceNPL = req.Price
	}
	if req.Stock >= 0 {
		product.QuantityAvailable = req.Stock
	}
	if req.Category != "" {
		product.PrimaryCategoryID = req.Category
	}
	if req.VendorID != "" {
		product.SellerID = req.VendorID
	}
	if req.ImageURL != "" {
		product.ThumbnailURL = &req.ImageURL
	}
	if req.Attributes != nil {
		product.Attributes = req.Attributes
	}
	if req.Media != nil {
		product.Media = req.Media
	}
	if req.OptionGroups != nil {
		product.OptionGroups = req.OptionGroups
	}
	product.UpdatedAt = time.Now()

	// Save updated product
	if err := h.productRepo.UpdateProduct(product); err != nil {
		c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error:      "update_error",
			StatusCode: http.StatusInternalServerError,
			Message:    "Failed to update product: " + err.Error(),
		})
		return
	}

	// Persist to file
	if err := h.productRepo.SaveToFile("data/products.json"); err != nil {
		log.Printf("⚠️ Warning: Failed to persist product to file: %v", err)
	}

	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Product updated successfully",
		Data: ProductResponse{
			ID:            product.ID,
			Name:          product.Title,
			Description:   product.Description,
			Price:         product.BasePriceNPL,
			Stock:         product.QuantityAvailable,
			Category:      product.PrimaryCategoryID,
			OwnershipType: "NB_OWNED",
			OwnerID:       product.SellerID,
			ImageURL:      *product.ThumbnailURL,
			Attributes:    product.Attributes,
			Media:         product.Media,
			OptionGroups:  product.OptionGroups,
			CreatedAt:     product.CreatedAt,
			UpdatedAt:     product.UpdatedAt,
		},
	})
}

// DeleteProduct deletes a product
// DELETE /api/v1/admin/products/:id
func (h *AdminProductHandler) DeleteProduct(c *gin.Context) {
	productID := c.Param("id")

	log.Printf("Deleting product: %s", productID)

	if err := h.productRepo.DeleteProduct(productID); err != nil {
		c.JSON(http.StatusNotFound, ErrorResponse{
			Error:      "not_found",
			StatusCode: http.StatusNotFound,
			Message:    "Product not found",
		})
		return
	}

	// Persist to file
	if err := h.productRepo.SaveToFile("data/products.json"); err != nil {
		log.Printf("⚠️ Warning: Failed to persist product to file: %v", err)
	}

	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Product deleted successfully",
	})
}

// UploadProductImage handles product image uploads
// POST /api/v1/admin/products/:id/upload
func (h *AdminProductHandler) UploadProductImage(c *gin.Context) {
	productID := c.Param("id")
	if productID == "" {
		c.JSON(http.StatusBadRequest, ErrorResponse{
			Error:      "validation_error",
			StatusCode: http.StatusBadRequest,
			Message:    "Product ID is required",
		})
		return
	}

	// Get the file from multipart form
	file, err := c.FormFile("image")
	if err != nil {
		c.JSON(http.StatusBadRequest, ErrorResponse{
			Error:      "validation_error",
			StatusCode: http.StatusBadRequest,
			Message:    "Image file is required",
		})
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
		c.JSON(http.StatusBadRequest, ErrorResponse{
			Error:      "validation_error",
			StatusCode: http.StatusBadRequest,
			Message:    "Invalid image format. Allowed: JPEG, PNG, GIF, WebP",
		})
		return
	}

	// Validate file size (max 5MB)
	if file.Size > 5*1024*1024 {
		c.JSON(http.StatusBadRequest, ErrorResponse{
			Error:      "validation_error",
			StatusCode: http.StatusBadRequest,
			Message:    "Image size must be less than 5MB",
		})
		return
	}

	// Save the file
	uploadDir := "./uploads/products"
	// Extract just the filename (remove any path components)
	baseFilename := file.Filename
	if idx := strings.LastIndex(baseFilename, "\\"); idx != -1 {
		baseFilename = baseFilename[idx+1:]
	}
	if idx := strings.LastIndex(baseFilename, "/"); idx != -1 {
		baseFilename = baseFilename[idx+1:]
	}
	// Generate a unique filename with product ID and timestamp
	timestamp := time.Now().UnixNano() / 1000000 // milliseconds
	filename := fmt.Sprintf("%s_%d_%s", productID, timestamp, baseFilename)

	// Use absolute path for file operations on Windows
	absUploadDir, err := filepath.Abs(uploadDir)
	if err != nil {
		log.Printf("Error getting absolute path: %v\n", err)
		c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error:      "upload_error",
			StatusCode: http.StatusInternalServerError,
			Message:    "Failed to process upload directory",
		})
		return
	}

	filePath := filepath.Join(absUploadDir, filename)

	// Ensure directory exists
	if err := createDirIfNotExists(absUploadDir); err != nil {
		log.Printf("Error creating upload directory: %v\n", err)
		c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error:      "upload_error",
			StatusCode: http.StatusInternalServerError,
			Message:    "Failed to create upload directory",
		})
		return
	}

	// Save file to disk
	if err := c.SaveUploadedFile(file, filePath); err != nil {
		log.Printf("Error saving file to %s: %v\n", filePath, err)
		c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error:      "upload_error",
			StatusCode: http.StatusInternalServerError,
			Message:    "Failed to upload image",
		})
		return
	}

	log.Printf("✅ File saved successfully to: %s\n", filePath)

	// Return the image URL
	imageURL := fmt.Sprintf("/uploads/products/%s", filename)
	log.Printf("📸 Product image uploaded: %s\n", imageURL)

	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Image uploaded successfully",
		Data: gin.H{
			"image_url": imageURL,
		},
	})
}
