# PowerShell Deployment Script for Nepali Bazzar
# This provides better error handling and modern syntax than batch files

param(
    [string]$ProjectId = "nepalibazzar-yorleek",
    [string]$Region = "asia-south1",
    [switch]$SkipBackend,
    [switch]$SkipFrontend,
    [switch]$SkipMigrations,
    [switch]$SkipSeed,
    [switch]$Help
)

if ($Help) {
    Write-Host "Usage: deploy_full_stack.ps1 [options]" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Options:" -ForegroundColor White
    Write-Host "  -ProjectId <id>     Google Cloud project ID"
    Write-Host "  -Region <region>    Deployment region"
    Write-Host "  -SkipBackend        Skip backend deployment"
    Write-Host "  -SkipFrontend       Skip frontend deployment"
    Write-Host "  -SkipMigrations     Skip database migrations"
    Write-Host "  -SkipSeed          Skip database seeding"
    Write-Host "  -Help              Show this help"
    exit 0
}

$BackendService = "nepalibazzar-yorleek-api"
$AdminAppTarget = "admin-app"

Write-Host "=== Nepali Bazzar Full Stack Deployment (PowerShell) ===" -ForegroundColor Cyan
Write-Host "Project ID: $ProjectId" -ForegroundColor White
Write-Host "Region: $Region" -ForegroundColor White
Write-Host ""

# Function to check command existence
function Test-Command($Command) {
    try {
        Get-Command $Command -ErrorAction Stop | Out-Null
        return $true
    } catch {
        return $false
    }
}

# Check prerequisites  
Write-Host "Checking prerequisites..." -ForegroundColor Green

$missingTools = @()
if (!(Test-Command "gcloud")) { $missingTools += "gcloud CLI" }
if (!(Test-Command "firebase")) { $missingTools += "firebase CLI" }
if (!(Test-Command "flutter")) { $missingTools += "flutter SDK" }
if (!(Test-Command "docker")) { $missingTools += "docker" }

if ($missingTools.Count -gt 0) {
    Write-Host "ERROR: Missing required tools: $($missingTools -join ', ')" -ForegroundColor Red
    Write-Host "Please install the missing tools and try again." -ForegroundColor Red
    exit 1
}

Write-Host "    All prerequisites met" -ForegroundColor Gray

# Set project context
Write-Host "Setting project context..." -ForegroundColor Green
gcloud config set project $ProjectId
firebase use $ProjectId

# Deploy backend
if (!$SkipBackend) {
    Write-Host "Building and deploying backend..." -ForegroundColor Green
    
    Push-Location "backend"
    
    Write-Host "    Building Docker image..." -ForegroundColor Gray
    docker build -t "gcr.io/$ProjectId/${BackendService}:latest" .
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: Docker build failed" -ForegroundColor Red
        Pop-Location
        exit 1
    }
    
    Write-Host "    Pushing to Container Registry..." -ForegroundColor Gray
    docker push "gcr.io/$ProjectId/${BackendService}:latest"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: Docker push failed" -ForegroundColor Red
        Pop-Location
        exit 1
    }
    
    Write-Host "    Deploying to Cloud Run..." -ForegroundColor Gray
    $envVars = "ENVIRONMENT=production,PORT=8080,PROJECT_ID=$ProjectId,REGION=$Region"
    gcloud run deploy $BackendService `
        --image "gcr.io/$ProjectId/${BackendService}:latest" `
        --platform managed `
        --region $Region `
        --allow-unauthenticated `
        --memory 512Mi `
        --cpu 1 `
        --timeout 300 `
        --max-instances 10 `
        --set-env-vars=$envVars `
        --quiet
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: Cloud Run deployment failed" -ForegroundColor Red
        Pop-Location
        exit 1
    }
    
    # Get backend URL
    $BackendUrl = gcloud run services describe $BackendService --platform managed --region $Region --format "value(status.url)"
    Write-Host "    Backend deployed to: $BackendUrl" -ForegroundColor Gray
    
    Pop-Location
}

# Setup database
if (!$SkipMigrations) {
    Write-Host "Setting up database..." -ForegroundColor Green
    
    Write-Host "    Enabling Firestore..." -ForegroundColor Gray
    gcloud firestore databases create --region=$Region --quiet
    
    Write-Host "    Deploying Firestore security rules..." -ForegroundColor Gray
    firebase deploy --only firestore:rules --project $ProjectId
}

# Deploy frontend
if (!$SkipFrontend) {
    Write-Host "Building and deploying frontend..." -ForegroundColor Green
    
    Push-Location "frontend\admin_app"
    
    Write-Host "    Installing Flutter dependencies..." -ForegroundColor Gray
    flutter pub get
    
    Write-Host "    Building Flutter web app..." -ForegroundColor Gray
    flutter build web --release
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: Flutter build failed" -ForegroundColor Red
        Pop-Location
        exit 1
    }
    
    Pop-Location
    
    Write-Host "    Deploying to Firebase Hosting..." -ForegroundColor Gray
    firebase deploy --only "hosting:$AdminAppTarget" --project $ProjectId
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: Firebase deployment failed" -ForegroundColor Red
        exit 1
    }
    
    $FrontendUrl = "https://$AdminAppTarget-$ProjectId.web.app"
    Write-Host "    Frontend deployed to: $FrontendUrl" -ForegroundColor Gray
    
    # Configure CORS if backend was deployed
    if (!$SkipBackend -and $BackendUrl) {
        Write-Host "Setting up CORS..." -ForegroundColor Green
        $corsOrigins = "$FrontendUrl,http://localhost:3000"
        gcloud run services update $BackendService `
            --platform managed `
            --region $Region `
            --set-env-vars="CORS_ALLOWED_ORIGINS=$corsOrigins" `
            --quiet
        Write-Host "    CORS configured for: $FrontendUrl" -ForegroundColor Gray
    }
}

# Database seeding
if (!$SkipSeed) {
    Write-Host "Database seeding..." -ForegroundColor Green
    if ($BackendUrl) {
        Write-Host "    To seed database, run: .\seed_database.ps1 -ApiUrl $BackendUrl/api/v1" -ForegroundColor Gray
    } else {
        Write-Host "    To seed database, run: .\seed_database.ps1" -ForegroundColor Gray
    }
}

# Show summary
Write-Host ""
Write-Host "Deployment Summary" -ForegroundColor Green
Write-Host ""
if ($BackendUrl) {
    Write-Host "Backend URL: $BackendUrl" -ForegroundColor White
    Write-Host "API Health: $BackendUrl/health" -ForegroundColor White
}
if ($FrontendUrl) {
    Write-Host "Frontend URL: $FrontendUrl" -ForegroundColor White
}
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Test the deployed applications"
Write-Host "2. Run database seeding script"
Write-Host "3. Set up monitoring and logging"
Write-Host "4. Configure custom domains (optional)"
Write-Host ""
Write-Host "Deployment completed successfully!" -ForegroundColor Green

Read-Host "Press Enter to continue"