package main

import (
	"database/sql"
	"fmt"
	"log"
	"os"

	_ "github.com/lib/pq"
)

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

	// Check admin_users table
	fmt.Println("\n📋 Admins in database:")
	rows, err := db.Query(`
		SELECT au.id, u.email, au.status, au.is_super_admin, u.password_hash
		FROM admin_users au
		JOIN users u ON au.user_id = u.id
		LIMIT 10
	`)
	if err != nil {
		log.Fatalf("Failed to query admins: %v", err)
	}
	defer rows.Close()

	var id, email, status string
	var passwordHash sql.NullString
	var isSuperAdmin sql.NullBool

	for rows.Next() {
		if err := rows.Scan(&id, &email, &status, &isSuperAdmin, &passwordHash); err != nil {
			log.Fatalf("Failed to scan row: %v", err)
		}
		superAdmin := "false"
		if isSuperAdmin.Valid && isSuperAdmin.Bool {
			superAdmin = "true"
		}
		hashPreview := "N/A"
		if passwordHash.Valid && passwordHash.String != "" {
			hashPreview = passwordHash.String[:20] + "..."
		}
		fmt.Printf("  Email: %s | Status: %s | SuperAdmin: %s | Hash: %s\n",
			email, status, superAdmin, hashPreview)
	}

	// Check for admin@nepalibazzar.com specifically
	fmt.Println("\n🔍 Looking for admin@nepalibazzar.com:")
	var adminId, adminStatus string
	var adminPasswordHash sql.NullString
	var adminSuperAdmin sql.NullBool

	err = db.QueryRow(`
		SELECT au.id, au.status, au.is_super_admin, u.password_hash
		FROM admin_users au
		JOIN users u ON au.user_id = u.id
		WHERE u.email = $1
	`, "admin@nepalibazzar.com").Scan(&adminId, &adminStatus, &adminSuperAdmin, &adminPasswordHash)

	if err == sql.ErrNoRows {
		fmt.Println("  ❌ Admin not found in database!")
		// Check if user exists at all
		var userId string
		err := db.QueryRow("SELECT id FROM users WHERE email = $1", "admin@nepalibazzar.com").Scan(&userId)
		if err == sql.ErrNoRows {
			fmt.Println("  ❌ User doesn't exist either!")
		} else if err == nil {
			fmt.Printf("  ℹ️  User exists (id: %s) but no admin_users record\n", userId)
		}
	} else if err != nil {
		log.Fatalf("Query error: %v", err)
	} else {
		fmt.Printf("  ✅ Found admin!\n")
		fmt.Printf("     ID: %s\n", adminId)
		fmt.Printf("     Status: %s\n", adminStatus)
		if adminPasswordHash.Valid {
			fmt.Printf("     Password Hash: %s...\n", adminPasswordHash.String[:20])
		} else {
			fmt.Printf("     Password Hash: NULL\n")
		}
		if adminSuperAdmin.Valid {
			fmt.Printf("     Super Admin: %v\n", adminSuperAdmin.Bool)
		} else {
			fmt.Printf("     Super Admin: NULL\n")
		}
	}
}
