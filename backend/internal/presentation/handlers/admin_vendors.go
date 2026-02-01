package handlers

import (
	"log"
	"net/http"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

// AdminVendorHandler handles admin vendor operations
type AdminVendorHandler struct {
	// TODO: Inject vendor service
}

// NewAdminVendorHandler creates a new admin vendor handler
func NewAdminVendorHandler() *AdminVendorHandler {
	return &AdminVendorHandler{}
}

// AddVendor adds a new vendor partnership
// POST /api/v1/admin/vendors
func (h *AdminVendorHandler) AddVendor(c *gin.Context) {
	var req AddVendorRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, ErrorResponse{
			Error:      "validation_error",
			StatusCode: http.StatusBadRequest,
			Message:    err.Error(),
		})
		return
	}

	log.Printf("Adding vendor: %+v", req)

	c.JSON(http.StatusCreated, SuccessResponse{
		Message: "Vendor added successfully",
		Data: VendorResponse{
			ID:                uuid.New().String(),
			SellerID:          req.SellerID,
			SellerName:        req.SellerName,
			CommissionPercent: req.CommissionPercent,
			IsActive:          true,
		},
	})
}

// ListVendors lists all vendor partnerships
// GET /api/v1/admin/vendors?page=1&page_size=10
func (h *AdminVendorHandler) ListVendors(c *gin.Context) {
	page := 1
	pageSize := 10

	log.Printf("Fetching vendors: page=%d, page_size=%d", page, pageSize)

	// Mock response
	vendors := []VendorResponse{
		{
			ID:                uuid.New().String(),
			SellerID:          "seller-001",
			SellerName:        "Nepalese Crafts Co.",
			CommissionPercent: 15.0,
			IsActive:          true,
		},
		{
			ID:                uuid.New().String(),
			SellerID:          "seller-002",
			SellerName:        "Himalayan Textiles",
			CommissionPercent: 12.0,
			IsActive:          true,
		},
	}

	c.JSON(http.StatusOK, VendorListResponse{
		Vendors:  vendors,
		Total:    2,
		Page:     page,
		PageSize: pageSize,
	})
}

// GetVendor retrieves a single vendor
// GET /api/v1/admin/vendors/:id
func (h *AdminVendorHandler) GetVendor(c *gin.Context) {
	vendorID := c.Param("id")

	log.Printf("Fetching vendor: %s", vendorID)

	// Mock response
	vendor := VendorResponse{
		ID:                vendorID,
		SellerID:          "seller-001",
		SellerName:        "Nepalese Crafts Co.",
		CommissionPercent: 15.0,
		IsActive:          true,
	}

	c.JSON(http.StatusOK, vendor)
}

// UpdateVendor updates a vendor's commission percentage
// PUT /api/v1/admin/vendors/:id
func (h *AdminVendorHandler) UpdateVendor(c *gin.Context) {
	vendorID := c.Param("id")

	var req struct {
		CommissionPercent float64 `json:"commission_percent" binding:"required"`
		IsActive          bool    `json:"is_active"`
	}

	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, ErrorResponse{
			Error:      "validation_error",
			StatusCode: http.StatusBadRequest,
			Message:    err.Error(),
		})
		return
	}

	log.Printf("Updating vendor: %s", vendorID)

	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Vendor updated successfully",
		Data: VendorResponse{
			ID:                vendorID,
			CommissionPercent: req.CommissionPercent,
			IsActive:          req.IsActive,
		},
	})
}

// DeactivateVendor deactivates a vendor partnership
// DELETE /api/v1/admin/vendors/:id
func (h *AdminVendorHandler) DeactivateVendor(c *gin.Context) {
	vendorID := c.Param("id")

	log.Printf("Deactivating vendor: %s", vendorID)

	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Vendor deactivated successfully",
	})
}
