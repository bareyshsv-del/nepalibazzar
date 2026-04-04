package domain

import (
	"time"
)

// User domain entity
type User struct {
	ID                string
	Email             string
	PasswordHash      string
	PhoneNumber       *string
	Role              UserRole
	Status            UserStatus
	GoogleOAuthID     *string
	FirebaseUID       *string
	PreferredLanguage string
	CreatedAt         time.Time
	UpdatedAt         time.Time
	LastLoginAt       *time.Time
}

type UserRole string

const (
	RoleConsumer UserRole = "CONSUMER"
	RoleSeller   UserRole = "SELLER"
	RoleAdmin    UserRole = "ADMIN"
)

type UserStatus string

const (
	UserStatusActive      UserStatus = "ACTIVE"
	UserStatusSuspended   UserStatus = "SUSPENDED"
	UserStatusDeactivated UserStatus = "DEACTIVATED"
)

// UserRepository interface
type UserRepository interface {
	SaveUser(user *User) error
	GetUserByID(id string) (*User, error)
	GetUserByEmail(email string) (*User, error)
	GetUserByGoogleOAuthID(id string) (*User, error)
	UpdateUser(user *User) error
	DeleteUser(id string) error
}

// Seller domain entity
type Seller struct {
	ID                      string
	UserID                  string
	BusinessName            *string
	BusinessRegistrationNo  *string
	BusinessRegion          *string
	BusinessType            *string
	CurrentMilestone        int
	OnboardingStatus        SellerOnboardingStatus
	ProfileSetupCompletedAt *time.Time
	IdentityDocVerifiedAt   *time.Time
	BusinessDocVerifiedAt   *time.Time
	FirstProductUploadedAt  *time.Time
	ProvisionallyApprovedAt *time.Time
	PayoutSetupCompletedAt  *time.Time
	FieldVerificationAt     *time.Time
	FullyVerifiedAt         *time.Time
	RejectionReason         *string
	RejectionDate           *time.Time
	IsActive                bool
	TotalEarningsNPL        float64
	Rating                  float64
	VerifiedBadgeEnabled    bool
	CreatedAt               time.Time
	UpdatedAt               time.Time
}

type SellerOnboardingStatus string

const (
	SellerStatusInProgress            SellerOnboardingStatus = "IN_PROGRESS"
	SellerStatusProvisionallyApproved SellerOnboardingStatus = "PROVISIONALLY_APPROVED"
	SellerStatusFullyVerified         SellerOnboardingStatus = "FULLY_VERIFIED"
	SellerStatusRejected              SellerOnboardingStatus = "REJECTED"
	SellerStatusSuspended             SellerOnboardingStatus = "SUSPENDED"
)

// Seller milestone numbers
const (
	MilestoneAccountCreation     = 1
	MilestoneProfileSetup        = 2
	MilestoneDocumentUpload      = 3
	MilestoneProductProof        = 4
	MilestoneProvisionalApproval = 5
	MilestonePayoutSetup         = 6
	MilestoneFieldVerification   = 7
	MilestoneFullyVerified       = 8
)

// Business rules
func (s *Seller) CanViewCustomRequests() bool {
	return s.CurrentMilestone >= MilestoneDocumentUpload && s.IsActive
}

func (s *Seller) CanSubmitBids() bool {
	return s.OnboardingStatus == SellerStatusProvisionallyApproved || s.OnboardingStatus == SellerStatusFullyVerified
}

func (s *Seller) CanUploadProducts() bool {
	return s.CurrentMilestone >= MilestoneProfileSetup && s.IsActive
}

func (s *Seller) AdvanceMilestone() {
	if s.CurrentMilestone < MilestoneFullyVerified {
		s.CurrentMilestone++
	}
}

// SellerRepository interface
type SellerRepository interface {
	SaveSeller(seller *Seller) error
	GetSellerByID(id string) (*Seller, error)
	GetSellerByUserID(userID string) (*Seller, error)
	ListSellersByMilestone(milestone int) ([]*Seller, error)
	ListSellersByStatus(status SellerOnboardingStatus) ([]*Seller, error)
	UpdateSeller(seller *Seller) error
	UpdateMilestone(sellerID string, milestone int) error
}

