package main

import (
	"fmt"
	"log"
	"os"

	"nepalibazzar-yorleek/internal/infrastructure/auth"
	"nepalibazzar-yorleek/internal/infrastructure/database"
)

func main() {
	// Initialize database
	if err := database.InitDB(); err != nil {
		log.Fatalf("❌ Failed to initialize database: %v", err)
	}
	defer database.CloseDB()

	newPassword := "AdminPassword123!"
	if len(os.Args) > 1 {
		newPassword = os.Args[1]
	}

	fmt.Printf("🔐 Resetting admin password...\n")
	fmt.Printf("📧 Email: admin@nepalibazzar.com\n")
	fmt.Printf("🔑 New Password: %s\n\n", newPassword)

	// Hash the new password
	fmt.Println("⏳ Generating bcrypt hash...")
	passwordHash, err := auth.HashPassword(newPassword)
	if err != nil {
		log.Fatalf("❌ Failed to hash password: %v", err)
	}

	fmt.Printf("✅ Hash generated: %s\n\n", passwordHash)

	// Check if admin exists first
	var adminCount int
	err = database.DB.QueryRow(`
		SELECT COUNT(*) FROM users WHERE email = $1
	`, "admin@nepalibazzar.com").Scan(&adminCount)

	if err != nil {
		log.Fatalf("❌ Failed to check admin existence: %v", err)
	}

	if adminCount == 0 {
		fmt.Println("❌ Admin user not found with email: admin@nepalibazzar.com")
		os.Exit(1)
	}

	fmt.Println("✅ Admin user found, updating password...")

	// Update the admin password
	result, err := database.DB.Exec(`
		UPDATE users 
		SET password_hash = $1, updated_at = NOW()
		WHERE email = $2
	`, passwordHash, "admin@nepalibazzar.com")

	if err != nil {
		log.Fatalf("❌ Failed to execute update: %v", err)
	}

	rowsAffected, err := result.RowsAffected()
	if err != nil {
		log.Fatalf("❌ Failed to check rows affected: %v", err)
	}

	if rowsAffected == 0 {
		fmt.Println("❌ No rows updated - admin user not found")
		os.Exit(1)
	}

	fmt.Printf("✅ Password updated for %d admin user(s)\n\n", rowsAffected)
	fmt.Println("=================================")
	fmt.Println("Admin Login Credentials:")
	fmt.Println("=================================")
	fmt.Printf("Email:    admin@nepalibazzar.com\n")
	fmt.Printf("Password: %s\n", newPassword)
	fmt.Println("=================================")
}
