package repository

import (
	"crypto/rand"
	"database/sql"
	"encoding/json"
	"fmt"
	"log"
	"time"

	"nepalibazzar-yorleek/internal/infrastructure/auth"
	"nepalibazzar-yorleek/internal/infrastructure/database"

	"github.com/google/uuid"
)

// AdminUser represents an admin user in the system
type AdminUser struct {
	ID               string     `db:"id"`
	UserID           string     `db:"user_id"`
	Email            string     `db:"email"`
	FullName         string     `db:"full_name"`
	PasswordHash     string     `db:"password_hash"`
	RoleID           string     `db:"role_id"`
	RoleName         string     `db:"role_name"`
	Status           string     `db:"status"` // ACTIVE, INVITED, SUSPENDED, DEACTIVATED
	FirebaseUID      string     `db:"firebase_uid"`
	GoogleID         string     `db:"google_id"`
	GoogleEmail      string     `db:"google_email"`
	LastLoginAt      *time.Time `db:"last_login_at"`
	CreatedAt        time.Time  `db:"created_at"`
	UpdatedAt        time.Time  `db:"updated_at"`
	CreatedByAdminID *string    `db:"created_by_admin_id"`
	Permissions      []string   `db:"-"` // Loaded from admin_roles
}

// AdminInvitation represents a pending admin invitation
type AdminInvitation struct {
	ID               string    `db:"id"`
	Email            string    `db:"email"`
	RoleID           string    `db:"role_id"`
	Status           string    `db:"status"` // PENDING, ACCEPTED, EXPIRED, CANCELLED
	Token            string    `db:"token"`
	ExpiresAt        time.Time `db:"expires_at"`
	CreatedAt        time.Time `db:"created_at"`
	CreatedByAdminID string    `db:"created_by_admin_id"`
}

// AdminRole represents a role with permissions
type AdminRole struct {
	ID          string    `db:"id"`
	Name        string    `db:"name"` // SUPER_ADMIN, ADMIN, CHECKER
	Description string    `db:"description"`
	Permissions []string  `db:"permissions"` // JSON array in DB
	IsEditable  bool      `db:"is_editable"`
	CreatedAt   time.Time `db:"created_at"`
}

// AdminRepository handles database operations for admin users
type AdminRepository struct {
	db *sql.DB
}

// NewAdminRepository creates a new admin repository
func NewAdminRepository() *AdminRepository {
	return &AdminRepository{
		db: database.DB,
	}
}

// CreateSuperAdmin creates the initial super admin (only call once)
func (r *AdminRepository) CreateSuperAdmin(email, passwordPlain, fullName string) (*AdminUser, error) {
	// Check if any super admin already exists
	var count int
	err := r.db.QueryRow(`
		SELECT COUNT(*) FROM admin_users
		WHERE role_id = (SELECT id FROM admin_roles WHERE name = 'SUPER_ADMIN')
	`).Scan(&count)

	if err != nil && err != sql.ErrNoRows {
		return nil, err
	}

	if count > 0 {
		return nil, fmt.Errorf("super admin already exists")
	}

	// Get SUPER_ADMIN role
	role, err := r.GetRoleByName("SUPER_ADMIN")
	if err != nil {
		return nil, fmt.Errorf("SUPER_ADMIN role not found: %w", err)
	}

	// Hash password
	passwordHash, err := auth.HashPassword(passwordPlain)
	if err != nil {
		return nil, fmt.Errorf("failed to hash password: %w", err)
	}

	// Start transaction
	tx, err := r.db.Begin()
	if err != nil {
		return nil, fmt.Errorf("failed to start transaction: %w", err)
	}
	defer tx.Rollback()

	// Create user in users table
	userID := uuid.New().String()
	_, err = tx.Exec(`
		INSERT INTO users (id, email, password_hash, role, status, created_at, updated_at)
		VALUES ($1, $2, $3, 'ADMIN', 'ACTIVE', $4, $5)
	`, userID, email, passwordHash, time.Now(), time.Now())
	if err != nil {
		return nil, fmt.Errorf("failed to create user: %w", err)
	}

	// Create admin user
	adminID := uuid.New().String()
	_, err = tx.Exec(`
		INSERT INTO admin_users (id, user_id, role_id, is_super_admin, status, created_at, updated_at)
		VALUES ($1, $2, $3, $4, $5, $6, $7)
	`, adminID, userID, role.ID, true, "ACTIVE", time.Now(), time.Now())
	if err != nil {
		return nil, fmt.Errorf("failed to create admin: %w", err)
	}

	// Commit transaction
	if err = tx.Commit(); err != nil {
		return nil, fmt.Errorf("failed to commit transaction: %w", err)
	}

	admin := &AdminUser{
		ID:           adminID,
		UserID:       userID,
		Email:        email,
		FullName:     fullName,
		PasswordHash: passwordHash,
		RoleID:       role.ID,
		RoleName:     role.Name,
		Status:       "ACTIVE",
		CreatedAt:    time.Now(),
		UpdatedAt:    time.Now(),
		Permissions:  role.Permissions,
	}

	log.Printf("✓ Super admin created: %s", email)
	return admin, nil
}

