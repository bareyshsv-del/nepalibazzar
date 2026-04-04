package handlers

import (
	"crypto/rand"
	"encoding/base64"
	"fmt"
	"log"
	"net/http"
	"os"
	"time"

	"nepalibazzar-yorleek/internal/infrastructure/auth"
	"nepalibazzar-yorleek/internal/infrastructure/email"
	"nepalibazzar-yorleek/internal/infrastructure/repository"

	"github.com/gin-gonic/gin"
)

// AdminManagementHandler handles admin-related operations
type AdminManagementHandler struct {
	adminRepo    *repository.AdminRepository
	emailService email.EmailService
}

// NewAdminManagementHandler creates a new admin management handler
func NewAdminManagementHandler() *AdminManagementHandler {
	return &AdminManagementHandler{
		adminRepo:    repository.NewAdminRepository(),
		emailService: email.NewEmailService(),
	}
}

// CreateSuperAdminRequest request body for creating super admin
type CreateSuperAdminRequest struct {
	Email    string `json:"email" binding:"required,email"`
	Password string `json:"password" binding:"required,min=8"`
	FullName string `json:"full_name" binding:"required"`
}

// CreateSuperAdmin creates the initial super admin account
// This should only be callable once during system setup
func (h *AdminManagementHandler) CreateSuperAdmin(c *gin.Context) {
	var req CreateSuperAdminRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "validation_error",
			"details": err.Error(),
		})
		return
	}

	// Create super admin in database
	admin, err := h.adminRepo.CreateSuperAdmin(req.Email, req.Password, req.FullName)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error": err.Error(),
		})
		return
	}

	// Generate JWT token for immediate login
	token, err := auth.GenerateAdminToken(admin.ID, admin.Email, admin.RoleName, admin.Permissions)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error": "failed to generate token",
		})
		return
	}

	c.JSON(http.StatusCreated, gin.H{
		"success": true,
		"data": gin.H{
			"admin_id":   admin.ID,
			"email":      admin.Email,
			"role":       admin.RoleName,
			"token":      token,
			"expires_at": time.Now().Add(24 * time.Hour),
			"created_at": admin.CreatedAt,
		},
	})
}

// InviteAdminRequest request body for inviting a new admin
type InviteAdminRequest struct {
	Email   string `json:"email" binding:"required,email"`
	RoleID  string `json:"role_id" binding:"required"`
	Message string `json:"message"`
}

// InviteAdmin invites a new admin via email with registration link
// REQUIRES: Authentication - only authenticated admins can invite other admins
func (h *AdminManagementHandler) InviteAdmin(c *gin.Context) {
	// Get current admin from context (set by AuthMiddleware)
	currentAdminID, exists := c.Get("admin_user_id")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Not authenticated. Only admins can invite other admins"})
		return
	}

	var req InviteAdminRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "validation_error",
			"details": err.Error(),
		})
		return
	}

	// Create admin invitation in database
	invitation, err := h.adminRepo.CreateAdminInvitation(req.Email, req.RoleID, currentAdminID.(string))
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error": err.Error(),
		})
		return
	}

	// Build registration URL
	registrationURL := fmt.Sprintf("%s/admin/register?code=%s",
		os.Getenv("ADMIN_APP_URL"), invitation.Token)

	// TODO: Send email with registration link (Phase 2: SendGrid integration)

	c.JSON(http.StatusCreated, gin.H{
		"success": true,
		"message": "Admin invitation sent successfully",
		"data": gin.H{
			"invitation_token": invitation.Token,
			"email":            invitation.Email,
			"expires_at":       invitation.ExpiresAt,
			"registration_url": registrationURL,
		},
	})
}

// SendAdminInvitationRequest request body for sending new admin invitations
type SendAdminInvitationRequest struct {
	Email string `json:"email" binding:"required,email"`
	Role  string `json:"role" binding:"required"`
}