// Product domain entity
type Product struct {
	ID                   string
	SellerID             string
	Title                string
	Description          string
	SKU                  *string
	BasePriceNPL         float64
	Currency             string
	PrimaryCategoryID    string
	SecondaryCategoryID  *string
	Tags                 []string
	ThumbnailURL         *string
	Media                []ProductMedia
	QuantityAvailable    int
	SoldQuantity         int                // Quantity sold
	MinimumOrderQty      int            // Minimum quantity per order
	ShippingWeightKg     float64        // Weight in kilograms
	DiscountPercentage   *float64       // Discount percentage (0-100)
	DiscountStartDate    *time.Time     // Discount period start
	DiscountEndDate      *time.Time     // Discount period end
	IsLimitedEdition     bool
	CustomizationOptions []CustomizationOption
	OptionGroups         []OptionGroup // Selection options like Size, Color, etc.
	Status               ProductStatus
	Attributes           map[string]string // Key-value attributes (e.g., color: red, size: M)
	IsFeatured           bool
	ViewCount            int
	LikeCount            int
	OrderCount           int
	CreatedAt            time.Time
	UpdatedAt            time.Time
}

type ProductStatus string

const (
	ProductStatusDraft    ProductStatus = "DRAFT"
	ProductStatusActive   ProductStatus = "ACTIVE"
	ProductStatusArchived ProductStatus = "ARCHIVED"
	ProductStatusFlagged  ProductStatus = "FLAGGED"
)

type ProductMedia struct {
	Type    string `json:"type"`    // "photo" or "video"
	URL     string `json:"url"`
	Order   int    `json:"order"`
	Caption *string `json:"caption"`
}

type CustomizationOption struct {
	Name          string
	Type          string // "SELECT", "TEXT", "NUMBER"
	AllowedValues []string
}

// OptionGroup represents a selection option for products (e.g., Size, Color, Length)
type OptionGroup struct {
	Name           string             `json:"name"`                       // e.g., "Size", "Color", "Material"
	Type           string             `json:"type"`                       // "simple", "priced", or "modifier"
	SimpleValues   []string           `json:"simple_values,omitempty"`    // For simple options like colors
	PricedValues   map[string]float64 `json:"priced_values,omitempty"`   // For priced options like sizes
	ModifierType   string             `json:"modifier_type,omitempty"`    // "amount" or "percentage" (for modifier type)
	ModifierValues map[string]float64 `json:"modifier_values,omitempty"` // e.g., {"Gold": 50, "Silver": 25}
}

// ProductRepository interface
type ProductRepository interface {
	SaveProduct(product *Product) error
	GetProductByID(id string) (*Product, error)
	ListProductsBySeller(sellerID string) ([]*Product, error)
	ListProductsByCategory(categoryID string) ([]*Product, error)
	UpdateProduct(product *Product) error
	DeleteProduct(id string) error
}

// Custom Request (Reverse Bidding) domain entity
type CustomRequest struct {
	ID                    string
	BuyerID               string
	Title                 string
	Description           string
	BudgetMinNPL          *float64
	BudgetMaxNPL          *float64
	RequestType           CustomRequestType
	Visibility            RequestVisibility
	InvitedSellerIDs      []string
	ReferenceImages       []string
	BidSubmissionDeadline time.Time
	DeliveryTimelineDays  *int
	PreferredDeliveryDate *time.Time
	Status                CustomRequestStatus
	WinnerBidID           *string
	BidCount              int
	CreatedAt             time.Time
	UpdatedAt             time.Time
}

type CustomRequestType string

const (
	CustomRequestTypeOneOff   CustomRequestType = "ONE_OFF_CUSTOM"
	CustomRequestTypeBulk     CustomRequestType = "BULK_ORDER"
	CustomRequestTypeMaterial CustomRequestType = "MATERIAL_SOURCING"
)