// GetAdminByEmail retrieves an admin user by email
func (r *AdminRepository) GetAdminByEmail(email string) (*AdminUser, error) {
	admin := &AdminUser{}
	var googleID, googleEmail sql.NullString
	var lastLoginAt, createdAt, updatedAt sql.NullTime

	log.Printf("🔍 GetAdminByEmail called for: %s", email)

	err := r.db.QueryRow(`
		SELECT au.id, au.user_id, u.email, u.password_hash, au.role_id, ar.name, au.status, 
		       au.google_id, au.google_email, au.last_login_at, 
		       au.created_at, au.updated_at
		FROM admin_users au
		JOIN users u ON au.user_id = u.id
		LEFT JOIN admin_roles ar ON au.role_id = ar.id
		WHERE u.email = $1 AND au.status != 'DEACTIVATED'
	`, email).Scan(
		&admin.ID, &admin.UserID, &admin.Email, &admin.PasswordHash, &admin.RoleID, &admin.RoleName,
		&admin.Status, &googleID, &googleEmail, &lastLoginAt, &createdAt, &updatedAt,
	)

	if err == sql.ErrNoRows {
		log.Printf("❌ Admin not found for email: %s", email)
		return nil, fmt.Errorf("admin not found")
	}
	if err != nil {
		log.Printf("❌ Query error: %v", err)
		return nil, err
	}

	log.Printf("✅ Admin found: %s (ID: %s, PasswordHash: %s...)", email, admin.ID, admin.PasswordHash[:20])

	// Convert null fields
	if googleID.Valid {
		admin.GoogleID = googleID.String
	}
	if googleEmail.Valid {
		admin.GoogleEmail = googleEmail.String
	}
	if lastLoginAt.Valid {
		admin.LastLoginAt = &lastLoginAt.Time
	}
	if createdAt.Valid {
		admin.CreatedAt = createdAt.Time
	}
	if updatedAt.Valid {
		admin.UpdatedAt = updatedAt.Time
	}

	// Load permissions from role
	role, err := r.GetRoleByID(admin.RoleID)
	if err == nil {
		admin.Permissions = role.Permissions
	}

	return admin, nil
}

