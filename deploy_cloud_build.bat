@echo off
REM Cloud Build Deployment for Windows (No Local Docker Required)

setlocal enabledelayedexpansion

set "PROJECT_ID=nepalibazzar-yorleek"
set "REGION=asia-south1"
set "BACKEND_SERVICE=nepalibazzar-yorleek-api"

echo === Nepali Bazzar Cloud Build Deployment ===
echo Project ID: %PROJECT_ID%
echo Region: %REGION%
echo.

echo ^>^>^> Checking prerequisites...
where gcloud >nul 2>&1 || (echo ERROR: gcloud CLI required & pause & exit /b 1)
where firebase >nul 2>&1 || (echo ERROR: firebase CLI required & pause & exit /b 1)
where flutter >nul 2>&1 || (echo ERROR: flutter required & pause & exit /b 1)
echo     All prerequisites met

echo ^>^>^> Setting project context...
gcloud config set project %PROJECT_ID%
firebase use %PROJECT_ID%

echo ^>^>^> Enabling required APIs...
gcloud services enable cloudbuild.googleapis.com
gcloud services enable run.googleapis.com  
gcloud services enable containerregistry.googleapis.com

echo ^>^>^> Building and deploying backend with Cloud Build...
cd backend

echo     Submitting to Cloud Build...
gcloud builds submit ^
    --tag gcr.io/%PROJECT_ID%/%BACKEND_SERVICE%:latest ^
    --timeout=20m .

if errorlevel 1 (
    echo ERROR: Cloud Build failed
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

echo ^>^>^> Setting up database...
gcloud firestore databases create --region=%REGION% --quiet
firebase deploy --only firestore:rules --project %PROJECT_ID%

echo ^>^>^> Building and deploying frontend...
cd frontend\admin_app
flutter pub get
flutter build web --release
cd ..\..

firebase deploy --only hosting:admin-app --project %PROJECT_ID%

set "FRONTEND_URL=https://admin-app-%PROJECT_ID%.web.app"
echo     Frontend deployed to: %FRONTEND_URL%

echo ^>^>^> Configuring CORS...
gcloud run services update %BACKEND_SERVICE% ^
    --platform managed ^
    --region %REGION% ^
    --set-env-vars="CORS_ALLOWED_ORIGINS=%FRONTEND_URL%,http://localhost:3000" ^
    --quiet

echo.
echo ^>^>^> Deployment Summary
echo Backend URL: %BACKEND_URL%
echo Frontend URL: %FRONTEND_URL%
echo API Health: %BACKEND_URL%/health
echo.
echo Next steps:
echo 1. Run: seed_database.bat --api-url %BACKEND_URL%/api/v1
echo 2. Visit: %FRONTEND_URL%
echo.
echo Deployment completed successfully!

endlocal
pause