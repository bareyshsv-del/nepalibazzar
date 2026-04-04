package handlers

import (
	"nepalibazzar-yorleek/internal/domain"
	"time"
)

// CreateProductRequest DTO for creating a new product
type CreateProductRequest struct {
	Name               string                `json:"name" binding:"required"`
	Description        string                `json:"description"`
	Price              float64               `json:"price" binding:"required"`
	Stock              int                   `json:"stock" binding:"required"`
	Category           string                `json:"category" binding:"required"`
	SellerID           string                `json:"seller_id"` // Seller/Vendor ID
	OwnershipType      string                `json:"ownership_type" binding:"required"` // NB_OWNED, SELLER_OWNED, NB_REPRESENTED
	OwnerID            string                `json:"owner_id"`
	VendorID           string                `json:"vendor_id"` // Vendor/Craftsman ID
	ImageURL           string                `json:"image_url"`
	CompanyID          *string               `json:"company_id"`    // Optional company
	CraftsmanIDs       []string              `json:"craftsman_ids"` // Optional craftsman(s)
	DiscountPercentage float64               `json:"discount_percentage"` // Discount 0-100%
	DiscountStartDate  *time.Time            `json:"discount_start_date"` // Optional discount start
	DiscountEndDate    *time.Time            `json:"discount_end_date"`   // Optional discount end
	Attributes         map[string]string     `json:"attributes"`          // Key-value attributes
	Media              []domain.ProductMedia `json:"media"`               // Multiple images/videos
	OptionGroups       []domain.OptionGroup  `json:"option_groups"`       // Selection options (Size, Color, etc.)
}

// UpdateProductRequest DTO for updating a product
type UpdateProductRequest struct {
	Name               string                `json:"name"`
	Description        string                `json:"description"`
	Price              float64               `json:"price"`
	Stock              int                   `json:"stock"`
	Category           string                `json:"category"`
	SellerID           string                `json:"seller_id"` // Seller/Vendor ID
	VendorID           string                `json:"vendor_id"` // Vendor/Craftsman ID
	ImageURL           string                `json:"image_url"`
	ThumbnailURL       string                `json:"thumbnail_url"` // Thumbnail image URL
	CompanyID          *string               `json:"company_id"`        // Optional company
	CraftsmanIDs       []string              `json:"craftsman_ids"`     // Optional craftsman(s)
	MinimumOrderQty    int                   `json:"minimum_order_qty"` // Minimum order quantity
	ShippingWeightKg   float64               `json:"shipping_weight_kg"` // Weight in kg
	DiscountPercentage float64               `json:"discount_percentage"` // Discount 0-100%
	DiscountStartDate  *time.Time            `json:"discount_start_date"` // Optional discount start
	DiscountEndDate    *time.Time            `json:"discount_end_date"`   // Optional discount end
	Attributes         map[string]string     `json:"attributes"`
	Media              []domain.ProductMedia `json:"media"`
	OptionGroups       []domain.OptionGroup  `json:"option_groups"` // Selection options (Size, Color, etc.)
}

// ProductResponse DTO for product response
type ProductResponse struct {
	ID                 string                `json:"id"`
	Name               string                `json:"name"`
	Description        string                `json:"description"`
	Price              float64               `json:"price"`
	Stock              int                   `json:"stock"`
	SoldQuantity       int                   `json:"sold_quantity"`
	Category           string                `json:"category"`
	OwnershipType      string                `json:"ownership_type"`
	OwnerID            string                `json:"owner_id"`
	SellerID           string                `json:"seller_id"` // Seller/Vendor ID
	ImageURL           string                `json:"image_url"`
	ThumbnailURL       *string               `json:"thumbnail_url"` // Thumbnail image URL
	CompanyID          *string               `json:"company_id"`        // Optional company
	CraftsmanIDs       []string              `json:"craftsman_ids"`     // Optional craftsman(s)
	MinimumOrderQty    int                   `json:"minimum_order_qty"` // Minimum order quantity
	ShippingWeightKg   float64               `json:"shipping_weight_kg"` // Weight in kg
	DiscountPercentage *float64              `json:"discount_percentage"` // Discount 0-100%
	DiscountStartDate  *time.Time            `json:"discount_start_date"` // Optional discount start
	DiscountEndDate    *time.Time            `json:"discount_end_date"`   // Optional discount end
	CreatedAt          time.Time             `json:"created_at"`
	UpdatedAt          time.Time             `json:"updated_at"`
	Attributes         map[string]string     `json:"attributes"`
	Media              []domain.ProductMedia `json:"media"`
	OptionGroups       []domain.OptionGroup  `json:"option_groups"` // Selection options (Size, Color, etc.)
}

// ProductListResponse DTO for listing products (full details)
type ProductListResponse struct {
	Products []ProductResponse `json:"products"`
	Total    int               `json:"total"`
	Page     int               `json:"page"`
	PageSize int               `json:"page_size"`
}