// GetAdminByID retrieves an admin user by ID
func (r *AdminRepository) GetAdminByID(adminID string) (*AdminUser, error) {
	admin := &AdminUser{}
	var googleID, googleEmail sql.NullString
	var lastLoginAt, createdAt, updatedAt sql.NullTime

	err := r.db.QueryRow(`
		SELECT au.id, au.user_id, u.email, u.password_hash, au.role_id, ar.name, au.status, 
		       au.google_id, au.google_email, au.last_login_at, 
		       au.created_at, au.updated_at
		FROM admin_users au
		JOIN users u ON au.user_id = u.id
		LEFT JOIN admin_roles ar ON au.role_id = ar.id
		WHERE au.id = $1
	`, adminID).Scan(
		&admin.ID, &admin.UserID, &admin.Email, &admin.PasswordHash, &admin.RoleID, &admin.RoleName,
		&admin.Status, &googleID, &googleEmail, &lastLoginAt, &createdAt, &updatedAt,
	)

	if err == sql.ErrNoRows {
		return nil, fmt.Errorf("admin not found")
	}
	if err != nil {
		return nil, err
	}

	// Convert null fields
	if googleID.Valid {
		admin.GoogleID = googleID.String
	}
	if googleEmail.Valid {
		admin.GoogleEmail = googleEmail.String
	}
	if lastLoginAt.Valid {
		admin.LastLoginAt = &lastLoginAt.Time
	}
	if createdAt.Valid {
		admin.CreatedAt = createdAt.Time
	}
	if updatedAt.Valid {
		admin.UpdatedAt = updatedAt.Time
	}

	// Load permissions from role
	role, err := r.GetRoleByID(admin.RoleID)
	if err == nil {
		admin.Permissions = role.Permissions
	}

	return admin, nil
}

// GetAllAdmins retrieves all active admins
func (r *AdminRepository) GetAllAdmins() ([]*AdminUser, error) {
	var admins []*AdminUser

	rows, err := r.db.Query(`
		SELECT au.id, au.user_id, u.email, u.password_hash, au.role_id, ar.name, au.status,
		       au.google_id, au.google_email, au.last_login_at, au.created_at, au.updated_at
		FROM admin_users au
		JOIN users u ON au.user_id = u.id
		LEFT JOIN admin_roles ar ON au.role_id = ar.id
		WHERE au.status != 'DEACTIVATED'
		ORDER BY u.email ASC
	`)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	for rows.Next() {
		admin := &AdminUser{}
		var lastLoginAt sql.NullTime
		var googleID sql.NullString
		var googleEmail sql.NullString
		var roleName sql.NullString

		err := rows.Scan(
			&admin.ID,
			&admin.UserID,
			&admin.Email,
			&admin.PasswordHash,
			&admin.RoleID,
			&roleName,
			&admin.Status,
			&googleID,
			&googleEmail,
			&lastLoginAt,
			&admin.CreatedAt,
			&admin.UpdatedAt,
		)
		if err != nil {
			return nil, fmt.Errorf("error scanning admin row: %w", err)
		}

		// Set role name
		if roleName.Valid {
			admin.RoleName = roleName.String
		}

		// Handle NULL values
		if lastLoginAt.Valid {
			admin.LastLoginAt = &lastLoginAt.Time
		}
		if googleID.Valid {
			admin.GoogleID = googleID.String
		}
		if googleEmail.Valid {
			admin.GoogleEmail = googleEmail.String
		}

		// Load permissions from role
		role, err := r.GetRoleByID(admin.RoleID)
		if err == nil {
			admin.Permissions = role.Permissions
		}

		admins = append(admins, admin)
	}

	if err := rows.Err(); err != nil {
		return nil, err
	}

	return admins, nil
}

// UpdateAdminRole updates an admin's role
func (r *AdminRepository) UpdateAdminRole(adminID, newRoleID string) error {
	now := time.Now()
	_, err := r.db.Exec(`
		UPDATE admin_users SET role_id = $1, updated_at = $2 WHERE id = $3
	`, newRoleID, now, adminID)
	return err
}

// DeactivateAdmin deactivates an admin account
func (r *AdminRepository) DeactivateAdmin(adminID string) error {
	now := time.Now()
	_, err := r.db.Exec(`
		UPDATE admin_users SET status = $1, updated_at = $2 WHERE id = $3
	`, "DEACTIVATED", now, adminID)
	return err
}

// UpdateLastLogin records the last login time for an admin
func (r *AdminRepository) UpdateLastLogin(adminID string) error {
	_, err := r.db.Exec(`
		UPDATE admin_users SET last_login_at = $1, updated_at = $2 WHERE id = $3
	`, time.Now(), time.Now(), adminID)
	return err
}

