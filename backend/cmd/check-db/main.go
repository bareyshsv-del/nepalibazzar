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

	// Check admin_users table
	rows, err := db.Query("SELECT id, user_id, status FROM admin_users LIMIT 5")
	if err != nil {
		fmt.Println("Error querying admin_users:", err)
		return
	}
	defer rows.Close()

	fmt.Println("\n=== Admin Users ===")
	for rows.Next() {
		var id, userID, status string
		err := rows.Scan(&id, &userID, &status)
		if err != nil {
			fmt.Println("Scan error:", err)
			continue
		}
		fmt.Printf("ID: %s, UserID: %s, Status: %s\n", id, userID, status)
	}

	// Check users table
	rows, err = db.Query("SELECT id, email, password_hash, role FROM users LIMIT 5")
	if err != nil {
		fmt.Println("Error querying users:", err)
		return
	}
	defer rows.Close()

	fmt.Println("\n=== Users ===")
	for rows.Next() {
		var id, email, passwordHash, role string
		err := rows.Scan(&id, &email, &passwordHash, &role)
		if err != nil {
			fmt.Println("Scan error:", err)
			continue
		}
		fmt.Printf("ID: %s, Email: %s, Role: %s, PasswordHash: %s...\n", id, email, role, passwordHash[:20])
	}
}
