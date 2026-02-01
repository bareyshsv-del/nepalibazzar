package domain

import (
	"time"
)

// AdminRole domain entity
type AdminRole struct {
	ID           string
	Name         string
	Description  string
	Permissions  []string
	IsSystemRole bool
	IsActive     bool
	CreatedAt    time.Time
	UpdatedAt    time.Time
}

type AdminPermission string

const (
	// Admin Management
	PermAdminManageAdmins   AdminPermission = "admin.manage_admins"
	PermAdminManageRoles    AdminPermission = "admin.manage_roles"
	PermAdminViewAuditLogs  AdminPermission = "admin.view_audit_logs"
	PermAdminSystemSettings AdminPermission = "admin.system_settings"

	// Seller Management
	PermSellerView             AdminPermission = "seller.view"
	PermSellerManageOnboarding AdminPermission = "seller.manage_onboarding"
	PermSellerVerifyDocuments  AdminPermission = "seller.verify_documents"
	PermSellerSuspend          AdminPermission = "seller.suspend"
	PermSellerManagePayout     AdminPermission = "seller.view_payouts"

	// Order Management
	PermOrderView           AdminPermission = "order.view"
	PermOrderManageDisputes AdminPermission = "order.manage_disputes"
	PermOrderManageEscrow   AdminPermission = "order.manage_escrow"
	PermOrderReleaseFunds   AdminPermission = "order.release_funds"
	PermOrderCancel         AdminPermission = "order.cancel"

	// Customer Support
	PermCustomerView   AdminPermission = "customer.view"
	PermDisputeView    AdminPermission = "dispute.view"
	PermDisputeRespond AdminPermission = "dispute.respond"
)

// AdminUser domain entity
type AdminUser struct {
	ID               string
	UserID           string
	User             *User
	RoleID           string
	Role             *AdminRole
	IsSuperAdmin     bool
	IsActive         bool
	InvitedByAdminID *string
	InvitedAt        *time.Time
	Status           AdminUserStatus
	LastLoginAt      *time.Time
	// Google Auth fields
	GoogleID    *string // Google OAuth2 ID
	GoogleEmail *string // Google email
	GoogleAuth  bool    // True if using Google Auth
	CreatedAt   time.Time
	UpdatedAt   time.Time
}

type AdminUserStatus string

const (
	AdminUserStatusPendingRegistration AdminUserStatus = "PENDING_REGISTRATION"
	AdminUserStatusActive              AdminUserStatus = "ACTIVE"
	AdminUserStatusSuspended           AdminUserStatus = "SUSPENDED"
	AdminUserStatusDeactivated         AdminUserStatus = "DEACTIVATED"
)

// AdminInvitation domain entity
type AdminInvitation struct {
	ID                    string
	Email                 string
	RoleID                string
	Role                  *AdminRole
	InvitationCode        string
	InvitedByAdminID      string
	InvitedByAdmin        *AdminUser
	Status                AdminInvitationStatus
	ExpiresAt             time.Time
	AcceptedAt            *time.Time
	AcceptedByAdminUserID *string
	AcceptedByAdminUser   *AdminUser
	CreatedAt             time.Time
	UpdatedAt             time.Time
}

type AdminInvitationStatus string

const (
	AdminInvitationStatusPending   AdminInvitationStatus = "PENDING"
	AdminInvitationStatusAccepted  AdminInvitationStatus = "ACCEPTED"
	AdminInvitationStatusExpired   AdminInvitationStatus = "EXPIRED"
	AdminInvitationStatusCancelled AdminInvitationStatus = "CANCELLED"
)

// AdminSession domain entity
type AdminSession struct {
	ID           string
	AdminUserID  string
	AdminUser    *AdminUser
	SessionToken string
	IPAddress    string
	UserAgent    string
	IsActive     bool
	LastActivity time.Time
	CreatedAt    time.Time
	ExpiresAt    time.Time
}

// GoogleAuthToken stores Google OAuth2 token information
type GoogleAuthToken struct {
	ID           string
	AdminUserID  string
	AdminUser    *AdminUser
	AccessToken  string    // Encrypted in database
	RefreshToken string    // Encrypted in database
	TokenType    string    // "Bearer"
	ExpiresIn    int64     // Seconds
	ExpiresAt    time.Time // When the token expires
	Scope        string    // OAuth scopes
	CreatedAt    time.Time
	UpdatedAt    time.Time
}