// GetRoleByID retrieves a role by ID
func (r *AdminRepository) GetRoleByID(roleID string) (*AdminRole, error) {
	role := &AdminRole{}
	var permissionsJSON []byte

	err := r.db.QueryRow(`
		SELECT id, name, description, permissions, is_editable, created_at
		FROM admin_roles WHERE id = $1
	`, roleID).Scan(&role.ID, &role.Name, &role.Description, &permissionsJSON, &role.IsEditable, &role.CreatedAt)

	if err == sql.ErrNoRows {
		return nil, fmt.Errorf("role not found")
	}
	if err != nil {
		return nil, err
	}

	// Parse permissions JSON array
	if len(permissionsJSON) > 0 {
		if err := json.Unmarshal(permissionsJSON, &role.Permissions); err != nil {
			log.Printf("Failed to parse permissions JSON: %v", err)
			role.Permissions = []string{}
		}
	} else {
		role.Permissions = []string{}
	}

	return role, nil
}

// GetRoleByName retrieves a role by name
func (r *AdminRepository) GetRoleByName(name string) (*AdminRole, error) {
	role := &AdminRole{}
	var permissionsJSON []byte

	err := r.db.QueryRow(`
		SELECT id, name, description, permissions, is_editable, created_at
		FROM admin_roles WHERE name = $1
	`, name).Scan(&role.ID, &role.Name, &role.Description, &permissionsJSON, &role.IsEditable, &role.CreatedAt)

	if err == sql.ErrNoRows {
		return nil, fmt.Errorf("role not found: %s", name)
	}
	if err != nil {
		return nil, err
	}

	// Parse permissions JSON array
	if len(permissionsJSON) > 0 {
		if err := json.Unmarshal(permissionsJSON, &role.Permissions); err != nil {
			log.Printf("Failed to parse permissions JSON: %v", err)
			role.Permissions = []string{}
		}
	} else {
		role.Permissions = []string{}
	}

	return role, nil
}

// CreateAdminInvitation creates a new admin invitation
func (r *AdminRepository) CreateAdminInvitation(email, roleID, createdByAdminID string) (*AdminInvitation, error) {
	// Check if email already exists in admin_users
	var exists bool
	err := r.db.QueryRow(`
		SELECT EXISTS(SELECT 1 FROM admin_users au 
		JOIN users u ON au.user_id = u.id 
		WHERE u.email = $1 AND au.status != 'DEACTIVATED')
	`, email).Scan(&exists)
	if err != nil && err != sql.ErrNoRows {
		return nil, err
	}
	if exists {
		return nil, fmt.Errorf("email already has an admin account")
	}

	// Generate a short random invitation code (32 bytes base64 encoded = ~43 chars)
	// This fits within VARCHAR(255)
	invitationCode := generateRandomCode(32)

	// Create invitation
	invitationID := uuid.New().String()
	expiresAt := time.Now().Add(7 * 24 * time.Hour)

	invitation := &AdminInvitation{
		ID:               invitationID,
		Email:            email,
		RoleID:           roleID,
		Status:           "PENDING",
		Token:            invitationCode,
		ExpiresAt:        expiresAt,
		CreatedAt:        time.Now(),
		CreatedByAdminID: createdByAdminID,
	}

	_, err = r.db.Exec(`
		INSERT INTO admin_invitations (id, email, role_id, invitation_code, invited_by_admin_id, status, expires_at, created_at)
		VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
	`, invitation.ID, invitation.Email, invitation.RoleID, invitation.Token,
		invitation.CreatedByAdminID, invitation.Status, invitation.ExpiresAt, invitation.CreatedAt)

	if err != nil {
		return nil, fmt.Errorf("failed to create invitation: %w", err)
	}

	log.Printf("✓ Admin invitation created for: %s (code length: %d)", email, len(invitation.Token))
	return invitation, nil
}

// generateRandomCode generates a random URL-safe code of specified byte length
func generateRandomCode(length int) string {
	const charset = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
	b := make([]byte, length)
	for i := range b {
		// This is a simple approach - for crypto, crypto/rand would be better
		// But for invitation codes, this is sufficient
		b[i] = charset[randIntn(len(charset))]
	}
	return string(b)
}

