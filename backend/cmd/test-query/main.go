package main

import (
	"database/sql"
	"fmt"
	"os"

	_ "github.com/lib/pq"
)

func main() {
	dbUser := os.Getenv("DB_USER")
	if dbUser == "" {
		dbUser = "nepalibazzar_user"
	}
	dbPassword := os.Getenv("DB_PASSWORD")
	if dbPassword == "" {
		panic("DB_PASSWORD not set")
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

	connStr := fmt.Sprintf("postgres://%s:%s@%s:%s/%s?sslmode=disable",
		dbUser, dbPassword, dbHost, dbPort, dbName)

	db, err := sql.Open("postgres", connStr)
	if err != nil {
		panic(err)
	}
	defer db.Close()

	// Test the exact query
	var id, userID, email, passwordHash, roleID, roleName, status, googleID, googleEmail string
	var lastLoginAt, createdAt, updatedAt sql.NullTime

	err = db.QueryRow(`
		SELECT au.id, au.user_id, u.email, u.password_hash, au.role_id, ar.name, au.status, 
		       au.google_id, au.google_email, au.last_login_at, 
		       au.created_at, au.updated_at
		FROM admin_users au
		JOIN users u ON au.user_id = u.id
		LEFT JOIN admin_roles ar ON au.role_id = ar.id
		WHERE u.email = $1 AND au.status != 'DEACTIVATED'
	`, "admin@nepalibazzar.com").Scan(
		&id, &userID, &email, &passwordHash, &roleID, &roleName, &status,
		&googleID, &googleEmail, &lastLoginAt, &createdAt, &updatedAt,
	)

	if err != nil {
		fmt.Printf("Error: %v\n", err)
		return
	}

	fmt.Println("✅ Query successful!")
	fmt.Printf("ID: %s\n", id)
	fmt.Printf("UserID: %s\n", userID)
	fmt.Printf("Email: %s\n", email)
	fmt.Printf("PasswordHash: %s...\n", passwordHash[:30])
	fmt.Printf("RoleID: %s\n", roleID)
	fmt.Printf("RoleName: %s\n", roleName)
	fmt.Printf("Status: %s\n", status)
	fmt.Printf("GoogleID: %s\n", googleID)
	fmt.Printf("GoogleEmail: %s\n", googleEmail)
}