type RequestVisibility string

const (
	VisibilityPublic      RequestVisibility = "PUBLIC"
	VisibilityInvitedOnly RequestVisibility = "INVITED_SELLERS_ONLY"
	VisibilityPrivate     RequestVisibility = "PRIVATE"
)

type CustomRequestStatus string

const (
	RequestStatusOpen      CustomRequestStatus = "OPEN"
	RequestStatusInReview  CustomRequestStatus = "IN_REVIEW"
	RequestStatusAwarded   CustomRequestStatus = "AWARDED"
	RequestStatusCancelled CustomRequestStatus = "CANCELLED"
	RequestStatusCompleted CustomRequestStatus = "COMPLETED"
)

// Bid (Sealed) domain entity
type Bid struct {
	ID                    string
	CustomRequestID       string
	SellerID              string
	BidAmountNPL          float64
	Currency              string
	ProposalSummary       *string
	ProposalDetails       *string
	TimelineDays          *int
	DeliveryDateEst       *time.Time
	CustomizationApproach *string
	MaterialsToUse        *string
	Status                BidStatus
	RejectionReason       *string
	IsSealed              bool
	BidExpiry             time.Time
	CreatedAt             time.Time
	UpdatedAt             time.Time
}

type BidStatus string

const (
	BidStatusSubmitted BidStatus = "SUBMITTED"
	BidStatusRejected  BidStatus = "REJECTED"
	BidStatusAccepted  BidStatus = "ACCEPTED"
	BidStatusCancelled BidStatus = "CANCELLED"
)

// Business rule: sellers cannot see other sellers' bids
func (b *Bid) IsVisibleToSeller(sellerID string) bool {
	return b.IsSealed && b.SellerID == sellerID
}

// BidRepository interface
type BidRepository interface {
	SaveBid(bid *Bid) error
	GetBidByID(id string) (*Bid, error)
	GetBidBySellerAndRequest(sellerID, requestID string) (*Bid, error)
	ListBidsByRequest(requestID string) ([]*Bid, error)
	ListBidsForSeller(sellerID string) ([]*Bid, error)
	UpdateBid(bid *Bid) error
}

// Order domain entity
type Order struct {
	ID                 string
	OrderNumber        string
	BuyerID            string
	SellerID           string
	SourceType         OrderSourceType
	SourceProductID    *string
	SourceBidID        *string
	Title              string
	Description        *string
	SubtotalNPL        float64
	PlatformFeeNPL     float64
	TaxNPL             float64
	TotalNPL           float64
	Currency           string
	Status             OrderStatus
	OrderDate          time.Time
	PaymentConfirmedAt *time.Time
	ShippedAt          *time.Time
	DeliveryDate       *time.Time
	CompletedAt        *time.Time
	ShippingAddress    map[string]interface{}
	TrackingNumber     *string
	BuyerNotes         *string
	SellerNotes        *string
	CreatedAt          time.Time
	UpdatedAt          time.Time
}

type OrderSourceType string

const (
	OrderSourceDirect        OrderSourceType = "DIRECT_PURCHASE"
	OrderSourceCustomRequest OrderSourceType = "CUSTOM_REQUEST"
)

type OrderStatus string

const (
	OrderStatusPendingPayment   OrderStatus = "PENDING_PAYMENT"
	OrderStatusPaymentConfirmed OrderStatus = "PAYMENT_CONFIRMED"
	OrderStatusPreparing        OrderStatus = "PREPARING"
	OrderStatusShipped          OrderStatus = "SHIPPED"
	OrderStatusDelivered        OrderStatus = "DELIVERED"
	OrderStatusCancelled        OrderStatus = "CANCELLED"
	OrderStatusDisputed         OrderStatus = "DISPUTED"
)

// OrderRepository interface
type OrderRepository interface {
	SaveOrder(order *Order) error
	GetOrderByID(id string) (*Order, error)
	GetOrderByNumber(number string) (*Order, error)
	ListOrdersByBuyer(buyerID string) ([]*Order, error)
	ListOrdersBySeller(sellerID string) ([]*Order, error)
	UpdateOrder(order *Order) error
}