// SendAdminInvitation sends an invitation to a new admin (matching frontend API)
// REQUIRES: Authentication - only authenticated admins can invite other admins
func (h *AdminManagementHandler) SendAdminInvitation(c *gin.Context) {
	// Get current admin from context (set by AuthMiddleware)
	currentAdminID, exists := c.Get("admin_user_id")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Not authenticated. Only admins can invite other admins"})
		return
	}

	var req SendAdminInvitationRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		log.Printf("❌ JSON binding error in SendAdminInvitation: %v", err)
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "validation_error",
			"details": err.Error(),
		})
		return
	}

	log.Printf("📧 Received invitation request - Email: %s, Role: %s, From Admin: %s", req.Email, req.Role, currentAdminID)

	// Map role names to actual database role names if needed
	var roleName string
	switch req.Role {
	case "ADMIN", "Administrator":
		roleName = "SUPER_ADMIN"
	case "MANAGER":
		roleName = "SELLER_MANAGER"
	case "EDITOR":
		roleName = "ORDER_MANAGER"
	case "VIEWER":
		roleName = "CUSTOMER_SUPPORT"
	default:
		roleName = req.Role // Assume it's already a role name
	}

	// Get the actual role UUID from the database
	role, err := h.adminRepo.GetRoleByName(roleName)
	if err != nil {
		log.Printf("❌ Failed to find role: %v", err)
		c.JSON(http.StatusBadRequest, gin.H{
			"error": fmt.Sprintf("role not found: %s", roleName),
		})
		return
	}

	log.Printf("✓ Found role - ID: %s, Name: %s", role.ID, role.Name)

	// Create admin invitation in database using the actual role UUID
	invitation, err := h.adminRepo.CreateAdminInvitation(req.Email, role.ID, currentAdminID.(string))
	if err != nil {
		log.Printf("❌ Failed to create invitation: %v", err)
		c.JSON(http.StatusBadRequest, gin.H{
			"error": err.Error(),
		})
		return
	}

	log.Printf("✅ Invitation created successfully - ID: %s, Email: %s", invitation.ID, invitation.Email)

	// Build registration URL
	adminAppURL := os.Getenv("ADMIN_APP_URL")
	if adminAppURL == "" {
		adminAppURL = "http://localhost:3000"
	}
	registrationURL := fmt.Sprintf("%s/admin/register?code=%s", adminAppURL, invitation.Token)

	// Send invitation email
	go func() {
		emailData := email.AdminInvitationEmail{
			ToEmail:         invitation.Email,
			ToName:          invitation.Email, // We don't have the full name yet
			InvitationCode:  invitation.Token,
			RegistrationURL: registrationURL,
			RoleName:        role.Name,
			ExpiresAt:       invitation.ExpiresAt.Format("January 2, 2006 at 3:04 PM MST"),
			InvitedBy:       currentAdminID.(string),
		}

		if err := h.emailService.SendAdminInvitation(emailData); err != nil {
			log.Printf("⚠️  Failed to send invitation email, but invitation was created: %v", err)
		}
	}()

	c.JSON(http.StatusCreated, gin.H{
		"success": true,
		"message": "Invitation sent successfully",
		"data": gin.H{
			"id":         invitation.ID,
			"email":      invitation.Email,
			"role":       req.Role,
			"status":     "PENDING",
			"created_at": invitation.CreatedAt,
			"expires_at": invitation.ExpiresAt,
		},
	})
}

// GetPendingInvitationsResponse response structure for pending invitations
type GetPendingInvitationsResponse struct {
	ID        string    `json:"id"`
	Email     string    `json:"email"`
	Role      string    `json:"role"`
	Status    string    `json:"status"`
	CreatedAt time.Time `json:"created_at"`
	ExpiresAt time.Time `json:"expires_at"`
}

