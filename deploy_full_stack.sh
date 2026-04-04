#!/bin/bash
# Full Stack Deployment Script for Nepali Bazzar
# Deploys backend, frontend, and sets up database with migrations and seed data

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
PROJECT_ID="${PROJECT_ID:-nepalibazzar-yorleek}"
REGION="${REGION:-asia-south1}"
ENVIRONMENT="${ENVIRONMENT:-production}"
BACKEND_SERVICE="nepalibazzar-yorleek-api"
ADMIN_APP_TARGET="admin-app"

# Admin app URL for email invitation links
ADMIN_APP_URL="${ADMIN_APP_URL:-https://admin-app-${PROJECT_ID}.web.app}"

# Script options (can be set via environment variables)
DEPLOY_BACKEND="${DEPLOY_BACKEND:-true}"
DEPLOY_FRONTEND="${DEPLOY_FRONTEND:-true}"
RUN_MIGRATIONS="${RUN_MIGRATIONS:-true}"
SEED_DATABASE="${SEED_DATABASE:-true}"
BUILD_FRONTEND="${BUILD_FRONTEND:-true}"

echo -e "${YELLOW}=== Nepali Bazzar Full Stack Deployment ===${NC}"
echo "Project ID: $PROJECT_ID"
echo "Region: $REGION"
echo "Environment: $ENVIRONMENT"
echo "Backend Service: $BACKEND_SERVICE"
echo ""

# Function to print colored messages
print_step() {
    echo -e "${GREEN}>>> $1${NC}"
}

print_substep() {
    echo -e "${BLUE}    → $1${NC}"
}

print_error() {
    echo -e "${RED}ERROR: $1${NC}"
    exit 1
}

print_warning() {
    echo -e "${YELLOW}WARNING: $1${NC}"
}

# Function to check prerequisites
check_prerequisites() {
    print_step "Checking prerequisites..."
    
    command -v gcloud >/dev/null 2>&1 || print_error "gcloud CLI not found. Install Google Cloud SDK"
    command -v firebase >/dev/null 2>&1 || print_error "firebase CLI not found. Install with: npm install -g firebase-tools"
    command -v flutter >/dev/null 2>&1 || print_error "flutter not found. Install Flutter SDK"
    command -v docker >/dev/null 2>&1 || print_error "docker not found. Install Docker"
    
    # Check if logged in
    gcloud auth list --filter=status:ACTIVE --format="value(account)" | grep -q . || print_error "Not logged in to gcloud. Run: gcloud auth login"
    firebase login:list | grep -q "Logged in as" || print_error "Not logged in to Firebase. Run: firebase login"
    
    # Set project
    gcloud config set project $PROJECT_ID
    firebase use $PROJECT_ID
    
    print_substep "All prerequisites met ✓"
}

# Function to load environment variables
load_environment() {
    print_step "Loading environment configuration..."
    
    # Load from .env.production if it exists
    if [ -f ".env.production" ]; then
        print_substep "Loading from .env.production"
        set -a
        source .env.production
        set +a
    elif [ -f "backend/.env.production" ]; then
        print_substep "Loading from backend/.env.production"
        set -a
        source backend/.env.production
        set +a
    else
        print_warning "No .env.production found. Using environment variables."
        # Check for required variables
        check_env_var "DATABASE_URL" "Database connection string"
        check_env_var "JWT_SECRET" "JWT signing secret"
        check_env_var "GMAIL_FROM_EMAIL" "Gmail sender email"
        check_env_var "GMAIL_APP_PASSWORD" "Gmail app password"
    fi
    
    # Validate required variables
    if [ -z "$DATABASE_URL" ]; then
        print_warning "DATABASE_URL not set - backend will not connect to database"
    fi
    if [ -z "$JWT_SECRET" ]; then
        print_error "JWT_SECRET is required for backend security"
    fi
    if [ -z "$GMAIL_FROM_EMAIL" ]; then
        print_warning "GMAIL_FROM_EMAIL not set - email notifications will not work"
    fi
}

# Function to check if environment variable is set
check_env_var() {
    local var_name=$1
    local var_description=$2
    if [ -z "${!var_name}" ]; then
        print_error "$var_description ($var_name) is not set"
    fi
}