// Escrow domain entity
type Escrow struct {
	ID                string
	OrderID           string
	BuyerID           string
	SellerID          string
	AmountNPL         float64
	PlatformFeeNPL    float64
	SellerPayoutNPL   float64
	Status            EscrowStatus
	HeldSince         time.Time
	ReleasedAt        *time.Time
	RefundedAt        *time.Time
	ReleasedByAdminID *string
	AdminNotes        *string
	CreatedAt         time.Time
	UpdatedAt         time.Time
}

type EscrowStatus string

const (
	EscrowStatusHeld             EscrowStatus = "HELD"
	EscrowStatusReleasedToSeller EscrowStatus = "RELEASED_TO_SELLER"
	EscrowStatusRefundedToBuyer  EscrowStatus = "REFUNDED_TO_BUYER"
	EscrowStatusDisputed         EscrowStatus = "DISPUTED"
)

// EscrowRepository interface
type EscrowRepository interface {
	SaveEscrow(escrow *Escrow) error
	GetEscrowByID(id string) (*Escrow, error)
	GetEscrowByOrderID(orderID string) (*Escrow, error)
	UpdateEscrow(escrow *Escrow) error
}

// Admin Action (Audit Trail) domain entity
type AdminAction struct {
	ID              string
	AdminUserID     string
	ActionType      AdminActionType
	SellerID        *string
	UserID          *string
	OrderID         *string
	CustomRequestID *string
	BidID           *string
	DocumentID      *string
	BeforeState     map[string]interface{}
	AfterState      map[string]interface{}
	Reason          *string
	Notes           *string
	CreatedAt       time.Time
}

type AdminActionType string

const (
	AdminActionSellerApprove   AdminActionType = "SELLER_APPROVE"
	AdminActionSellerReject    AdminActionType = "SELLER_REJECT"
	AdminActionDocumentApprove AdminActionType = "DOCUMENT_APPROVE"
	AdminActionDocumentReject  AdminActionType = "DOCUMENT_REJECT"
	AdminActionPayoutRelease   AdminActionType = "PAYOUT_RELEASE"
	AdminActionDisputeResolve  AdminActionType = "DISPUTE_RESOLVE"
	AdminActionContentEdit     AdminActionType = "CONTENT_EDIT"
	AdminActionFraudFlag       AdminActionType = "FRAUD_FLAG"
)

// AdminActionRepository interface
type AdminActionRepository interface {
	SaveAdminAction(action *AdminAction) error
	ListAdminActionsBySeller(sellerID string) ([]*AdminAction, error)
	ListAdminActionsByType(actionType AdminActionType) ([]*AdminAction, error)
	ListAllAdminActions() ([]*AdminAction, error)
}

// ============================================================================
// CATEGORY DOMAIN ENTITIES
// ============================================================================

// Category represents a product category in the hierarchical system
type Category struct {
	ID               string
	Name             string
	Slug             string
	ParentCategoryID *string // nil for top-level categories
	Level            int     // 1, 2, or 3
	IsActive         bool
	DisplayOrder     int
	Description      *string
	IconName         *string
	ImageURL         *string // Image URL for top-level categories
	CreatedAt        time.Time
	UpdatedAt        time.Time
}

// CategoryAuditLog tracks all category changes for governance
type CategoryAuditLog struct {
	ID          string
	CategoryID  string
	AdminUserID string
	Action      CategoryAuditAction
	OldValues   map[string]interface{}
	NewValues   map[string]interface{}
	Reason      *string
	CreatedAt   time.Time
}

type CategoryAuditAction string

const (
	CategoryActionCreate          CategoryAuditAction = "CREATE"
	CategoryActionUpdate          CategoryAuditAction = "UPDATE"
	CategoryActionActivate        CategoryAuditAction = "ACTIVATE"
	CategoryActionDeactivate      CategoryAuditAction = "DEACTIVATE"
	CategoryActionReorder         CategoryAuditAction = "REORDER"
	CategoryActionDeleteAttempted CategoryAuditAction = "DELETE_ATTEMPTED"
)

