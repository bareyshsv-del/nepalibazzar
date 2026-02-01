#!/bin/bash
# Category Seed Data - Quick Setup Script
# This script loads the category seed data into PostgreSQL

set -e

echo "======================================"
echo "Nepali Bazzar - Category Seeding"
echo "======================================"
echo ""

# Configuration
DB_HOST=${DB_HOST:-localhost}
DB_PORT=${DB_PORT:-5432}
DB_NAME=${DB_NAME:-nepali_bazzar}
DB_USER=${DB_USER:-postgres}
MIGRATIONS_DIR="backend/migrations"
SEED_FILE="backend/seeds/categories_seed.json"

echo "📋 Configuration:"
echo "  Host: $DB_HOST"
echo "  Port: $DB_PORT"
echo "  Database: $DB_NAME"
echo "  User: $DB_USER"
echo ""

# Check if seed file exists
if [ ! -f "$SEED_FILE" ]; then
    echo "❌ Error: Seed file not found at $SEED_FILE"
    exit 1
fi

echo "✓ Seed file found"

# Check if migrations exist
if [ ! -d "$MIGRATIONS_DIR" ]; then
    echo "❌ Error: Migrations directory not found at $MIGRATIONS_DIR"
    exit 1
fi

echo "✓ Migrations directory found"
echo ""

# Set PostgreSQL password if provided
if [ -n "$DB_PASSWORD" ]; then
    export PGPASSWORD=$DB_PASSWORD
fi

echo "🔄 Running seed migration..."
echo ""

# Run the seed migration
psql -h "$DB_HOST" -p "$DB_PORT" -d "$DB_NAME" -U "$DB_USER" -f "$MIGRATIONS_DIR/005_seed_categories.sql"

if [ $? -eq 0 ]; then
    echo ""
    echo "✓ Seed migration completed successfully"
else
    echo ""
    echo "❌ Seed migration failed"
    exit 1
fi

echo ""
echo "📊 Verifying seed data..."
echo ""

# Count total categories
TOTAL=$(psql -h "$DB_HOST" -p "$DB_PORT" -d "$DB_NAME" -U "$DB_USER" -t -c "SELECT COUNT(*) FROM categories;")
echo "  Total categories: $TOTAL"

# Count by level
psql -h "$DB_HOST" -p "$DB_PORT" -d "$DB_NAME" -U "$DB_USER" -t -c "
    SELECT 'Level ' || level || ': ' || COUNT(*) 
    FROM categories 
    GROUP BY level 
    ORDER BY level;
" | sed 's/^/  /'

echo ""

# Check for orphaned categories
ORPHANED=$(psql -h "$DB_HOST" -p "$DB_PORT" -d "$DB_NAME" -U "$DB_USER" -t -c "
    SELECT COUNT(*) FROM categories 
    WHERE parent_id IS NOT NULL 
      AND parent_id NOT IN (SELECT id FROM categories);
")

if [ "$ORPHANED" -eq 0 ]; then
    echo "✓ No orphaned categories found"
else
    echo "⚠️  Warning: Found $ORPHANED orphaned categories"
fi

# Check for duplicate slugs
DUPLICATES=$(psql -h "$DB_HOST" -p "$DB_PORT" -d "$DB_NAME" -U "$DB_USER" -t -c "
    SELECT COUNT(*) FROM (
        SELECT slug FROM categories 
        GROUP BY slug HAVING COUNT(*) > 1
    ) t;
")

if [ "$DUPLICATES" -eq 0 ]; then
    echo "✓ All category slugs are unique"
else
    echo "⚠️  Warning: Found $DUPLICATES duplicate slugs"
fi

echo ""
echo "======================================"
echo "✅ Seeding completed successfully!"
echo "======================================"
echo ""
echo "💡 Next steps:"
echo "   1. Start your application: go run cmd/server/main.go"
echo "   2. Test category endpoints in admin app"
echo "   3. Verify category tree loads in UI"
echo ""
