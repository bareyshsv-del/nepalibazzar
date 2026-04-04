package main

import (
	"database/sql"
	"encoding/json"
	"fmt"
	"log"
	"os"
	"time"

	_ "github.com/lib/pq"
)

type Product struct {
	ID        string    `json:"id"`
	Title     string    `json:"title"`
	SellerID  string    `json:"seller_id"`
	CreatedAt time.Time `json:"created_at"`
}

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

	// Check total count first
	var totalCount int
	err = db.QueryRow("SELECT COUNT(*) FROM products").Scan(&totalCount)
	if err != nil {
		log.Fatalf("Failed to count products: %v", err)
	}
	fmt.Printf("📊 Total products in database: %d\n\n", totalCount)

	// Get the first 3 products as they appear in database
	rows, err := db.Query(`
		SELECT id, title, seller_id, created_at
		FROM products 
		ORDER BY created_at DESC
		LIMIT 3
	`)
	if err != nil {
		log.Fatalf("Failed to query: %v", err)
	}
	defer rows.Close()

	fmt.Println("📦 First 3 products in database:")
	fmt.Println("---")
	count := 0
	for rows.Next() {
		var product Product
		if err := rows.Scan(&product.ID, &product.Title, &product.SellerID, &product.CreatedAt); err != nil {
			log.Printf("Error: %v", err)
			continue
		}
		count++
		data, _ := json.MarshalIndent(product, "", "  ")
		fmt.Printf("%d. %s\n", count, string(data))
	}

	if count == 0 {
		fmt.Println("❌ No products found!")
	}
}