// randIntn returns a random integer from 0 to n-1
func randIntn(n int) int {
	var buf [1]byte
	for {
		if _, err := rand.Read(buf[:]); err != nil {
			continue
		}
		if int(buf[0]) < 256-(256%n) {
			return int(buf[0]) % n
		}
	}
}

// GetInvitationByToken retrieves an invitation by token
func (r *AdminRepository) GetInvitationByToken(token string) (*AdminInvitation, error) {
	invitation := &AdminInvitation{}

	err := r.db.QueryRow(`
		SELECT id, email, role_id, status, invitation_code, expires_at, created_at, invited_by_admin_id
		FROM admin_invitations WHERE invitation_code = $1 AND status = 'PENDING' AND expires_at > NOW()
	`, token).Scan(
		&invitation.ID, &invitation.Email, &invitation.RoleID, &invitation.Status,
		&invitation.Token, &invitation.ExpiresAt, &invitation.CreatedAt, &invitation.CreatedByAdminID,
	)

	if err == sql.ErrNoRows {
		return nil, fmt.Errorf("invitation not found or expired")
	}
	if err != nil {
		return nil, err
	}

	return invitation, nil
}

// AcceptInvitation accepts an admin invitation and creates the admin user
func (r *AdminRepository) AcceptInvitation(invitationToken, passwordPlain, fullName string) (*AdminUser, error) {
	// Get invitation
	invitation, err := r.GetInvitationByToken(invitationToken)
	if err != nil {
		return nil, err
	}

	// Hash password
	passwordHash, err := auth.HashPassword(passwordPlain)
	if err != nil {
		return nil, fmt.Errorf("failed to hash password: %w", err)
	}

	// Start transaction
	tx, err := r.db.Begin()
	if err != nil {
		return nil, fmt.Errorf("failed to start transaction: %w", err)
	}
	defer tx.Rollback()

	// Create user in users table
	userID := uuid.New().String()
	_, err = tx.Exec(`
		INSERT INTO users (id, email, password_hash, role, status, created_at, updated_at)
		VALUES ($1, $2, $3, 'ADMIN', 'ACTIVE', $4, $5)
	`, userID, invitation.Email, passwordHash, time.Now(), time.Now())
	if err != nil {
		return nil, fmt.Errorf("failed to create user: %w", err)
	}

	// Create admin user
	adminID := uuid.New().String()
	now := time.Now()
	_, err = tx.Exec(`
		INSERT INTO admin_users (id, user_id, role_id, status, created_at, updated_at)
		VALUES ($1, $2, $3, $4, $5, $6)
	`, adminID, userID, invitation.RoleID, "ACTIVE", now, now)
	if err != nil {
		return nil, fmt.Errorf("failed to create admin: %w", err)
	}

	// Mark invitation as accepted
	_, err = tx.Exec(`
		UPDATE admin_invitations SET status = 'ACCEPTED', accepted_at = $1 WHERE id = $2
	`, now, invitation.ID)
	if err != nil {
		return nil, fmt.Errorf("failed to update invitation: %w", err)
	}

	// Commit transaction
	if err = tx.Commit(); err != nil {
		return nil, fmt.Errorf("transaction failed: %w", err)
	}

	// Create admin user object with all details
	admin := &AdminUser{
		ID:               adminID,
		UserID:           userID,
		Email:            invitation.Email,
		FullName:         fullName,
		PasswordHash:     passwordHash,
		RoleID:           invitation.RoleID,
		Status:           "ACTIVE",
		CreatedAt:        now,
		UpdatedAt:        now,
		CreatedByAdminID: &invitation.CreatedByAdminID,
	}

	// Load role info
	role, err := r.GetRoleByID(admin.RoleID)
	if err == nil {
		admin.RoleName = role.Name
		admin.Permissions = role.Permissions
	}

	log.Printf("✓ Admin registered from invitation: %s", invitation.Email)
	return admin, nil
}

