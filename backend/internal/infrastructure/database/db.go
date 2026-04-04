package database

import (
	"database/sql"
	"fmt"
	"log"
	"os"
	"path/filepath"

	_ "github.com/lib/pq"
)

var DB *sql.DB

// InitDB initializes the database connection
func InitDB() error {
	// Get connection string from environment or use default for local dev
	dbURL := os.Getenv("DATABASE_URL")
	if dbURL == "" {
		// Build connection string from individual components
		// Supports: Local dev, Cloud SQL Proxy, Cloud SQL with Private IP
		dbUser := os.Getenv("DB_USER")
		if dbUser == "" {
			dbUser = "postgres"
		}
		dbPassword := os.Getenv("DB_PASSWORD")
		if dbPassword == "" {
			dbPassword = "postgres"
		}
		dbHost := os.Getenv("DB_HOST")
		if dbHost == "" {
			dbHost = "localhost"
		}
		dbPort := os.Getenv("DB_PORT")
		if dbPort == "" {
			dbPort = "5432"
		}
		dbName := os.Getenv("DB_NAME")
		if dbName == "" {
			dbName = "nepalibazzar_db"
		}

		// SSL mode: disable for local, require for production Cloud SQL
		sslMode := os.Getenv("DB_SSL_MODE")
		if sslMode == "" {
			// Auto-detect: require SSL for cloud hosts
			if dbHost != "localhost" && dbHost != "127.0.0.1" {
				sslMode = "require"
				log.Println("🔒 SSL mode: require (detected Cloud SQL host)")
			} else {
				sslMode = "disable"
				log.Println("📱 SSL mode: disable (local development)")
			}
		}

		dbURL = fmt.Sprintf("postgres://%s:%s@%s:%s/%s?sslmode=%s",
			dbUser, dbPassword, dbHost, dbPort, dbName, sslMode)

		log.Printf("📍 Database host: %s", dbHost)
		log.Printf("📊 Database name: %s", dbName)
		log.Printf("👤 Database user: %s", dbUser)
	} else {
		log.Println("🔗 Using DATABASE_URL from environment")
	}

	var err error
	DB, err = sql.Open("postgres", dbURL)
	if err != nil {
		log.Printf("❌ Error opening database: %v", err)
		return err
	}

	// Test the connection
	err = DB.Ping()
	if err != nil {
		log.Printf("❌ Error connecting to database: %v", err)
		log.Println("\n⚠️  Connection failed. Possible causes:")
		log.Println("   • Cloud SQL Proxy not running (if using proxy)")
		log.Println("   • Database credentials incorrect")
		log.Println("   • Database host unreachable")
		log.Println("   • Firewall blocking connection")
		log.Println("   • Database instance not ready yet")
		return err
	}

	// Set connection pool settings
	DB.SetMaxOpenConns(25)
	DB.SetMaxIdleConns(5)

	log.Println("\n✅ Database connection established successfully")
	log.Println("   • Max open connections: 25")
	log.Println("   • Max idle connections: 5")
	return nil
}

// CloseDB closes the database connection
func CloseDB() error {
	if DB != nil {
		return DB.Close()
	}
	return nil
}

// RunMigrations runs all pending migrations
func RunMigrations() error {
	if DB == nil {
		return fmt.Errorf("database not initialized")
	}

	log.Println("\n🔄 Running database migrations...")

	// Get working directory
	wd, err := os.Getwd()
	if err != nil {
		log.Printf("⚠️  Could not determine working directory: %v", err)
		wd = "."
	}

	// Migrations are expected to be in ./migrations or ../migrations
	migrationDirs := []string{
		filepath.Join(wd, "migrations"),
		filepath.Join(wd, "../migrations"),
		"migrations",
	}

	var migrationsDir string
	for _, dir := range migrationDirs {
		if info, err := os.Stat(dir); err == nil && info.IsDir() {
			migrationsDir = dir
			log.Printf("   Found migrations directory: %s", migrationsDir)
			break
		}
	}

	if migrationsDir == "" {
		log.Println("     ⚠️  Could not find migrations directory")
		return nil // Don't fail - continue without migrations
	}

	// Read and execute migration files in order
	migrations := []string{
		"001_initial_schema.sql",
		"002_category_system.sql",
		"002_admin_management.sql",
		"005_seed_categories.sql",
		"006_seed_products.sql",
		"007_add_product_discounts.sql",
		"008_insert_nepali_bazzar.sql",
	}

	successCount := 0
	for _, migration := range migrations {
		migrationPath := filepath.Join(migrationsDir, migration)
		log.Printf("  📄 %s", migration)

		content, err := os.ReadFile(migrationPath)
		if err != nil {
			log.Printf("     ⚠️  Could not read migration file: %v (skipping)", err)
			continue
		}

		_, err = DB.Exec(string(content))
		if err != nil {
			log.Printf("     ⚠️  Error executing: %v (may already be applied)", err)
			// Continue despite errors - migrations might be idempotent
			continue
		}
		successCount++
		log.Printf("     ✓ Applied")
	}

	log.Printf("\n✅ Migrations completed (%d/%d files processed)", successCount, len(migrations))
	return nil
}
