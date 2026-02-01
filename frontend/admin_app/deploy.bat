@echo off
REM Firebase Deployment Script for nepalibazzar-yorleek Admin App (Windows)

setlocal enabledelayedexpansion

echo.
echo 🚀 Starting nepalibazzar-yorleek Admin App Firebase Deployment...
echo ===========================================================

REM Step 1: Check Firebase CLI
echo ✓ Checking Firebase CLI...
where firebase >nul 2>nul
if errorlevel 1 (
    echo ❌ Firebase CLI not found. Installing...
    npm install -g firebase-tools
)

REM Step 2: Build Flutter Web
echo ✓ Building Flutter web app...
call flutter clean
call flutter pub get
call flutter build web --release

if errorlevel 1 (
    echo ❌ Build failed!
    exit /b 1
)

REM Step 3: Deploy to Firebase
echo ✓ Deploying to Firebase Hosting...
call firebase deploy --only hosting

if errorlevel 1 (
    echo ❌ Deployment failed!
    exit /b 1
)

echo.
echo ✅ Deployment Complete!
echo ===========================================================
echo Your app is now live at: https://nepalibazzar-yorleek-yorleek.web.app
echo ===========================================================

pause