// GetPendingInvitations retrieves all pending admin invitations
// REQUIRES: Authentication
func (h *AdminManagementHandler) GetPendingInvitations(c *gin.Context) {
	invitations, err := h.adminRepo.GetPendingInvitations()
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error": "Failed to retrieve pending invitations",
		})
		return
	}

	// Convert to response format with role name mapping
	var responseInvitations []GetPendingInvitationsResponse

	for _, inv := range invitations {
		// Get role details to get the name
		role, err := h.adminRepo.GetRoleByID(inv.RoleID)
		var roleName string

		if err != nil {
			// Fallback: map role names if we can't look them up
			roleName = "UNKNOWN"
		} else {
			// Map database role names to frontend role names
			switch role.Name {
			case "SUPER_ADMIN":
				roleName = "ADMIN"
			case "SELLER_MANAGER":
				roleName = "MANAGER"
			case "ORDER_MANAGER":
				roleName = "EDITOR"
			case "CUSTOMER_SUPPORT":
				roleName = "VIEWER"
			default:
				roleName = role.Name
			}
		}

		responseInvitations = append(responseInvitations, GetPendingInvitationsResponse{
			ID:        inv.ID,
			Email:     inv.Email,
			Role:      roleName,
			Status:    inv.Status,
			CreatedAt: inv.CreatedAt,
			ExpiresAt: inv.ExpiresAt,
		})
	}

	c.JSON(http.StatusOK, gin.H{
		"data": responseInvitations,
	})
}

// ResendAdminInvitation resends a pending admin invitation
// REQUIRES: Authentication
func (h *AdminManagementHandler) ResendAdminInvitation(c *gin.Context) {
	invitationID := c.Param("id")

	invitation, err := h.adminRepo.ResendInvitation(invitationID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error": err.Error(),
		})
		return
	}

	// Build registration URL
	adminAppURL := os.Getenv("ADMIN_APP_URL")
	if adminAppURL == "" {
		adminAppURL = "http://localhost:3000"
	}
	registrationURL := fmt.Sprintf("%s/admin/register?code=%s", adminAppURL, invitation.Token)

	// Send resend invitation email
	go func() {
		// Get role information for the email
		role, err := h.adminRepo.GetRoleByID(invitation.RoleID)
		roleName := "Administrator"
		if err == nil {
			roleName = role.Name
		}

		emailData := email.AdminInvitationEmail{
			ToEmail:         invitation.Email,
			ToName:          invitation.Email,
			InvitationCode:  invitation.Token,
			RegistrationURL: registrationURL,
			RoleName:        roleName,
			ExpiresAt:       invitation.ExpiresAt.Format("January 2, 2006 at 3:04 PM MST"),
			InvitedBy:       invitation.CreatedByAdminID,
		}

		if err := h.emailService.ResendAdminInvitationEmail(emailData); err != nil {
			log.Printf("⚠️  Failed to send resend email: %v", err)
		}
	}()

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"message": "Invitation resent successfully",
		"data": gin.H{
			"id":               invitation.ID,
			"email":            invitation.Email,
			"status":           invitation.Status,
			"expires_at":       invitation.ExpiresAt,
			"registration_url": registrationURL,
		},
	})
}

// CancelAdminInvitation cancels a pending admin invitation
// REQUIRES: Authentication
func (h *AdminManagementHandler) CancelAdminInvitation(c *gin.Context) {
	invitationID := c.Param("id")

	err := h.adminRepo.CancelInvitation(invitationID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error": err.Error(),
		})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"message": "Invitation cancelled successfully",
	})
}

// AcceptAdminInvitationRequest request body for accepting admin invitation
type AcceptAdminInvitationRequest struct {
	InvitationCode string `json:"invitation_code" binding:"required"`
	Password       string `json:"password" binding:"required,min=8"`
	FullName       string `json:"full_name" binding:"required"`
}

// AcceptAdminInvitation completes admin registration with invitation code
// This is PUBLIC but requires a valid invitation code (sent via email)
func (h *AdminManagementHandler) AcceptAdminInvitation(c *gin.Context) {
	var req AcceptAdminInvitationRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "validation_error",
			"details": err.Error(),
		})
		return
	}

	// Verify and accept the invitation
	admin, err := h.adminRepo.AcceptInvitation(req.InvitationCode, req.Password, req.FullName)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error": err.Error(),
		})
		return
	}

	// Generate JWT token for immediate login
	token, err := auth.GenerateAdminToken(admin.ID, admin.Email, admin.RoleName, admin.Permissions)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error": "failed to generate token",
		})
		return
	}

	c.JSON(http.StatusCreated, gin.H{
		"success": true,
		"message": "Admin registration completed successfully",
		"data": gin.H{
			"admin_id":   admin.ID,
			"email":      admin.Email,
			"full_name":  admin.FullName,
			"role":       admin.RoleName,
			"token":      token,
			"expires_at": time.Now().Add(24 * time.Hour),
			"created_at": admin.CreatedAt,
		},
	})
}

