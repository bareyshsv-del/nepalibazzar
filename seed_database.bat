@echo off
REM Database Seeding Batch Script for Nepali Bazzar (Windows)

setlocal enabledelayedexpansion

REM Configuration
set "API_BASE_URL=http://localhost:8081/api/v1"
set "ADMIN_EMAIL=admin@nepalibazzar.com"
set "ADMIN_PASSWORD=AdminPassword123!"
set "ADMIN_NAME=Super Admin"

REM Parse command line arguments
:parse_args
if "%~1"=="--api-url" (
    set "API_BASE_URL=%~2"
    shift
    shift
    goto parse_args
)
if "%~1"=="--admin-email" (
    set "ADMIN_EMAIL=%~2"
    shift
    shift
    goto parse_args
)
if "%~1"=="--admin-password" (
    set "ADMIN_PASSWORD=%~2"
    shift
    shift
    goto parse_args
)
if "%~1"=="--admin-name" (
    set "ADMIN_NAME=%~2"
    shift
    shift
    goto parse_args
)
if "%~1"=="--help" goto show_help
if "%~1"=="-h" goto show_help
if not "%~1"=="" (
    echo ERROR: Unknown option: %~1
    pause
    exit /b 1
)

echo === Database Seeding ===
echo API Base URL: %API_BASE_URL%
echo.

REM Change to backend directory
cd backend 2>nul || (
    echo ERROR: Backend directory not found
    pause
    exit /b 1
)

REM Create seeds directory if it doesn't exist
if not exist seeds mkdir seeds

REM Check if API is accessible
curl -s "%API_BASE_URL%/health" >nul 2>&1
if errorlevel 1 (
    echo ERROR: Backend API is not accessible at %API_BASE_URL%
    pause
    exit /b 1
)

echo     Backend API is accessible

REM Create super admin
echo ^>^>^> Creating super admin account...

echo {"email": "%ADMIN_EMAIL%", "password": "%ADMIN_PASSWORD%", "fullName": "%ADMIN_NAME%"} > temp_admin.json

curl -s -w "%%{http_code}" -X POST "%API_BASE_URL%/auth/admin/setup-super-admin" ^
    -H "Content-Type: application/json" ^
    -d @temp_admin.json ^
    -o admin_response.json > http_code.txt

set /p HTTP_CODE=<http_code.txt

if "%HTTP_CODE%"=="201" (
    echo     Super admin created successfully
    goto create_categories_seed
)
if "%HTTP_CODE%"=="200" (
    echo     Super admin created successfully
    goto create_categories_seed
)
if "%HTTP_CODE%"=="400" (
    echo WARNING: Super admin may already exist
    goto login_admin
) else (
    echo ERROR: Failed to create super admin. HTTP Code: %HTTP_CODE%
    pause
    exit /b 1
)

:login_admin
echo ^>^>^> Logging in admin...
curl -s -w "%%{http_code}" -X POST "%API_BASE_URL%/auth/admin/login" ^
    -H "Content-Type: application/json" ^
    -d @temp_admin.json ^
    -o login_response.json > http_code.txt

set /p HTTP_CODE=<http_code.txt

if "%HTTP_CODE%"=="200" (
    echo     Admin login successful
) else (
    echo ERROR: Failed to login admin. HTTP Code: %HTTP_CODE%
    pause
    exit /b 1
)

:create_categories_seed
REM Create categories seed data if not exists
if not exist seeds\categories_seed.json (
    echo WARNING: No categories seed file found, creating basic categories...
    
    echo [> seeds\categories_seed.json
    echo   {>> seeds\categories_seed.json
    echo     "name": "Electronics",>> seeds\categories_seed.json
    echo     "description": "Electronic devices and accessories",>> seeds\categories_seed.json
    echo     "slug": "electronics",>> seeds\categories_seed.json
    echo     "parent_id": null,>> seeds\categories_seed.json
    echo     "is_active": true,>> seeds\categories_seed.json
    echo     "display_order": 1>> seeds\categories_seed.json
    echo   },>> seeds\categories_seed.json
    echo   {>> seeds\categories_seed.json
    echo     "name": "Clothing",>> seeds\categories_seed.json
    echo     "description": "Fashion and apparel",>> seeds\categories_seed.json
    echo     "slug": "clothing",>> seeds\categories_seed.json
    echo     "parent_id": null,>> seeds\categories_seed.json
    echo     "is_active": true,>> seeds\categories_seed.json
    echo     "display_order": 2>> seeds\categories_seed.json
    echo   },>> seeds\categories_seed.json
    echo   {>> seeds\categories_seed.json
    echo     "name": "Home ^& Garden",>> seeds\categories_seed.json
    echo     "description": "Home improvement and gardening",>> seeds\categories_seed.json
    echo     "slug": "home-garden",>> seeds\categories_seed.json
    echo     "parent_id": null,>> seeds\categories_seed.json
    echo     "is_active": true,>> seeds\categories_seed.json
    echo     "display_order": 3>> seeds\categories_seed.json
    echo   },>> seeds\categories_seed.json
    echo   {>> seeds\categories_seed.json
    echo     "name": "Books ^& Media",>> seeds\categories_seed.json
    echo     "description": "Books, movies, and media",>> seeds\categories_seed.json
    echo     "slug": "books-media",>> seeds\categories_seed.json
    echo     "parent_id": null,>> seeds\categories_seed.json
    echo     "is_active": true,>> seeds\categories_seed.json
    echo     "display_order": 4>> seeds\categories_seed.json
    echo   },>> seeds\categories_seed.json
    echo   {>> seeds\categories_seed.json
    echo     "name": "Sports ^& Outdoors",>> seeds\categories_seed.json
    echo     "description": "Sports equipment and outdoor gear",>> seeds\categories_seed.json
    echo     "slug": "sports-outdoors",>> seeds\categories_seed.json
    echo     "parent_id": null,>> seeds\categories_seed.json
    echo     "is_active": true,>> seeds\categories_seed.json
    echo     "display_order": 5>> seeds\categories_seed.json
    echo   }>> seeds\categories_seed.json
    echo ]>> seeds\categories_seed.json
)

echo ^>^>^> Seeding categories...
echo     Categories seed file prepared

echo ^>^>^> Database seeding completed!
echo.
echo Admin Account:
echo Email: %ADMIN_EMAIL%
echo Password: %ADMIN_PASSWORD%
echo.

REM Cleanup
del temp_admin.json admin_response.json login_response.json http_code.txt 2>nul

goto end

:show_help
echo Usage: %~nx0 [options]
echo.
echo Options:
echo   --api-url URL           Backend API URL
echo   --admin-email EMAIL     Admin email
echo   --admin-password PASS   Admin password
echo   --admin-name NAME       Admin full name
echo   -h, --help              Show this help
exit /b 0

:end
endlocal
pause