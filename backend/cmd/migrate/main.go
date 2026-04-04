package main

import (
	"database/sql"
	"fmt"
	"log"
	"os"
	"path/filepath"

	_ "github.com/lib/pq"
)

func main() {
	// Get environment variables
	dbUser := os.Getenv("DB_USER")
	if dbUser == "" {
		dbUser = "nepalibazzar_user"
	}
	dbPassword := os.Getenv("DB_PASSWORD")
	if dbPassword == "" {
		log.Fatal("DB_PASSWORD environment variable not set")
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
		log.Fatalf("Failed to connect to database: %v", err)
	}
	defer db.Close()

	// Test connection
	err = db.Ping()
	if err != nil {
		log.Fatalf("Failed to ping database: %v", err)
	}
	log.Println("✅ Connected to database")

	// Find migrations directory
	migrationsDir := ""
	dirs := []string{
		"migrations",
		"./migrations",
		"../migrations",
	}

	for _, dir := range dirs {
		if info, err := os.Stat(dir); err == nil && info.IsDir() {
			migrationsDir = dir
			break
		}
	}

	if migrationsDir == "" {
		log.Fatal("Could not find migrations directory")
	}

	log.Printf("Found migrations directory: %s\n", migrationsDir)

	// Read migration files
	migrations := []string{
		"001_initial_schema.sql",
		"002_category_system.sql",
		"002_admin_management.sql",
		"005_seed_categories.sql",
		"006_seed_products.sql",
		"007_add_product_discounts.sql",
	}

	for _, migration := range migrations {
		migrationPath := filepath.Join(migrationsDir, migration)
		log.Printf("Running migration: %s", migration)

		content, err := os.ReadFile(migrationPath)
		if err != nil {
			log.Printf("  ⚠️  Could not read file: %v (skipping)", err)
			continue
		}

		_, err = db.Exec(string(content))
		if err != nil {
			log.Printf("  ⚠️  Error executing: %v (may already be applied)", err)
			continue
		}

		log.Printf("  ✅ Applied successfully")
	}

	log.Println("\n🎉 All migrations completed!")
}
