package handlers

import "time"

// CreateProductRequest DTO for creating a new product
type CreateProductRequest struct {
	Name          string   `json:"name" binding:"required"`
	Description   string   `json:"description"`
	Price         float64  `json:"price" binding:"required"`
	Stock         int      `json:"stock" binding:"required"`
	Category      string   `json:"category" binding:"required"`
	OwnershipType string   `json:"ownership_type" binding:"required"` // NB_OWNED, SELLER_OWNED, NB_REPRESENTED
	OwnerID       string   `json:"owner_id"`
	ImageURL      string   `json:"image_url"`
	CompanyID     *string  `json:"company_id"`    // Optional company
	CraftsmanIDs  []string `json:"craftsman_ids"` // Optional craftsman(s)
}

// UpdateProductRequest DTO for updating a product
type UpdateProductRequest struct {
	Name         string   `json:"name"`
	Description  string   `json:"description"`
	Price        float64  `json:"price"`
	Stock        int      `json:"stock"`
	Category     string   `json:"category"`
	ImageURL     string   `json:"image_url"`
	CompanyID    *string  `json:"company_id"`    // Optional company
	CraftsmanIDs []string `json:"craftsman_ids"` // Optional craftsman(s)
}

// ProductResponse DTO for product response
type ProductResponse struct {
	ID            string    `json:"id"`
	Name          string    `json:"name"`
	Description   string    `json:"description"`
	Price         float64   `json:"price"`
	Stock         int       `json:"stock"`
	Category      string    `json:"category"`
	OwnershipType string    `json:"ownership_type"`
	OwnerID       string    `json:"owner_id"`
	ImageURL      string    `json:"image_url"`
	CompanyID     *string   `json:"company_id"`    // Optional company
	CraftsmanIDs  []string  `json:"craftsman_ids"` // Optional craftsman(s)
	CreatedAt     time.Time `json:"created_at"`
	UpdatedAt     time.Time `json:"updated_at"`
}

// ProductListResponse DTO for listing products
type ProductListResponse struct {
	Products []ProductResponse `json:"products"`
	Total    int               `json:"total"`
	Page     int               `json:"page"`
	PageSize int               `json:"page_size"`
}

// AddVendorRequest DTO for adding a new vendor partnership
type AddVendorRequest struct {
	SellerID          string  `json:"seller_id" binding:"required"`
	SellerName        string  `json:"seller_name" binding:"required"`
	CommissionPercent float64 `json:"commission_percent" binding:"required"`
}

// VendorResponse DTO for vendor response
type VendorResponse struct {
	ID                string    `json:"id"`
	SellerID          string    `json:"seller_id"`
	SellerName        string    `json:"seller_name"`
	CommissionPercent float64   `json:"commission_percent"`
	IsActive          bool      `json:"is_active"`
	CreatedAt         time.Time `json:"created_at"`
	UpdatedAt         time.Time `json:"updated_at"`
}

// VendorListResponse DTO for listing vendors
type VendorListResponse struct {
	Vendors  []VendorResponse `json:"vendors"`
	Total    int              `json:"total"`
	Page     int              `json:"page"`
	PageSize int              `json:"page_size"`
}

// CommissionResponse DTO for commission response
type CommissionResponse struct {
	ID         string    `json:"id"`
	VendorID   string    `json:"vendor_id"`
	OrderID    string    `json:"order_id"`
	Amount     float64   `json:"amount"`
	Percentage float64   `json:"percentage"`
	Status     string    `json:"status"`
	CreatedAt  time.Time `json:"created_at"`
}

// CommissionListResponse DTO for listing commissions
type CommissionListResponse struct {
	Commissions []CommissionResponse `json:"commissions"`
	Total       int                  `json:"total"`
	Page        int                  `json:"page"`
	PageSize    int                  `json:"page_size"`
	TotalAmount float64              `json:"total_amount"`
}

// ErrorResponse DTO for error responses
type ErrorResponse struct {
	Error      string `json:"error"`
	StatusCode int    `json:"status_code"`
	Message    string `json:"message"`
}

// SuccessResponse DTO for success responses
type SuccessResponse struct {
	Message string      `json:"message"`
	Data    interface{} `json:"data,omitempty"`
}
