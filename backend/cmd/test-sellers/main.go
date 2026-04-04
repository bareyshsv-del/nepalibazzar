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
		log.Fatalf("Failed to ping database: %v", err)
	}

	fmt.Println("✅ Connected to database")
	fmt.Println("")

	// Test 1: Check if sellers table exists
	fmt.Println("📋 Checking sellers table...")
	rows, err := db.Query(`
		SELECT id, business_name, is_active, onboarding_status
		FROM sellers
		ORDER BY created_at DESC
		LIMIT 10
	`)
	if err != nil {
		log.Fatalf("Error querying sellers: %v", err)
	}
	defer rows.Close()

	fmt.Println("\n🏪 All Sellers in Database:")
	fmt.Println("---")
	count := 0
	for rows.Next() {
		var id, businessName, onboardingStatus string
		var isActive bool
		if err := rows.Scan(&id, &businessName, &isActive, &onboardingStatus); err != nil {
			log.Printf("Error scanning: %v", err)
			continue
		}
		fmt.Printf("ID: %s\n", id)
		fmt.Printf("  Name: %s\n", businessName)
		fmt.Printf("  Active: %v\n", isActive)
		fmt.Printf("  Status: %s\n", onboardingStatus)
		fmt.Println()
		count++
	}

	if count == 0 {
		fmt.Println("❌ No sellers found in database!")
	} else {
		fmt.Printf("✅ Found %d seller(s)\n", count)
	}

	// Test 2: Check specifically for Nepali Bazzar
	fmt.Println("\n🔍 Looking for Nepali Bazzar specifically...")
	var nbId sql.NullString
	var nbActive sql.NullBool
	err = db.QueryRow(`
		SELECT id, is_active
		FROM sellers
		WHERE business_name = 'Nepali Bazzar'
		LIMIT 1
	`).Scan(&nbId, &nbActive)

	if err == sql.ErrNoRows {
		fmt.Println("❌ Nepali Bazzar seller NOT found")
	} else if err != nil {
		fmt.Printf("Error: %v\n", err)
	} else {
		if nbId.Valid {
			fmt.Printf("✅ Found: %s\n", nbId.String)
			fmt.Printf("   Active: %v\n", nbActive.Bool)
		}
	}

	// Test 3: Check what the API query would return
	fmt.Println("\n🔗 Testing API Query (is_active = true)...")
	apiRows, err := db.Query(`
		SELECT id, business_name, onboarding_status, is_active, rating, created_at
		FROM sellers
		WHERE is_active = true
		ORDER BY business_name ASC
	`)
	if err != nil {
		log.Fatalf("Error querying: %v", err)
	}
	defer apiRows.Close()

	apiCount := 0
	for apiRows.Next() {
		apiCount++
	}

	if apiCount == 0 {
		fmt.Println("❌ API query returns 0 sellers!")
		fmt.Println("   This is why the dropdown is empty")
	} else {
		fmt.Printf("✅ API query returns %d seller(s)\n", apiCount)
	}
}