// AdminActivityLog domain entity
type AdminActivityLog struct {
	ID           string
	AdminUserID  string
	AdminUser    *AdminUser
	ActivityType AdminActivityType
	ResourceType string
	ResourceID   *string
	Description  string
	Details      map[string]interface{}
	IPAddress    string
	Status       AdminActivityLogStatus
	CreatedAt    time.Time
}

type AdminActivityType string

const (
	ActivityAdminCreated     AdminActivityType = "ADMIN_CREATED"
	ActivityAdminUpdated     AdminActivityType = "ADMIN_UPDATED"
	ActivityAdminDeactivated AdminActivityType = "ADMIN_DEACTIVATED"
	ActivityRoleCreated      AdminActivityType = "ROLE_CREATED"
	ActivityRoleUpdated      AdminActivityType = "ROLE_UPDATED"
	ActivitySellerVerified   AdminActivityType = "SELLER_VERIFIED"
	ActivitySellerSuspended  AdminActivityType = "SELLER_SUSPENDED"
	ActivityOrderCancelled   AdminActivityType = "ORDER_CANCELLED"
	ActivityDisputeResolved  AdminActivityType = "DISPUTE_RESOLVED"
	ActivityPayoutReleased   AdminActivityType = "PAYOUT_RELEASED"
	ActivityAdminLogin       AdminActivityType = "ADMIN_LOGIN"
	ActivityAdminLogout      AdminActivityType = "ADMIN_LOGOUT"
	ActivityPermissionDenied AdminActivityType = "PERMISSION_DENIED"
)

type AdminActivityLogStatus string

const (
	ActivityStatusSuccess AdminActivityLogStatus = "SUCCESS"
	ActivityStatusFailure AdminActivityLogStatus = "FAILURE"
	ActivityStatusWarning AdminActivityLogStatus = "WARNING"
)

// Repositories

type AdminRoleRepository interface {
	SaveAdminRole(role *AdminRole) error
	GetAdminRoleByID(id string) (*AdminRole, error)
	GetAdminRoleByName(name string) (*AdminRole, error)
	ListAdminRoles() ([]*AdminRole, error)
	UpdateAdminRole(role *AdminRole) error
}

type AdminUserRepository interface {
	SaveAdminUser(admin *AdminUser) error
	GetAdminUserByID(id string) (*AdminUser, error)
	GetAdminUserByUserID(userID string) (*AdminUser, error)
	ListAdminUsers() ([]*AdminUser, error)
	UpdateAdminUser(admin *AdminUser) error
	GetSuperAdmin() (*AdminUser, error)
}

type AdminInvitationRepository interface {
	SaveAdminInvitation(invitation *AdminInvitation) error
	GetAdminInvitationByID(id string) (*AdminInvitation, error)
	GetAdminInvitationByCode(code string) (*AdminInvitation, error)
	GetAdminInvitationByEmail(email string) (*AdminInvitation, error)
	ListPendingAdminInvitations() ([]*AdminInvitation, error)
	UpdateAdminInvitation(invitation *AdminInvitation) error
	ListAdminInvitationsByInviter(inviterID string) ([]*AdminInvitation, error)
}

type AdminSessionRepository interface {
	SaveAdminSession(session *AdminSession) error
	GetAdminSessionByToken(token string) (*AdminSession, error)
	GetAdminSessionByID(id string) (*AdminSession, error)
	ListActiveSessionsByAdminID(adminID string) ([]*AdminSession, error)
	UpdateAdminSession(session *AdminSession) error
	InvalidateAdminSession(sessionID string) error
	InvalidateAllAdminSessions(adminID string) error
}

type AdminActivityLogRepository interface {
	SaveAdminActivityLog(log *AdminActivityLog) error
	ListAdminActivityLogs(adminID string, limit int, offset int) ([]*AdminActivityLog, error)
	ListActivityLogsByType(activityType AdminActivityType, limit int, offset int) ([]*AdminActivityLog, error)
	ListAllActivityLogs(limit int, offset int) ([]*AdminActivityLog, error)
}
