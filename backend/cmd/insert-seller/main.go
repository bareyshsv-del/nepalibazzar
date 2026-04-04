package main

import (
	"database/sql"
	"fmt"
	"log"
	"os"

	_ "github.com/lib/pq"
)

func main() {
	dbPassword := os.Getenv("DB_PASSWORD")
	if dbPassword == "" {
		dbPassword = "Ry1IMtRdbqA1oNf7qjwGL180hnsiRtpXWOdSh2g74ZY="
	}

	dbUser := os.Getenv("DB_USER")
	if dbUser == "" {
		dbUser = "nepalibazzar_user"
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
		log.Fatalf("Failed to connect: %v", err)
	}
	defer db.Close()

	if err := db.Ping(); err != nil {
		log.Fatalf("Failed to ping: %v", err)
	}

	fmt.Println("✅ Connected to database\n")

	// Step 1: Create system user
	fmt.Println("1️⃣  Creating system user...")
	var userId string
	err = db.QueryRow(`
		INSERT INTO users (id, email, password_hash, phone_number, role, status, created_at, updated_at)
		VALUES ($1, $2, $3, $4, $5, $6, NOW(), NOW())
		ON CONFLICT (email) DO UPDATE SET updated_at = NOW()
		RETURNING id
	`, "00000000-0000-0000-0000-000000000001", "system@nepalibazzar.com", "hash", "+977-1-4000000", "ADMIN", "ACTIVE").Scan(&userId)

	if err != nil {
		log.Fatalf("Failed to create/get user: %v", err)
	}
	fmt.Printf("   ✓ User ID: %s\n\n", userId)

	// Step 2: Create Nepali Bazzar seller
	fmt.Println("2️⃣  Creating Nepali Bazzar seller...")
	var sellerId string
	err = db.QueryRow(`
		INSERT INTO sellers (id, user_id, business_name, business_type, onboarding_status, is_active, verified_badge_enabled, rating, created_at, updated_at)
		VALUES ($1, $2, $3, $4, $5, $6, $7, $8, NOW(), NOW())
		ON CONFLICT (id) DO UPDATE SET updated_at = NOW()
		RETURNING id
	`, "00000000-0000-0000-0000-000000000002", userId, "Nepali Bazzar", "REGISTERED_COMPANY", "FULLY_VERIFIED", true, true, 5.0).Scan(&sellerId)

	if err != nil {
		log.Fatalf("Failed to create seller: %v", err)
	}
	fmt.Printf("   ✓ Seller ID: %s\n\n", sellerId)

	// Step 3: Verify
	fmt.Println("3️⃣  Verifying...")
	var sellerName string
	var isActive bool
	err = db.QueryRow(`
		SELECT business_name, is_active FROM sellers WHERE id = $1
	`, sellerId).Scan(&sellerName, &isActive)

	if err != nil {
		log.Fatalf("Failed to verify: %v", err)
	}

	fmt.Printf("   ✓ Seller: %s\n", sellerName)
	fmt.Printf("   ✓ Active: %v\n\n", isActive)

	fmt.Println("✅ Nepali Bazzar seller successfully inserted!")
	fmt.Println("🔄 Refresh your browser to see the seller in the dropdown.")
}
