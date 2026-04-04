@echo off
REM Full Stack Deployment Batch Script for Nepali Bazzar (Windows)
REM This is a Windows batch version of the bash deployment script

setlocal enabledelayedexpansion

REM Configuration
set "PROJECT_ID=nepalibazzar-yorleek"
set "REGION=asia-south1"
set "BACKEND_SERVICE=nepalibazzar-yorleek-api"
set "ADMIN_APP_TARGET=admin-app"

echo === Nepali Bazzar Full Stack Deployment (Windows) ===
echo Project ID: %PROJECT_ID%
echo Region: %REGION%
echo.

REM Check prerequisites
echo ^>^>^> Checking prerequisites...

where gcloud >nul 2>&1
if errorlevel 1 (
    echo ERROR: gcloud CLI not found. Install Google Cloud SDK
    pause
    exit /b 1
)

where firebase >nul 2>&1
if errorlevel 1 (
    echo ERROR: firebase CLI not found. Install with: npm install -g firebase-tools
    pause
    exit /b 1
)

where flutter >nul 2>&1
if errorlevel 1 (
    echo ERROR: flutter not found. Install Flutter SDK
    pause
    exit /b 1
)

where docker >nul 2>&1
if errorlevel 1 (
    echo ERROR: docker not found. Install Docker Desktop
    pause
    exit /b 1
)

echo     All prerequisites met
echo.

REM Set project context
echo ^>^>^> Setting project context...
gcloud config set project %PROJECT_ID%
firebase use %PROJECT_ID%

REM Deploy backend
echo ^>^>^> Building and deploying backend...
cd backend

echo     Building Docker image...
docker build -t gcr.io/%PROJECT_ID%/%BACKEND_SERVICE%:latest .
if errorlevel 1 (
    echo ERROR: Docker build failed
    pause
    exit /b 1
)

echo     Pushing to Container Registry...
docker push gcr.io/%PROJECT_ID%/%BACKEND_SERVICE%:latest
if errorlevel 1 (
    echo ERROR: Docker push failed
    pause
    exit /b 1
)

echo     Deploying to Cloud Run...
gcloud run deploy %BACKEND_SERVICE% ^
    --image gcr.io/%PROJECT_ID%/%BACKEND_SERVICE%:latest ^
    --platform managed ^
    --region %REGION% ^
    --allow-unauthenticated ^
    --memory 512Mi ^
    --cpu 1 ^
    --timeout 300 ^
    --max-instances 10 ^
    --set-env-vars="ENVIRONMENT=production,PORT=8080,PROJECT_ID=%PROJECT_ID%,REGION=%REGION%" ^
    --quiet

if errorlevel 1 (
    echo ERROR: Cloud Run deployment failed
    pause
    exit /b 1
)

echo     Getting backend URL...
for /f "tokens=*" %%i in ('gcloud run services describe %BACKEND_SERVICE% --platform managed --region %REGION% --format "value(status.url)"') do set BACKEND_URL=%%i
echo     Backend deployed to: %BACKEND_URL%

cd ..

REM Setup database
echo ^>^>^> Setting up database...
echo     Enabling Firestore...
gcloud firestore databases create --region=%REGION% --quiet

echo     Deploying Firestore security rules...
firebase deploy --only firestore:rules --project %PROJECT_ID%

REM Deploy frontend
echo ^>^>^> Building and deploying frontend...
cd frontend\admin_app

echo     Installing Flutter dependencies...
flutter pub get

echo     Building Flutter web app...
flutter build web --release
if errorlevel 1 (
    echo ERROR: Flutter build failed
    pause
    exit /b 1
)

cd ..\..

echo     Deploying to Firebase Hosting...
firebase deploy --only hosting:%ADMIN_APP_TARGET% --project %PROJECT_ID%
if errorlevel 1 (
    echo ERROR: Firebase deployment failed
    pause
    exit /b 1
)

set "FRONTEND_URL=https://%ADMIN_APP_TARGET%-%PROJECT_ID%.web.app"
echo     Frontend deployed to: %FRONTEND_URL%

REM Configure CORS
if defined BACKEND_URL (
    echo ^>^>^> Setting up CORS...
    gcloud run services update %BACKEND_SERVICE% ^
        --platform managed ^
        --region %REGION% ^
        --set-env-vars="CORS_ALLOWED_ORIGINS=%FRONTEND_URL%,http://localhost:3000" ^
        --quiet
    echo     CORS configured for: %FRONTEND_URL%
)

REM Seed database
echo ^>^>^> Database seeding...
if defined BACKEND_URL (
    echo     To seed database, run: seed_database.bat --api-url %BACKEND_URL%/api/v1
) else (
    echo     To seed database, run: seed_database.bat
)

REM Show summary
echo.
echo ^>^>^> Deployment Summary
echo.
if defined BACKEND_URL echo Backend URL: %BACKEND_URL%
if defined BACKEND_URL echo API Health: %BACKEND_URL%/health
if defined FRONTEND_URL echo Frontend URL: %FRONTEND_URL%
echo.
echo Next steps:
echo 1. Test the deployed applications
echo 2. Run database seeding: seed_database.bat
echo 3. Set up monitoring and logging
echo 4. Configure custom domains (optional)
echo.
echo Deployment completed successfully!

endlocal
pause