// CategoryHierarchyNode represents a category with its path and depth
type CategoryHierarchyNode struct {
	ID           string
	Name         string
	Slug         string
	Level        int
	IsActive     bool
	DisplayOrder int
	Description  *string
	IconName     *string
	ImageURL     *string
	CreatedAt    time.Time
	UpdatedAt    time.Time
	Path         []string                 // Array of category IDs from root to this node
	FullPath     string                   // Human-readable path: "Parent > Child > GrandChild"
	Depth        int                      // How deep in hierarchy (1-3)
	Children     []*CategoryHierarchyNode // Populated if loading full tree
}

// CategoryProductCount represents category with product statistics
type CategoryProductCount struct {
	CategoryID         string
	Name               string
	ProductCount       int
	ActiveProductCount int
}

// CategoryRepository interface defines persistence operations
type CategoryRepository interface {
	// Create operations
	SaveCategory(category *Category) error

	// Read operations
	GetCategoryByID(id string) (*Category, error)
	GetCategoryBySlug(slug string) (*Category, error)
	GetCategoryTree() ([]*CategoryHierarchyNode, error) // Full tree structure
	GetChildCategories(parentID string) ([]*Category, error)
	GetCategoriesByLevel(level int) ([]*Category, error)
	ListActiveCategories() ([]*Category, error)

	// Validation operations
	ValidateCategoryPath(parentID *string, level int) error
	CheckCategoryHasProducts(categoryID string) (bool, error)
	GetProductCountByCategory(categoryID string) (int, error)

	// Update operations
	UpdateCategory(category *Category) error
	ReorderCategories(categoryID string, newDisplayOrder int) error
	ActivateCategory(categoryID string) error
	DeactivateCategory(categoryID string) error

	// Statistics
	GetCategoryProductCounts() ([]*CategoryProductCount, error)

	// Audit logging
	SaveCategoryAuditLog(log *CategoryAuditLog) error
	GetCategoryAuditLogs(categoryID string, limit int) ([]*CategoryAuditLog, error)
}

// ============================================
// RICH TEXT CONTENT ENTITY
// ============================================

// RichTextBlock represents a block of rich text content (paragraph, heading, etc.)
type RichTextBlock struct {
	Type     string  `json:"type"`                // "paragraph", "heading", "image", "divider"
	Content  string  `json:"content"`             // HTML or plain text
	ImageURL *string `json:"image_url,omitempty"` // For image blocks
}

// VendorBiography represents a vendor's biography with rich text and images
type VendorBiography struct {
	Intro     string          `json:"intro"`     // Short introduction text (< 500 chars)
	Biography []RichTextBlock `json:"biography"` // Rich text biography with images
	UpdatedAt time.Time       `json:"updated_at"`
}

// ============================================
// CRAFTSMAN ENTITY AND INTERFACES
// ============================================

// Craftsman domain entity - represents an artisan/craftsperson
type Craftsman struct {
	ID              string
	UserID          string
	Name            string
	Bio             string
	SpecializedIn   []string // Skills/specializations
	ExperienceYears int
	Certifications  []string
	Rating          float64
	ReviewCount     int
	Portfolio       []string         // Image URLs
	Biography       *VendorBiography // Rich text biography with images
	Metadata        map[string]interface{}
	Status          CraftsmanStatus
	VerifiedAt      *time.Time
	CreatedAt       time.Time
	UpdatedAt       time.Time
}

type CraftsmanStatus string

const (
	CraftsmanStatusPending     CraftsmanStatus = "PENDING"
	CraftsmanStatusVerified    CraftsmanStatus = "VERIFIED"
	CraftsmanStatusSuspended   CraftsmanStatus = "SUSPENDED"
	CraftsmanStatusDeactivated CraftsmanStatus = "DEACTIVATED"
)

