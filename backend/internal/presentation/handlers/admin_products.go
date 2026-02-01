package handlers

import (
	"log"
	"net/http"

	"nepalibazzar-yorleek/internal/domain"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

// AdminProductHandler handles admin product operations
type AdminProductHandler struct {
	// TODO: Inject product service
}

// NewAdminProductHandler creates a new admin product handler
func NewAdminProductHandler() *AdminProductHandler {
	return &AdminProductHandler{}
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
	product := &domain.Product{
		ID:                uuid.New().String(),
		Title:             req.Name,
		Description:       req.Description,
		BasePriceNPL:      req.Price,
		Currency:          "NPL",
		QuantityAvailable: req.Stock,
		PrimaryCategoryID: req.Category,
		SellerID:          req.OwnerID,
		ThumbnailURL:      &req.ImageURL,
		Status:            domain.ProductStatusActive,
	}

	log.Printf("Creating product: %+v", product)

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

	// Mock response
	products := []ProductResponse{
		{
			ID:            uuid.New().String(),
			Name:          "Premium Pashmina Shawl",
			Description:   "Authentic Kashmiri pashmina",
			Price:         199.99,
			Stock:         50,
			Category:      "Textiles",
			OwnershipType: "NB_OWNED",
		},
		{
			ID:            uuid.New().String(),
			Name:          "Handmade Thangka Painting",
			Description:   "Traditional Tibetan thangka",
			Price:         299.99,
			Stock:         10,
			Category:      "Art",
			OwnershipType: "NB_OWNED",
		},
	}

	c.JSON(http.StatusOK, ProductListResponse{
		Products: products,
		Total:    2,
		Page:     page,
		PageSize: pageSize,
	})
}

// GetProduct retrieves a single product
// GET /api/v1/admin/products/:id
func (h *AdminProductHandler) GetProduct(c *gin.Context) {
	productID := c.Param("id")

	log.Printf("Fetching product: %s", productID)

	// Mock response
	product := ProductResponse{
		ID:            productID,
		Name:          "Premium Pashmina Shawl",
		Description:   "Authentic Kashmiri pashmina",
		Price:         199.99,
		Stock:         50,
		Category:      "Textiles",
		OwnershipType: "NB_OWNED",
	}

	c.JSON(http.StatusOK, product)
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

	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Product updated successfully",
		Data: ProductResponse{
			ID:          productID,
			Name:        req.Name,
			Description: req.Description,
			Price:       req.Price,
			Stock:       req.Stock,
			Category:    req.Category,
		},
	})
}

// DeleteProduct deletes a product
// DELETE /api/v1/admin/products/:id
func (h *AdminProductHandler) DeleteProduct(c *gin.Context) {
	productID := c.Param("id")

	log.Printf("Deleting product: %s", productID)

	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Product deleted successfully",
	})
}