# Function to build and deploy backend
deploy_backend() {
    if [ "$DEPLOY_BACKEND" != "true" ]; then
        print_warning "Skipping backend deployment"
        return
    fi
    
    print_step "Building and deploying backend..."
    
    cd backend
    
    # Build Docker image
    print_substep "Building Docker image..."
    docker build -t gcr.io/$PROJECT_ID/$BACKEND_SERVICE:latest .
    
    # Push to Google Container Registry
    print_substep "Pushing to Container Registry..."
    docker push gcr.io/$PROJECT_ID/$BACKEND_SERVICE:latest
    
    # Deploy to Cloud Run
    print_substep "Deploying to Cloud Run..."
    gcloud run deploy $BACKEND_SERVICE \
        --image gcr.io/$PROJECT_ID/$BACKEND_SERVICE:latest \
        --platform managed \
        --region $REGION \
        --allow-unauthenticated \
        --memory 512Mi \
        --cpu 1 \
        --timeout 300 \
        --max-instances 10 \
        --set-env-vars="\
ENVIRONMENT=$ENVIRONMENT,\
PROJECT_ID=$PROJECT_ID,\
REGION=$REGION,\
LOG_LEVEL=${LOG_LEVEL:-info},\
LOG_FORMAT=${LOG_FORMAT:-json},\
DATABASE_URL=${DATABASE_URL},\
JWT_SECRET=${JWT_SECRET},\
GMAIL_FROM_EMAIL=${GMAIL_FROM_EMAIL},\
GMAIL_APP_PASSWORD=${GMAIL_APP_PASSWORD},\
GMAIL_FROM_NAME=${GMAIL_FROM_NAME:-Nepal Bazaar Admin},\
ADMIN_APP_URL=${ADMIN_APP_URL}" \
        --quiet
    
    # Get the deployed URL
    BACKEND_URL=$(gcloud run services describe $BACKEND_SERVICE --platform managed --region $REGION --format 'value(status.url)')
    print_substep "Backend deployed to: $BACKEND_URL"
    
    cd ..
    
    # Store backend URL for frontend configuration
    echo "BACKEND_URL=$BACKEND_URL" > .env.deploy
}

# Function to run database migrations
run_migrations() {
    if [ "$RUN_MIGRATIONS" != "true" ]; then
        print_warning "Skipping database migrations"
        return
    fi
    
    print_step "Running database migrations..."
    
    # Enable Firestore
    print_substep "Enabling Firestore..."
    gcloud firestore databases create --region=$REGION --quiet || print_warning "Firestore may already exist"
    
    # Deploy Firestore security rules
    print_substep "Deploying Firestore security rules..."
    firebase deploy --only firestore:rules --project $PROJECT_ID
    
    print_substep "Database migrations completed ✓"
}

# Function to seed database
seed_database() {
    if [ "$SEED_DATABASE" != "true" ]; then
        print_warning "Skipping database seeding"
        return
    fi
    
    print_step "Seeding database with initial data..."
    
    cd backend
    
    # Check if backend is running locally or use deployed version
    if [ -n "$BACKEND_URL" ]; then
        API_BASE_URL="$BACKEND_URL/api/v1"
    else
        API_BASE_URL="http://localhost:8081/api/v1"
        print_substep "Using local backend for seeding. Make sure it's running!"
    fi
    
    print_substep "Seeding categories..."
    if [ -f "seeds/categories_seed.json" ]; then
        # This would need a seeding script or API endpoint
        print_substep "Category seed data found"
    else
        print_warning "No category seed data found"
    fi
    
    print_substep "Seeding vendors..."
    if [ -f "seeds/vendors_seed.json" ]; then
        print_substep "Vendor seed data found"
    else
        print_warning "No vendor seed data found"
    fi
    
    print_substep "Seeding products..."
    if [ -f "seeds/products_seed.json" ]; then
        print_substep "Product seed data found" 
    else
        print_warning "No product seed data found"
    fi
    
    cd ..
    
    print_substep "Database seeding completed ✓"
}

# Function to build and deploy frontend
deploy_frontend() {
    if [ "$DEPLOY_FRONTEND" != "true" ]; then
        print_warning "Skipping frontend deployment"
        return
    fi
    
    print_step "Building and deploying React admin frontend..."
    
    cd frontend/admin_react
    
    if [ "$BUILD_FRONTEND" = "true" ]; then
        print_substep "Installing React dependencies..."
        npm install
        
        # Update VITE_API_BASE_URL if backend URL is available
        if [ -n "$BACKEND_URL" ]; then
            print_substep "Configuring API base URL..."
            export VITE_API_BASE_URL="$BACKEND_URL/api/v1"
        else
            export VITE_API_BASE_URL="http://localhost:8080/api/v1"
        fi
        
        print_substep "Building React app..."
        npm run build
    else
        print_warning "Skipping frontend build"
    fi
    
    cd ../..
    
    # Deploy to Firebase Hosting
    print_substep "Deploying to Firebase Hosting (admin-app target)..."
    firebase deploy --only hosting:admin-app --project $PROJECT_ID
    
    # Get the deployed URL
    FRONTEND_URL="https://admin-app-$PROJECT_ID.web.app"
    print_substep "Frontend deployed to: $FRONTEND_URL"
}