// Craftsman business rules
func (c *Craftsman) IsVerified() bool {
	return c.Status == CraftsmanStatusVerified && c.VerifiedAt != nil
}

func (c *Craftsman) CanAcceptOrders() bool {
	return c.IsVerified()
}

// CraftsmanRepository interface
type CraftsmanRepository interface {
	SaveCraftsman(craftsman *Craftsman) error
	GetCraftsmanByID(id string) (*Craftsman, error)
	GetCraftsmanByUserID(userID string) (*Craftsman, error)
	ListAllCraftsmen() ([]*Craftsman, error)
	ListCraftsmenBySpecialization(specialization string) ([]*Craftsman, error)
	UpdateCraftsman(craftsman *Craftsman) error
	DeleteCraftsman(id string) error
}

// ============================================
// COMPANY ENTITY AND INTERFACES
// ============================================

// Company domain entity - represents a business/company on the platform
type Company struct {
	ID                 string
	UserID             string
	SellerID           *string // If seller is registered
	Name               string
	RegistrationNumber string
	BusinessType       CompanyType
	Website            *string
	PhoneNumber        string
	Email              string
	Address            string
	City               string
	State              string
	ZipCode            string
	Country            string
	FoundedYear        *int
	EmployeeCount      *int
	Description        string
	LogoURL            *string
	CoverImageURL      *string
	Biography          *VendorBiography // Rich text biography with images
	Metadata           map[string]interface{}
	VerifiedAt         *time.Time
	Status             CompanyStatus
	SuspendedReason    *string
	CreatedAt          time.Time
	UpdatedAt          time.Time
}

type CompanyType string

const (
	CompanyTypeTraditional  CompanyType = "TRADITIONAL_CRAFT"
	CompanyTypeRetail       CompanyType = "RETAIL"
	CompanyTypeManufacturer CompanyType = "MANUFACTURER"
	CompanyTypeServices     CompanyType = "SERVICES"
	CompanyTypeOther        CompanyType = "OTHER"
)

type CompanyStatus string

const (
	CompanyStatusPending     CompanyStatus = "PENDING"
	CompanyStatusVerified    CompanyStatus = "VERIFIED"
	CompanyStatusSuspended   CompanyStatus = "SUSPENDED"
	CompanyStatusDeactivated CompanyStatus = "DEACTIVATED"
)

// Company business rules
func (c *Company) IsVerified() bool {
	return c.Status == CompanyStatusVerified && c.VerifiedAt != nil
}

func (c *Company) CanOperateSelling() bool {
	return c.IsVerified()
}

// CompanyRepository interface
type CompanyRepository interface {
	SaveCompany(company *Company) error
	GetCompanyByID(id string) (*Company, error)
	GetCompanyByUserID(userID string) (*Company, error)
	GetCompanyByRegistrationNumber(regNumber string) (*Company, error)
	ListAllCompanies() ([]*Company, error)
	UpdateCompany(company *Company) error
	DeleteCompany(id string) error
}

// ======================== ORDER ENTITIES ========================

// OrderItem represents a single item in an order
type OrderItem struct {
	ProductID    string
	ProductName  string
	Quantity     int
	PricePerUnit float64
	VendorID     *string
}

// ShippingStatus enum
type ShippingStatus string

const (
	ShippingStatusPending     ShippingStatus = "PENDING"
	ShippingStatusShipped     ShippingStatus = "SHIPPED"
	ShippingStatusDelivered   ShippingStatus = "DELIVERED"
	ShippingStatusUndelivered ShippingStatus = "UNDELIVERED"
)

// ShippingInfo represents shipping and delivery information
type ShippingInfo struct {
	TrackingNumber        *string
	Carrier               string // DHL, FedEx, Local Courier, etc.
	Status                ShippingStatus
	ShippedDate           time.Time
	EstimatedDeliveryDate *time.Time
	ActualDeliveryDate    *time.Time
	ShippingAddress       string
	DeliveryAttempts      *string
}