// ProductGridResponse DTO for lightweight grid display (minimal data)
type ProductGridResponse struct {
	ID              string   `json:"id"`
	Name            string   `json:"name"`
	Price           float64  `json:"price"`
	Stock           int      `json:"stock"`
	SoldQuantity    int      `json:"sold_quantity"`
	ThumbnailURL    *string  `json:"thumbnail_url"`
	Seller          string   `json:"seller"` // Seller name, not ID
	DiscountPercent *float64 `json:"discount_percentage"`
	Category        string   `json:"category"`
}

// ProductGridListResponse DTO for lightweight product grid listing
type ProductGridListResponse struct {
	Products []ProductGridResponse `json:"products"`
	Total    int                   `json:"total"`
	Page     int                   `json:"page"`
	PageSize int                   `json:"page_size"`
}

// SellerResponse DTO for seller response
type SellerResponse struct {
	ID               string    `json:"id"` // Seller/Vendor ID
	BusinessName     string    `json:"business_name"`
	OnboardingStatus string    `json:"onboarding_status"`
	IsActive         bool      `json:"is_active"`
	Rating           float64   `json:"rating"`
	CreatedAt        time.Time `json:"created_at"`
}

// SellerListResponse DTO for listing sellers
type SellerListResponse struct {
	Sellers []SellerResponse `json:"sellers"`
	Total   int              `json:"total"`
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

// ============================================
// VENDOR/CRAFTSMAN DTOs
// ============================================

// RichTextBlockDTO represents a block of rich text content
type RichTextBlockDTO struct {
	Type     string  `json:"type"`
	Content  string  `json:"content"`
	ImageURL *string `json:"image_url,omitempty"`
}

// VendorBiographyDTO represents vendor biography with rich text
type VendorBiographyDTO struct {
	Intro     string             `json:"intro"`
	Biography []RichTextBlockDTO `json:"biography"`
	UpdatedAt time.Time          `json:"updated_at"`
}

// AddCraftsmanRequest DTO for adding a new craftsman
type AddCraftsmanRequest struct {
	Name            string              `json:"name" binding:"required"`
	Bio             string              `json:"bio"`
	SpecializedIn   []string            `json:"specialized_in"`
	ExperienceYears int                 `json:"experience_years"`
	Certifications  []string            `json:"certifications"`
	Portfolio       []string            `json:"portfolio"`        // Image URLs
	VendorBiography *VendorBiographyDTO `json:"vendor_biography"` // Rich text biography
}

// CraftsmanResponse DTO for craftsman response
type CraftsmanResponse struct {
	ID              string              `json:"id"`
	UserID          string              `json:"user_id"`
	Name            string              `json:"name"`
	Bio             string              `json:"bio"`
	SpecializedIn   []string            `json:"specialized_in"`
	ExperienceYears int                 `json:"experience_years"`
	Certifications  []string            `json:"certifications"`
	Rating          float64             `json:"rating"`
	ReviewCount     int                 `json:"review_count"`
	Portfolio       []string            `json:"portfolio"`
	VendorBiography *VendorBiographyDTO `json:"vendor_biography"`
	Status          string              `json:"status"`
	VerifiedAt      *time.Time          `json:"verified_at"`
	CreatedAt       time.Time           `json:"created_at"`
	UpdatedAt       time.Time           `json:"updated_at"`
}

// UpdateCraftsmanRequest DTO for updating a craftsman
type UpdateCraftsmanRequest struct {
	Name            string              `json:"name"`
	Bio             string              `json:"bio"`
	SpecializedIn   []string            `json:"specialized_in"`
	ExperienceYears int                 `json:"experience_years"`
	Certifications  []string            `json:"certifications"`
	Portfolio       []string            `json:"portfolio"`
	VendorBiography *VendorBiographyDTO `json:"vendor_biography"`
}

// AddCompanyRequest DTO for adding a new company
type AddCompanyRequest struct {
	Name               string              `json:"name" binding:"required"`
	RegistrationNumber string              `json:"registration_number" binding:"required"`
	BusinessType       string              `json:"business_type" binding:"required"`
	Website            *string             `json:"website"`
	PhoneNumber        string              `json:"phone_number" binding:"required"`
	Email              string              `json:"email" binding:"required,email"`
	Address            string              `json:"address" binding:"required"`
	City               string              `json:"city" binding:"required"`
	State              string              `json:"state" binding:"required"`
	ZipCode            string              `json:"zip_code" binding:"required"`
	Country            string              `json:"country" binding:"required"`
	FoundedYear        *int                `json:"founded_year"`
	EmployeeCount      *int                `json:"employee_count"`
	Description        string              `json:"description"`
	LogoURL            *string             `json:"logo_url"`
	CoverImageURL      *string             `json:"cover_image_url"`
	VendorBiography    *VendorBiographyDTO `json:"vendor_biography"` // Rich text biography
}

// CompanyResponse DTO for company response
type CompanyResponse struct {
	ID                 string              `json:"id"`
	UserID             string              `json:"user_id"`
	SellerID           *string             `json:"seller_id"`
	Name               string              `json:"name"`
	RegistrationNumber string              `json:"registration_number"`
	BusinessType       string              `json:"business_type"`
	Website            *string             `json:"website"`
	PhoneNumber        string              `json:"phone_number"`
	Email              string              `json:"email"`
	Address            string              `json:"address"`
	City               string              `json:"city"`
	State              string              `json:"state"`
	ZipCode            string              `json:"zip_code"`
	Country            string              `json:"country"`
	FoundedYear        *int                `json:"founded_year"`
	EmployeeCount      *int                `json:"employee_count"`
	Description        string              `json:"description"`
	LogoURL            *string             `json:"logo_url"`
	CoverImageURL      *string             `json:"cover_image_url"`
	VendorBiography    *VendorBiographyDTO `json:"vendor_biography"`
	Status             string              `json:"status"`
	VerifiedAt         *time.Time          `json:"verified_at"`
	CreatedAt          time.Time           `json:"created_at"`
	UpdatedAt          time.Time           `json:"updated_at"`
}

// UpdateCompanyRequest DTO for updating a company
type UpdateCompanyRequest struct {
	Name            string              `json:"name"`
	Website         *string             `json:"website"`
	PhoneNumber     string              `json:"phone_number"`
	Email           string              `json:"email"`
	Address         string              `json:"address"`
	City            string              `json:"city"`
	State           string              `json:"state"`
	ZipCode         string              `json:"zip_code"`
	Country         string              `json:"country"`
	Description     string              `json:"description"`
	LogoURL         *string             `json:"logo_url"`
	CoverImageURL   *string             `json:"cover_image_url"`
	VendorBiography *VendorBiographyDTO `json:"vendor_biography"`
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

// ======================== ORDER DTOs ========================

// OrderItemDTO represents a single item in an order
type OrderItemDTO struct {
	ProductID    string  `json:"product_id"`
	ProductName  string  `json:"product_name"`
	Quantity     int     `json:"quantity"`
	PricePerUnit float64 `json:"price_per_unit"`
	VendorID     *string `json:"vendor_id,omitempty"`
}

// ShippingInfoDTO represents shipping information
type ShippingInfoDTO struct {
	TrackingNumber        *string `json:"tracking_number,omitempty"`
	Carrier               string  `json:"carrier"`
	Status                string  `json:"status"`
	ShippedDate           string  `json:"shipped_date"`
	EstimatedDeliveryDate *string `json:"estimated_delivery_date,omitempty"`
	ActualDeliveryDate    *string `json:"actual_delivery_date,omitempty"`
	ShippingAddress       string  `json:"shipping_address"`
	DeliveryAttempts      *string `json:"delivery_attempts,omitempty"`
}

// CreateOrderRequest DTO for creating a new order
type CreateOrderRequest struct {
	CustomerName   string           `json:"customer_name" binding:"required"`
	CustomerEmail  string           `json:"customer_email" binding:"required"`
	CustomerPhone  string           `json:"customer_phone" binding:"required"`
	Items          []OrderItemDTO   `json:"items" binding:"required"`
	TotalAmount    float64          `json:"total_amount" binding:"required"`
	TaxAmount      float64          `json:"tax_amount"`
	ShippingCost   float64          `json:"shipping_cost"`
	ShippingInfo   *ShippingInfoDTO `json:"shipping_info,omitempty"`
	Notes          *string          `json:"notes,omitempty"`
}

// UpdateOrderRequest DTO for updating an order
type UpdateOrderRequest struct {
	Items          []OrderItemDTO   `json:"items,omitempty"`
	Status         string           `json:"status,omitempty"`
	ShippingInfo   *ShippingInfoDTO `json:"shipping_info,omitempty"`
	Notes          *string          `json:"notes,omitempty"`
	TotalAmount    float64          `json:"total_amount,omitempty"`
	TaxAmount      float64          `json:"tax_amount,omitempty"`
	ShippingCost   float64          `json:"shipping_cost,omitempty"`
}

// OrderResponse DTO for order responses
type OrderResponse struct {
	ID                 string           `json:"id"`
	CustomerID         string           `json:"customer_id"`
	CustomerName       string           `json:"customer_name"`
	CustomerEmail      string           `json:"customer_email"`
	CustomerPhone      string           `json:"customer_phone"`
	Items              []OrderItemDTO   `json:"items"`
	Status             string           `json:"status"`
	TotalAmount        float64          `json:"total_amount"`
	TaxAmount          float64          `json:"tax_amount"`
	ShippingCost       float64          `json:"shipping_cost"`
	CreatedAt          string           `json:"created_at"`
	UpdatedAt          string           `json:"updated_at"`
	ShippingInfo       *ShippingInfoDTO `json:"shipping_info,omitempty"`
	Notes              *string          `json:"notes,omitempty"`
	CancellationReason *string          `json:"cancellation_reason,omitempty"`
}
