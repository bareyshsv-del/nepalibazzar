#!/bin/bash
# Start backend server with GCP Cloud SQL environment variables

cd /c/Projects/nepalibazzar/backend

# Set environment variables for GCP Cloud SQL
export DB_USER="nepalibazzar_user"
export DB_PASSWORD="Ry1IMtRdbqA1oNf7qjwGL180hnsiRtpXWOdSh2g74ZY="
export DB_HOST="127.0.0.1"
export DB_PORT="5432"
export DB_NAME="nepalibazzar_db"
export DB_SSL_MODE="disable"
export JWT_SECRET="6GNZCdmOANdwKLa4/OSuWT8qPTy/ftPhAi8ing0P978="
export PORT="8080"

echo "🚀 Starting Nepali Bazzar Backend Server"
echo "   Database: $DB_USER@$DB_HOST:$DB_PORT/$DB_NAME"
echo "   Port: $PORT"
echo ""

# Run the server
./bin/server
