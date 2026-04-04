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

	// Get column info for admin_users
	rows, err := db.Query(`
		SELECT column_name, data_type, is_nullable
		FROM information_schema.columns
		WHERE table_name = 'admin_users'
		ORDER BY ordinal_position
	`)
	if err != nil {
		panic(err)
	}
	defer rows.Close()

	fmt.Println("\n=== admin_users columns ===")
	for rows.Next() {
		var colName, dataType, isNullable string
		err := rows.Scan(&colName, &dataType, &isNullable)
		if err != nil {
			panic(err)
		}
		fmt.Printf("%s (%s, nullable=%s)\n", colName, dataType, isNullable)
	}
}
