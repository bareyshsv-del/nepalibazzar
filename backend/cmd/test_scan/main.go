package main

import (
	"database/sql"
	"fmt"
	"log"
	"os"
	"time"

	_ "github.com/lib/pq"
)

type AdminUser struct {
	ID               string
	UserID           string
	Email            string
	FullName         string
	PasswordHash     string
	RoleID           string
	RoleName         string
	Status           string
	FirebaseUID      string
	GoogleID         string
	GoogleEmail      string
	LastLoginAt      *time.Time
	CreatedAt        time.Time
	UpdatedAt        time.Time
	CreatedByAdminID *string
	Permissions      []string
}

func main() {
	// Load environment
	dbUser := os.Getenv("DB_USER")
	if dbUser == "" {
		dbUser = "nepalibazzar_user"
	}
	dbPassword := os.Getenv("DB_PASSWORD")
	if dbPassword == "" {
		dbPassword = "Ry1IMtRdbqA1oNf7qjwGL180hnsiRtpXWOdSh2g74ZY="
	}
	dbHost := os.Getenv("DB_HOST")
	if dbHost == "" {
		dbHost = "127.0.0.1"
	}
	dbPort := os.Getenv("DB_PORT")
	if dbPort == "" {
		dbPort = "5432"
	}
	dbName := os.Getenv("DB_NAME")
	if dbName == "" {
		dbName = "nepalibazzar_db"
	}

	dsn := fmt.Sprintf("postgres://%s:%s@%s:%s/%s?sslmode=disable",
		dbUser, dbPassword, dbHost, dbPort, dbName)

	fmt.Printf("Connecting to: postgres://%s:XXX@%s:%s/%s\n", dbUser, dbHost, dbPort, dbName)

	db, err := sql.Open("postgres", dsn)
	if err != nil {
		log.Fatalf("Failed to open DB: %v", err)
	}
	defer db.Close()

	// Test connection
	if err := db.Ping(); err != nil {
		log.Fatalf("Failed to ping DB: %v", err)
	}
	fmt.Println("✅ Connected to database")

	// Mimic GetAdminByEmail logic
	email := "admin@nepalibazzar.com"
	admin := &AdminUser{}

	var googleID sql.NullString
	var googleEmail sql.NullString
	var lastLoginAt sql.NullTime
	var createdAt sql.NullTime
	var updatedAt sql.NullTime

	fmt.Printf("\n🔍 GetAdminByEmail('%s'):\n", email)

	query := `SELECT au.id, au.user_id, u.email, u.password_hash, au.role_id, ar.name, au.status, 
	       au.google_id, au.google_email, au.last_login_at, 
	       au.created_at, au.updated_at
	FROM admin_users au
	JOIN users u ON au.user_id = u.id
	LEFT JOIN admin_roles ar ON au.role_id = ar.id
	WHERE u.email = $1 AND au.status != 'DEACTIVATED'`

	fmt.Println("   SQL: ", query)

	err = db.QueryRow(query, email).Scan(
		&admin.ID, &admin.UserID, &admin.Email, &admin.PasswordHash, &admin.RoleID, &admin.RoleName,
		&admin.Status, &googleID, &googleEmail, &lastLoginAt, &createdAt, &updatedAt,
	)

	if err == sql.ErrNoRows {
		fmt.Println("   ❌ Admin not found!")
		return
	} else if err != nil {
		fmt.Printf("   ❌ Query error: %v\n", err)
		return
	}

	fmt.Printf("   ✅ Admin found!\n")
	fmt.Printf("      ID: %s\n", admin.ID)
	fmt.Printf("      UserID: %s\n", admin.UserID)
	fmt.Printf("      Email: %s\n", admin.Email)
	fmt.Printf("      PasswordHash: %s\n", admin.PasswordHash)
	fmt.Printf("      PasswordHash Length: %d\n", len(admin.PasswordHash))
	fmt.Printf("      RoleID: %s\n", admin.RoleID)
	fmt.Printf("      RoleName: %s\n", admin.RoleName)
	fmt.Printf("      Status: %s\n", admin.Status)
	fmt.Printf("      GoogleID Valid: %v (value: %s)\n", googleID.Valid, googleID.String)
	fmt.Printf("      GoogleEmail Valid: %v (value: %s)\n", googleEmail.Valid, googleEmail.String)
	fmt.Printf("      LastLoginAt Valid: %v\n", lastLoginAt.Valid)
	fmt.Printf("      CreatedAt Valid: %v\n", createdAt.Valid)
	fmt.Printf("      UpdatedAt Valid: %v\n", updatedAt.Valid)

	// Convert null fields
	if googleID.Valid {
		admin.GoogleID = googleID.String
		fmt.Printf("      → admin.GoogleID set to: %s\n", admin.GoogleID)
	}
	if googleEmail.Valid {
		admin.GoogleEmail = googleEmail.String
		fmt.Printf("      → admin.GoogleEmail set to: %s\n", admin.GoogleEmail)
	}
	if lastLoginAt.Valid {
		admin.LastLoginAt = &lastLoginAt.Time
		fmt.Printf("      → admin.LastLoginAt set\n")
	}
	if createdAt.Valid {
		admin.CreatedAt = createdAt.Time
		fmt.Printf("      → admin.CreatedAt set\n")
	}
	if updatedAt.Valid {
		admin.UpdatedAt = updatedAt.Time
		fmt.Printf("      → admin.UpdatedAt set\n")
	}

	fmt.Printf("\n✅ Admin object populated:\n")
	fmt.Printf("   Email: %s\n", admin.Email)
	fmt.Printf("   PasswordHash: %s\n", admin.PasswordHash)
	fmt.Printf("   PasswordHash is empty? %v\n", len(admin.PasswordHash) == 0)
}
