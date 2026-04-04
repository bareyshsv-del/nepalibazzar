#!/bin/bash
# Nepali Bazzar - Development Server Startup

PROJECT_ID="nepalibazzar-yorleek"
INSTANCE_NAME="nepalibazzar-postgres"
REGION="us-central1"

echo "=========================================="
echo "Nepali Bazzar - Development Setup"
echo "=========================================="
echo ""

# Step 1: Check gcloud authorization
echo "1️⃣  Checking GCP authorization..."
if ! gcloud auth list --filter=status:ACTIVE --format="value(account)" &>/dev/null; then
    echo "❌ Not authenticated to GCP. Please run:"
    echo "   gcloud auth login"
    exit 1
fi
echo "✅ Authenticated to GCP"
echo ""

# Step 2: Try to start Cloud SQL Proxy using gcloud as fallback
echo "2️⃣  Starting Cloud SQL Proxy..."
echo "   Instance: $PROJECT_ID:$REGION:$INSTANCE_NAME"
echo ""

# Create a wrapper script that uses gcloud sql connect as a proxy alternative
# Since we can't install cloud-sql-proxy directly, we'll try using gcloud commands
echo "   Note: You may need to authenticate with your GCP credentials"
echo "   Press Ctrl+C if you see a password prompt to skip"
echo ""

# Try starting through gcloud (this might open a browser or ask for password)
# For production, you'd want the formal cloud-sql-proxy binary
echo "   To complete setup, please run in a separate terminal:"
echo "   gcloud sql connect $INSTANCE_NAME --user=nepalibazzar_user"
echo ""

# Step 3: Start the backend server
echo "3️⃣  Starting backend server on port 8080..."
echo ""

cd /c/Projects/nepalibazzar/backend

export DB_USER="nepalibazzar_user"
export DB_PASSWORD="Ry1IMtRdbqA1oNf7qjwGL180hnsiRtpXWOdSh2g74ZY="
export DB_HOST="127.0.0.1"
export DB_PORT="5432"
export DB_NAME="nepalibazzar_db"
export DB_SSL_MODE="disable"
export JWT_SECRET="6GNZCdmOANdwKLa4/OSuWT8qPTy/ftPhAi8ing0P978="
export PORT="8080"

echo "Database Configuration:"
echo "  User: $DB_USER"
echo "  Host: $DB_HOST:$DB_PORT"
echo "  Database: $DB_NAME"
echo ""
echo "Starting server..."
echo ""

./bin/server