// GetPendingInvitations retrieves all pending invitations
func (r *AdminRepository) GetPendingInvitations() ([]*AdminInvitation, error) {
	var invitations []*AdminInvitation

	rows, err := r.db.Query(`
		SELECT id, email, role_id, status, invitation_code, expires_at, created_at, invited_by_admin_id
		FROM admin_invitations 
		WHERE status = 'PENDING' AND expires_at > NOW()
		ORDER BY created_at DESC
	`)

	if err != nil {
		return nil, err
	}
	defer rows.Close()

	for rows.Next() {
		invitation := &AdminInvitation{}
		err := rows.Scan(
			&invitation.ID, &invitation.Email, &invitation.RoleID, &invitation.Status,
			&invitation.Token, &invitation.ExpiresAt, &invitation.CreatedAt, &invitation.CreatedByAdminID,
		)
		if err != nil {
			continue
		}
		invitations = append(invitations, invitation)
	}

	return invitations, rows.Err()
}

// GetInvitationByID retrieves an invitation by ID
func (r *AdminRepository) GetInvitationByID(invitationID string) (*AdminInvitation, error) {
	invitation := &AdminInvitation{}

	err := r.db.QueryRow(`
		SELECT id, email, role_id, status, invitation_code, expires_at, created_at, invited_by_admin_id
		FROM admin_invitations WHERE id = $1
	`, invitationID).Scan(
		&invitation.ID, &invitation.Email, &invitation.RoleID, &invitation.Status,
		&invitation.Token, &invitation.ExpiresAt, &invitation.CreatedAt, &invitation.CreatedByAdminID,
	)

	if err == sql.ErrNoRows {
		return nil, fmt.Errorf("invitation not found")
	}
	if err != nil {
		return nil, err
	}

	return invitation, nil
}

// ResendInvitation resends an existing invitation (updates token and expiry)
func (r *AdminRepository) ResendInvitation(invitationID string) (*AdminInvitation, error) {
	// Get the invitation
	invitation, err := r.GetInvitationByID(invitationID)
	if err != nil {
		return nil, err
	}

	if invitation.Status != "PENDING" {
		return nil, fmt.Errorf("can only resend pending invitations")
	}

	// Generate a new short random invitation code
	newToken := generateRandomCode(32)

	// Update the invitation
	newExpiresAt := time.Now().Add(7 * 24 * time.Hour)
	_, err = r.db.Exec(`
		UPDATE admin_invitations 
		SET invitation_code = $1, expires_at = $2 
		WHERE id = $3
	`, newToken, newExpiresAt, invitationID)

	if err != nil {
		return nil, fmt.Errorf("failed to resend invitation: %w", err)
	}

	// Update the invitation object
	invitation.Token = newToken
	invitation.ExpiresAt = newExpiresAt

	log.Printf("✓ Admin invitation resent for: %s (new code length: %d)", invitation.Email, len(newToken))
	return invitation, nil
}

// CancelInvitation cancels a pending invitation
func (r *AdminRepository) CancelInvitation(invitationID string) error {
	_, err := r.db.Exec(`
		UPDATE admin_invitations 
		SET status = 'CANCELLED' 
		WHERE id = $1 AND status = 'PENDING'
	`, invitationID)

	if err != nil {
		return fmt.Errorf("failed to cancel invitation: %w", err)
	}

	log.Printf("✓ Admin invitation cancelled: %s", invitationID)
	return nil
}