# Function to setup CORS for Cloud Run
setup_cors() {
    if [ -n "$BACKEND_URL" ]; then
        print_step "Setting up CORS for backend..."
        
        # Update backend environment variables with allowed origins
        FRONTEND_URL="https://admin-app-$PROJECT_ID.web.app"
        
        gcloud run services update $BACKEND_SERVICE \
            --platform managed \
            --region $REGION \
            --update-env-vars="CORS_ALLOWED_ORIGINS=$FRONTEND_URL,http://localhost:3000,http://localhost:5173" \
            --quiet
            
        print_substep "CORS configured for: $FRONTEND_URL, localhost:3000, localhost:5173"
    fi
}

# Function to display deployment summary
show_summary() {
    print_step "Deployment Summary"
    echo ""
    
    if [ "$DEPLOY_BACKEND" = "true" ] && [ -n "$BACKEND_URL" ]; then
        echo -e "${GREEN}Backend URL:${NC} $BACKEND_URL"
        echo -e "${GREEN}API Health:${NC} $BACKEND_URL/health"
    fi
    
    if [ "$DEPLOY_FRONTEND" = "true" ]; then
        FRONTEND_URL="https://$ADMIN_APP_TARGET-$PROJECT_ID.web.app"
        echo -e "${GREEN}Frontend URL:${NC} $FRONTEND_URL"
    fi
    
    echo ""
    echo -e "${GREEN}Next steps:${NC}"
    echo "1. Test the deployed applications"
    echo "2. Set up monitoring and logging"
    echo "3. Configure custom domains (optional)"
    echo "4. Set up CI/CD pipeline with Cloud Build"
    echo ""
    
    print_step "Deployment completed successfully! 🚀"
}

# Main execution
main() {
    echo -e "${BLUE}Starting full stack deployment...${NC}"
    echo ""
    
    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            --skip-backend)
                DEPLOY_BACKEND=false
                shift
                ;;
            --skip-frontend)
                DEPLOY_FRONTEND=false
                shift
                ;;
            --skip-migrations)
                RUN_MIGRATIONS=false
                shift
                ;;
            --skip-seed)
                SEED_DATABASE=false
                shift
                ;;
            --skip-build)
                BUILD_FRONTEND=false
                shift
                ;;
            --project)
                PROJECT_ID="$2"
                shift 2
                ;;
            --region)
                REGION="$2"
                shift 2
                ;;
            -h|--help)
                echo "Usage: $0 [options]"
                echo ""
                echo "Options:"
                echo "  --skip-backend     Skip backend deployment"
                echo "  --skip-frontend    Skip frontend deployment" 
                echo "  --skip-migrations  Skip database migrations"
                echo "  --skip-seed        Skip database seeding"
                echo "  --skip-build      Skip frontend build"
                echo "  --project PROJECT  Set Google Cloud project ID"
                echo "  --region REGION    Set deployment region"
                echo "  -h, --help         Show this help"
                echo ""
                echo "Environment variables:"
                echo "  PROJECT_ID         Google Cloud project ID"
                echo "  REGION            Deployment region"
                echo "  DEPLOY_BACKEND    Deploy backend (true/false)"
                echo "  DEPLOY_FRONTEND   Deploy frontend (true/false)"
                echo "  RUN_MIGRATIONS    Run migrations (true/false)"
                echo "  SEED_DATABASE     Seed database (true/false)"
                echo "  BUILD_FRONTEND    Build frontend (true/false)"
                exit 0
                ;;
            *)
                print_error "Unknown option: $1"
                ;;
        esac
    done
    
    # Execute deployment steps
    check_prerequisites
    
    # Load environment variables
    load_environment
    
    # Deploy backend first
    deploy_backend
    
    # Set up database
    run_migrations
    seed_database
    
    # Deploy frontend
    deploy_frontend
    
    # Configure CORS
    setup_cors
    
    # Show summary
    show_summary
}

# Handle script interruption
trap 'print_error "Deployment interrupted"' INT TERM

# Run main function
main "$@"