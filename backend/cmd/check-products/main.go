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

	// Check products with missing seller_id
	fmt.Println("📦 Products with missing seller_id:")
	rows, err := db.Query(`
		SELECT id, title, seller_id FROM products 
		WHERE seller_id IS NULL
		LIMIT 5
	`)
	if err != nil {
		log.Fatalf("Failed to query: %v", err)
	}
	defer rows.Close()

	count := 0
	for rows.Next() {
		var id, title string
		var sellerID *string
		if err := rows.Scan(&id, &title, &sellerID); err != nil {
			log.Printf("Scan error: %v", err)
			continue
		}
		count++
		fmt.Printf("%d. ID: %s\n   Title: %s\n   SellerID: %v\n\n", count, id, title, sellerID)
	}

	if count == 0 {
		fmt.Println("   ✅ All products have seller_id assigned!")
		return
	}

	// Update all products to use Nepali Bazzar seller
	fmt.Printf("\n🔄 Assigning Nepali Bazzar seller to %d products...\n", count)
	result, err := db.Exec(`
		UPDATE products 
		SET seller_id = '00000000-0000-0000-0000-000000000002'
		WHERE seller_id IS NULL
	`)
	if err != nil {
		log.Fatalf("Failed to update: %v", err)
	}

	affected, err := result.RowsAffected()
	if err != nil {
		log.Fatalf("Failed to get rows affected: %v", err)
	}

	fmt.Printf("✅ Updated %d products with Nepali Bazzar seller\n", affected)
}
