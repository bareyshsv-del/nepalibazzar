#!/bin/bash
# Check if sellers exist in the database

export DB_USER="nepalibazzar_user"
export DB_PASSWORD="Ry1IMtRdbqA1oNf7qjwGL180hnsiRtpXWOdSh2g74ZY="
export DB_HOST="127.0.0.1"
export DB_PORT="5432"
export DB_NAME="nepalibazzar_db"

echo "Checking sellers in database..."
echo "Connection: postgres://$DB_USER@$DB_HOST:$DB_PORT/$DB_NAME"
echo ""

# Use psql if available, otherwise show instructions
if command -v psql &> /dev/null; then
    PGPASSWORD="$DB_PASSWORD" psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" <<EOF
SELECT id, business_name, is_active, created_at FROM sellers ORDER BY created_at DESC LIMIT 10;
EOF
else
    echo "psql not found. Running simple Go query tool instead..."
    cd /c/Projects/nepalibazzar/backend && go run cmd/debug/main.go
fi
