# Category Seed Data - Windows Setup Script
# This script loads the category seed data into PostgreSQL

param(
    [string]$DbHost = "localhost",
    [string]$DbPort = "5432",
    [string]$DbName = "nepali_bazzar",
    [string]$DbUser = "postgres",
    [string]$DbPassword = ""
)

Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Nepali Bazzar - Category Seeding" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Configuration
$migrationsDir = "backend\migrations"
$seedFile = "backend\seeds\categories_seed.json"

Write-Host "📋 Configuration:" -ForegroundColor Yellow
Write-Host "  Host: $DbHost"
Write-Host "  Port: $DbPort"
Write-Host "  Database: $DbName"
Write-Host "  User: $DbUser"
Write-Host ""

# Check if seed file exists
if (-not (Test-Path $seedFile)) {
    Write-Host "❌ Error: Seed file not found at $seedFile" -ForegroundColor Red
    exit 1
}

Write-Host "✓ Seed file found" -ForegroundColor Green

# Check if migrations exist
if (-not (Test-Path $migrationsDir)) {
    Write-Host "❌ Error: Migrations directory not found at $migrationsDir" -ForegroundColor Red
    exit 1
}

Write-Host "✓ Migrations directory found" -ForegroundColor Green
Write-Host ""

Write-Host "🔄 Running seed migration..." -ForegroundColor Yellow
Write-Host ""

# Build psql connection string
$psqlArgs = @(
    "-h", $DbHost,
    "-p", $DbPort,
    "-d", $DbName,
    "-U", $DbUser,
    "-f", "$migrationsDir\005_seed_categories.sql"
)

# Add password if provided
if ($DbPassword) {
    $env:PGPASSWORD = $DbPassword
}

# Run the seed migration
try {
    psql @psqlArgs
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "✓ Seed migration completed successfully" -ForegroundColor Green
    } else {
        Write-Host ""
        Write-Host "❌ Seed migration failed with exit code $LASTEXITCODE" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host ""
    Write-Host "❌ Error running seed migration: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "📊 Verifying seed data..." -ForegroundColor Yellow
Write-Host ""

# Count total categories
$totalQuery = "SELECT COUNT(*) FROM categories;"
$psqlVerifyArgs = @(
    "-h", $DbHost,
    "-p", $DbPort,
    "-d", $DbName,
    "-U", $DbUser,
    "-t",
    "-c", $totalQuery
)

$total = psql @psqlVerifyArgs
Write-Host "  Total categories: $total"

# Count by level
$levelQuery = "SELECT 'Level ' || level || ': ' || COUNT(*) FROM categories GROUP BY level ORDER BY level;"
$levelResults = psql @psqlVerifyArgs -c $levelQuery
$levelResults | ForEach-Object { Write-Host "  $_" }

Write-Host ""

# Check for orphaned categories
$orphanedQuery = @"
SELECT COUNT(*) FROM categories 
WHERE parent_id IS NOT NULL 
  AND parent_id NOT IN (SELECT id FROM categories);
"@

$orphaned = psql @psqlVerifyArgs -c $orphanedQuery

if ([int]$orphaned -eq 0) {
    Write-Host "✓ No orphaned categories found" -ForegroundColor Green
} else {
    Write-Host "⚠️  Warning: Found $orphaned orphaned categories" -ForegroundColor Yellow
}

# Check for duplicate slugs
$duplicateQuery = @"
SELECT COUNT(*) FROM (
    SELECT slug FROM categories 
    GROUP BY slug HAVING COUNT(*) > 1
) t;
"@

$duplicates = psql @psqlVerifyArgs -c $duplicateQuery

if ([int]$duplicates -eq 0) {
    Write-Host "✓ All category slugs are unique" -ForegroundColor Green
} else {
    Write-Host "⚠️  Warning: Found $duplicates duplicate slugs" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "✅ Seeding completed successfully!" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "💡 Next steps:" -ForegroundColor Yellow
Write-Host "   1. Start your application: go run cmd\server\main.go"
Write-Host "   2. Test category endpoints in admin app"
Write-Host "   3. Verify category tree loads in UI"
Write-Host ""

# Clean up
if ($DbPassword) {
    Remove-Item env:PGPASSWORD
}