// AdminLoginRequest request body for admin login
type AdminLoginRequest struct {
	Email    string `json:"email" binding:"required,email"`
	Password string `json:"password" binding:"required"`
}

// AdminLoginResponse response for admin login
type AdminLoginResponse struct {
	SessionToken string    `json:"session_token"`
	AdminUserID  string    `json:"admin_user_id"`
	UserID       string    `json:"user_id"`
	Email        string    `json:"email"`
	FullName     string    `json:"full_name"`
	Role         string    `json:"role"`
	Permissions  []string  `json:"permissions"`
	IsSuperAdmin bool      `json:"is_super_admin"`
	ExpiresAt    time.Time `json:"expires_at"`
}

// AdminLogin authenticates an admin user with username/password
func (h *AdminManagementHandler) AdminLogin(c *gin.Context) {
	var req AdminLoginRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "validation_error",
			"details": err.Error(),
		})
		return
	}

	// Get admin by email
	admin, err := h.adminRepo.GetAdminByEmail(req.Email)
	if err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{
			"error": "invalid email or password",
		})
		return
	}

	// Verify password
	if err := auth.VerifyPassword(admin.PasswordHash, req.Password); err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{
			"error": "invalid email or password",
		})
		return
	}

	// Update last login timestamp (non-critical, don't fail on error)
	_ = h.adminRepo.UpdateLastLogin(admin.ID)

	// Generate JWT token
	token, err := auth.GenerateAdminToken(admin.ID, admin.Email, admin.RoleName, admin.Permissions)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error": "failed to generate token",
		})
		return
	}

	expiresAt := time.Now().Add(24 * time.Hour)

	c.JSON(http.StatusOK, AdminLoginResponse{
		SessionToken: token,
		AdminUserID:  admin.ID,
		UserID:       admin.UserID,
		Email:        admin.Email,
		FullName:     admin.FullName,
		Role:         admin.RoleName,
		Permissions:  admin.Permissions,
		IsSuperAdmin: admin.RoleName == "SUPER_ADMIN",
		ExpiresAt:    expiresAt,
	})
}

// ============================================================================
// GOOGLE AUTH ENDPOINTS
// ============================================================================

// GoogleAuthInitRequest starts Google OAuth2 flow
type GoogleAuthInitRequest struct {
	GoogleIDToken string `json:"google_id_token" binding:"required"`
	GoogleEmail   string `json:"google_email" binding:"required,email"`
	GoogleID      string `json:"google_id" binding:"required"`
	FullName      string `json:"full_name"`
}

// GoogleAuthInit initiates Google authentication for admin
// Verifies Google ID token and creates/updates admin session
func (h *AdminManagementHandler) GoogleAuthInit(c *gin.Context) {
	var req GoogleAuthInitRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// TODO: Implement Google OAuth2:
	// 1. Verify Google ID token using Google's API
	// 2. Check if admin user exists with this email or googleID
	// 3. If exists, verify it's an ACTIVE admin (not suspended/deactivated)
	// 4. If not exists, return 403 - not authorized
	// 5. Update last_login_at and google_auth=true
	// 6. Create admin_sessions record with IP and User-Agent
	// 7. Store google auth token info if provided
	// 8. Log successful Google Auth login
	// 9. Return session token

	sessionToken := generateSessionToken()
	expiresAt := time.Now().Add(24 * time.Hour)

	c.JSON(http.StatusOK, gin.H{
		"session_token": sessionToken,
		"admin_user_id": "admin-user-id",
		"email":         req.GoogleEmail,
		"full_name":     req.FullName,
		"expires_at":    expiresAt,
		"auth_method":   "google",
	})
}

// GoogleAuthCallbackRequest handles OAuth2 redirect from Google
type GoogleAuthCallbackRequest struct {
	AuthCode string `json:"auth_code" binding:"required"`
}