// ListAllAdmins retrieves all active admins (paginated)
func (r *AdminRepository) ListAllAdmins(limit, offset int) ([]*AdminUser, int, error) {
	var admins []*AdminUser

	// Get total count
	var total int
	err := r.db.QueryRow(`
		SELECT COUNT(*) FROM admin_users WHERE status != 'DEACTIVATED'
	`).Scan(&total)
	if err != nil {
		return nil, 0, err
	}

	// Get paginated results
	rows, err := r.db.Query(`
		SELECT au.id, au.user_id, u.email, u.password_hash, au.role_id, ar.name, au.status,
		       au.firebase_uid, au.google_id, au.google_email, au.last_login_at,
		       au.created_at, au.updated_at, au.created_by_admin_id
		FROM admin_users au
		JOIN users u ON au.user_id = u.id
		LEFT JOIN admin_roles ar ON au.role_id = ar.id
		WHERE au.status != 'DEACTIVATED'
		ORDER BY au.created_at DESC
		LIMIT $1 OFFSET $2
	`, limit, offset)

	if err != nil {
		return nil, 0, err
	}
	defer rows.Close()

	for rows.Next() {
		admin := &AdminUser{}
		err := rows.Scan(
			&admin.ID, &admin.UserID, &admin.Email, &admin.PasswordHash, &admin.RoleID, &admin.RoleName,
			&admin.Status, &admin.FirebaseUID, &admin.GoogleID, &admin.GoogleEmail,
			&admin.LastLoginAt, &admin.CreatedAt, &admin.UpdatedAt, &admin.CreatedByAdminID,
		)
		if err != nil {
			continue
		}

		// Load permissions
		role, err := r.GetRoleByID(admin.RoleID)
		if err == nil {
			admin.Permissions = role.Permissions
		}

		admins = append(admins, admin)
	}

	return admins, total, rows.Err()
}

// ========================================
// PRODUCT DATABASE OPERATIONS
// ========================================

// UpdateProductInDatabase updates a product in the PostgreSQL database
func (r *AdminRepository) UpdateProductInDatabase(product interface{}) error {
	// Convert to map for flexible handling
	var (
		id                 string
		title              string
		description        string
		price              float64
		stock              int
		sellerID           string
		minimumOrderQty    int
		shippingWeightKg   float64
		discountPercentage *float64
		discountStartDate  *time.Time
		discountEndDate    *time.Time
		attributes         map[string]string
		media              []interface{}
	)

	// Try to extract fields from the product map/struct
	if m, ok := product.(map[string]interface{}); ok {
		if v, ok := m["id"].(string); ok {
			id = v
		}
		if v, ok := m["title"].(string); ok {
			title = v
		}
		if v, ok := m["description"].(string); ok {
			description = v
		}
		if v, ok := m["basePriceNPL"].(float64); ok {
			price = v
		}
		if v, ok := m["quantityAvailable"].(int); ok {
			stock = v
		}
		if v, ok := m["sellerID"].(string); ok {
			sellerID = v
		}
		if v, ok := m["minimumOrderQty"].(int); ok {
			minimumOrderQty = v
		}
		if v, ok := m["shippingWeightKg"].(float64); ok {
			shippingWeightKg = v
		}
		if v, ok := m["discountPercentage"].(*float64); ok {
			discountPercentage = v
		}
		if v, ok := m["discountStartDate"].(*time.Time); ok {
			discountStartDate = v
		}
		if v, ok := m["discountEndDate"].(*time.Time); ok {
			discountEndDate = v
		}
	}

	if id == "" {
		return fmt.Errorf("product ID is required")
	}

	// Convert attributes and media to JSON
	attributesJSON, _ := json.Marshal(attributes)
	mediaJSON, _ := json.Marshal(media)

	query := `
		UPDATE products
		SET
			title = $1,
			description = $2,
			base_price_npl = $3,
			quantity_available = $4,
			seller_id = $5,
			minimum_order_qty = $6,
			shipping_weight_kg = $7,
			discount_percentage = $8,
			discount_start_date = $9,
			discount_end_date = $10,
			customization_options = $11,
			media = $12,
			updated_at = NOW()
		WHERE id = $13
	`

	result, err := r.db.Exec(
		query,
		title,
		description,
		price,
		stock,
		sellerID,
		minimumOrderQty,
		shippingWeightKg,
		discountPercentage,
		discountStartDate,
		discountEndDate,
		attributesJSON,
		mediaJSON,
		id,
	)

	if err != nil {
		log.Printf("❌ Error updating product in database: %v", err)
		return err
	}

	rowsAffected, err := result.RowsAffected()
	if err != nil {
		log.Printf("❌ Error getting rows affected: %v", err)
		return err
	}

	if rowsAffected == 0 {
		log.Printf("⚠️ No product found with ID: %s", id)
		return fmt.Errorf("product not found: %s", id)
	}

	log.Printf("✅ Product updated in database: %s", id)
	return nil
}
