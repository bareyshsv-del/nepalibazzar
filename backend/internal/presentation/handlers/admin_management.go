package handlers

import (
	"crypto/rand"
	"encoding/base64"
	"fmt"
	"net/http"
	"os"
	"time"

	"github.com/gin-gonic/gin"
)

// AdminManagementHandler handles admin-related operations
type AdminManagementHandler struct {
	// TODO: Add repositories once infrastructure is set up
}

// NewAdminManagementHandler creates a new admin management handler
func NewAdminManagementHandler() *AdminManagementHandler {
	return &AdminManagementHandler{}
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
	// Check if super admin already exists (TODO: implement this check)
	// For now, this is a placeholder that needs database integration

	var req CreateSuperAdminRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// TODO: Implement actual super admin creation:
	// 1. Create user in users table with ADMIN role
	// 2. Create admin_users entry with is_super_admin = true
	// 3. Hash password
	// 4. Return success with admin details

	c.JSON(http.StatusCreated, gin.H{
		"message":    "Super admin created successfully",
		"email":      req.Email,
		"full_name":  req.FullName,
		"created_at": time.Now(),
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
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// Generate unique invitation code
	invitationCode := generateInvitationCode()
	expiresAt := time.Now().Add(7 * 24 * time.Hour) // 7 days

	// TODO: Implement actual invitation (ADMIN ONLY):
	// 1. Verify current admin has admin.invite_admin permission
	// 2. Check if user already exists
	// 3. Validate role exists and is not SUPER_ADMIN (super admin is built-in)
	// 4. Check if invitation already pending for this email
	// 5. Create admin_invitations record with invited_by = currentAdminID
	// 6. Send email with registration link: /admin/register?code=<invitationCode>
	// 7. Log activity: "Admin {currentAdminID} invited {email} as {roleID}"
	// 8. Return success with invitation details

	registrationURL := fmt.Sprintf("%s/admin/register?code=%s",
		os.Getenv("ADMIN_APP_URL"), invitationCode)

	_ = currentAdminID // Use currentAdminID to track who sent invitation

	c.JSON(http.StatusCreated, gin.H{
		"message":            "Admin invitation sent successfully",
		"email":              req.Email,
		"invitation_expires": expiresAt,
		"registration_url":   registrationURL,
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
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// TODO: Implement actual invitation acceptance (NON-AUTHENTICATED):
	// 1. Validate invitation code and check expiry
	// 2. Verify status is PENDING
	// 3. Verify email matches invitation
	// 4. Hash password using bcrypt
	// 5. Create user with hashed password
	// 6. Create admin_users entry with correct role from invitation
	// 7. Update invitation status to ACCEPTED
	// 8. Log activity: "Admin {email} registered with role from invitation"
	// 9. Return session token

	c.JSON(http.StatusCreated, gin.H{
		"message":       "Admin registration completed successfully",
		"admin_user_id": "generated-uuid",
		"session_token": "generated-token",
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
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// TODO: Implement actual login:
	// 1. Get user by email
	// 2. Verify password hash (using bcrypt)
	// 3. Check if user is admin and status is ACTIVE
	// 4. Generate session token (JWT or random)
	// 5. Create admin_sessions record
	// 6. Log admin login in activity log
	// 7. Update last_login_at

	sessionToken := generateSessionToken()
	expiresAt := time.Now().Add(24 * time.Hour)

	c.JSON(http.StatusOK, AdminLoginResponse{
		SessionToken: sessionToken,
		AdminUserID:  "admin-user-id",
		UserID:       "user-id",
		Email:        req.Email,
		FullName:     "Admin Full Name",
		Role:         "ROLE_NAME",
		Permissions:  []string{},
		IsSuperAdmin: false,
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
	// TODO: Implement:
	// 1. Verify permission
	// 2. Query admin_users with related user and role data
	// 3. Return list with pagination

	c.JSON(http.StatusOK, gin.H{
		"admins": []map[string]interface{}{},
		"total":  0,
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

	// TODO: Implement:
	// 1. Verify permission
	// 2. Cannot change super admin role
	// 3. Update admin_users role_id
	// 4. Log activity
	// 5. Return success

	c.JSON(http.StatusOK, gin.H{
		"message":  "Admin role updated successfully",
		"admin_id": adminID,
		"new_role": req.RoleID,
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

	// TODO: Implement:
	// 1. Verify permission
	// 2. Cannot deactivate super admin
	// 3. Set status to DEACTIVATED
	// 4. Invalidate all sessions for this admin
	// 5. Log activity
	// 6. Return success

	c.JSON(http.StatusOK, gin.H{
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