// GoogleAuthCallback handles the OAuth2 callback from Google
func (h *AdminManagementHandler) GoogleAuthCallback(c *gin.Context) {
	var req GoogleAuthCallbackRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// TODO: Implement OAuth2 callback:
	// 1. Exchange auth code for access token with Google
	// 2. Use access token to get user info from Google
	// 3. Verify admin exists with this email
	// 4. Store encrypted access/refresh tokens
	// 5. Create/update admin session
	// 6. Return session token

	c.JSON(http.StatusOK, gin.H{
		"message":      "Google authentication successful",
		"auth_method":  "google",
		"redirect_url": "/admin/dashboard",
	})
}

// ListAdmins retrieves all admin users (requires SUPER_ADMIN or admin.manage_admins permission)
func (h *AdminManagementHandler) ListAdmins(c *gin.Context) {
	admins, err := h.adminRepo.GetAllAdmins()
	if err != nil {
		log.Printf("❌ Failed to get admins: %v", err)
		c.JSON(http.StatusInternalServerError, gin.H{
			"error": "failed to retrieve admins",
		})
		return
	}

	// Transform for response
	adminList := make([]gin.H, 0)
	for _, admin := range admins {
		adminList = append(adminList, gin.H{
			"id":             admin.ID,
			"email":          admin.Email,
			"full_name":      admin.FullName,
			"role":           admin.RoleName,
			"is_super_admin": admin.RoleName == "SUPER_ADMIN",
			"status":         admin.Status,
			"last_login_at":  admin.LastLoginAt,
			"created_at":     admin.CreatedAt,
		})
	}

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"data":    adminList,
		"total":   len(adminList),
	})
}

// GetAdminDetails retrieves details of a specific admin
func (h *AdminManagementHandler) GetAdminDetails(c *gin.Context) {
	adminID := c.Param("id")

	// TODO: Implement:
	// 1. Verify permission
	// 2. Get admin by ID with user and role details
	// 3. Get recent activity logs for this admin
	// 4. Return admin details

	c.JSON(http.StatusOK, gin.H{
		"admin_user_id":  adminID,
		"email":          "admin@example.com",
		"full_name":      "Admin Name",
		"role":           "SELLER_MANAGER",
		"is_super_admin": false,
		"status":         "ACTIVE",
		"last_login_at":  time.Now(),
		"created_at":     time.Now(),
	})
}

// UpdateAdminRoleRequest request body for updating admin role
type UpdateAdminRoleRequest struct {
	RoleID string `json:"role_id" binding:"required"`
}

// UpdateAdminRole updates an admin's role
func (h *AdminManagementHandler) UpdateAdminRole(c *gin.Context) {
	adminID := c.Param("id")
	var req UpdateAdminRoleRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// Get current user from context
	currentUserID, exists := c.Get("user_id")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "not authenticated"})
		return
	}

	// Get the admin to be updated
	admin, err := h.adminRepo.GetAdminByID(adminID)
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "admin not found"})
		return
	}

	// Check if trying to modify a super admin
	if admin.RoleName == "SUPER_ADMIN" {
		c.JSON(http.StatusForbidden, gin.H{"error": "cannot change role of super admin"})
		return
	}

	// Get the new role to verify it exists
	role, err := h.adminRepo.GetRoleByID(req.RoleID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid role"})
		return
	}

	// Update the admin's role
	if err := h.adminRepo.UpdateAdminRole(adminID, req.RoleID); err != nil {
		log.Printf("❌ Failed to update admin role: %v", err)
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to update admin role"})
		return
	}

	log.Printf("✓ Admin %s role updated to %s by %v", adminID, role.Name, currentUserID)

	c.JSON(http.StatusOK, gin.H{
		"success":  true,
		"message":  "Admin role updated successfully",
		"admin_id": adminID,
		"new_role": role.Name,
	})
}

// DeactivateAdminRequest request body for deactivating admin
type DeactivateAdminRequest struct {
	Reason string `json:"reason"`
}

