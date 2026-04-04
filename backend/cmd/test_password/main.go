package main

import (
	"database/sql"
	"fmt"
	"log"
	"os"

	"golang.org/x/crypto/bcrypt"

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

	// Get the admin's password hash
	var passwordHash string
	err = db.QueryRow(`
		SELECT u.password_hash
		FROM admin_users au
		JOIN users u ON au.user_id = u.id
		WHERE u.email = $1
	`, "admin@nepalibazzar.com").Scan(&passwordHash)

	if err == sql.ErrNoRows {
		fmt.Println("❌ No admin found")
		return
	} else if err != nil {
		log.Fatalf("Query error: %v", err)
	}

	fmt.Printf("\n🔐 Testing password verification:\n")
	fmt.Printf("   Password Hash: %s\n", passwordHash)

	// Test various passwords
	testPasswords := []string{
		"TestAdminPass123!",
		"TestPass@123",
		"password",
		"admin123",
	}

	for _, testPass := range testPasswords {
		err := bcrypt.CompareHashAndPassword([]byte(passwordHash), []byte(testPass))
		if err == nil {
			fmt.Printf("   ✅ Password '%s' MATCHES\n", testPass)
		} else if err == bcrypt.ErrMismatchedHashAndPassword {
			fmt.Printf("   ❌ Password '%s' does not match\n", testPass)
		} else {
			fmt.Printf("   ⚠️  Error checking '%s': %v\n", testPass, err)
		}
	}
}