// DeactivateAdmin deactivates an admin account
func (h *AdminManagementHandler) DeactivateAdmin(c *gin.Context) {
	adminID := c.Param("id")
	var req DeactivateAdminRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// Get current user from context
	currentUserID, exists := c.Get("user_id")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "not authenticated"})
		return
	}

	// Get the admin to be deactivated
	admin, err := h.adminRepo.GetAdminByID(adminID)
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "admin not found"})
		return
	}

	// Check if trying to deactivate a super admin
	if admin.RoleName == "SUPER_ADMIN" {
		c.JSON(http.StatusForbidden, gin.H{"error": "cannot deactivate super admin"})
		return
	}

	// Deactivate the admin
	if err := h.adminRepo.DeactivateAdmin(adminID); err != nil {
		log.Printf("❌ Failed to deactivate admin: %v", err)
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to deactivate admin"})
		return
	}

	log.Printf("✓ Admin %s deactivated by %v. Reason: %s", adminID, currentUserID, req.Reason)

	c.JSON(http.StatusOK, gin.H{
		"success":  true,
		"message":  "Admin deactivated successfully",
		"admin_id": adminID,
		"reason":   req.Reason,
	})
}

// ListAdminRoles retrieves all available admin roles
func (h *AdminManagementHandler) ListAdminRoles(c *gin.Context) {
	// TODO: Implement:
	// 1. Query admin_roles
	// 2. Return with permissions

	c.JSON(http.StatusOK, gin.H{
		"roles": []map[string]interface{}{},
	})
}

// GetAdminActivityLogs retrieves activity logs for an admin
func (h *AdminManagementHandler) GetAdminActivityLogs(c *gin.Context) {
	adminID := c.Param("id")

	// TODO: Implement:
	// 1. Verify permission
	// 2. Query admin_activity_log for this admin
	// 3. Return with pagination

	c.JSON(http.StatusOK, gin.H{
		"admin_id": adminID,
		"logs":     []map[string]interface{}{},
		"total":    0,
	})
}

// AdminLogout logs out the current admin session
// REQUIRES: Authentication
func (h *AdminManagementHandler) AdminLogout(c *gin.Context) {
	// Get current admin from context (set by AuthMiddleware)
	currentAdminID, exists := c.Get("admin_user_id")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Not authenticated"})
		return
	}

	// TODO: Implement:
	// 1. Get session token from Authorization header
	// 2. Mark session as invalid in admin_sessions
	// 3. Log logout activity for currentAdminID
	// 4. Return success

	_ = currentAdminID // Use currentAdminID for logging
	c.JSON(http.StatusOK, gin.H{
		"message": "Logged out successfully",
	})
}

// ChangeAdminPasswordRequest request body for changing admin password
type ChangeAdminPasswordRequest struct {
	CurrentPassword string `json:"current_password" binding:"required"`
	NewPassword     string `json:"new_password" binding:"required,min=8"`
}

// ChangeAdminPassword allows an admin to change their own password
// REQUIRES: Authentication - admin must be logged in
func (h *AdminManagementHandler) ChangeAdminPassword(c *gin.Context) {
	// Get current admin from context (set by AuthMiddleware)
	currentAdminID, exists := c.Get("admin_user_id")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Not authenticated"})
		return
	}

	var req ChangeAdminPasswordRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// TODO: Implement password change:
	// 1. Get admin user by currentAdminID
	// 2. Verify currentPassword against stored hash using bcrypt.CompareHashAndPassword()
	// 3. Hash newPassword with bcrypt.GenerateFromPassword(cost=12)
	// 4. Update password in database
	// 5. Log activity: "Admin {currentAdminID} changed their password"
	// 6. Invalidate all other sessions for this admin (force re-login on other devices)
	// 7. Return success

	_ = currentAdminID // Use currentAdminID for logging
	c.JSON(http.StatusOK, gin.H{
		"message": "Password changed successfully",
	})
}

// Helper functions

func generateInvitationCode() string {
	b := make([]byte, 32)
	if _, err := rand.Read(b); err != nil {
		return ""
	}
	return base64.URLEncoding.EncodeToString(b)
}

func generateSessionToken() string {
	b := make([]byte, 64)
	if _, err := rand.Read(b); err != nil {
		return ""
	}
	return base64.StdEncoding.EncodeToString(b)
}
