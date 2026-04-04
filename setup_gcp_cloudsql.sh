#!/bin/bash

# Nepali Bazzar - GCP Cloud SQL Setup Script
# This script automates Cloud SQL instance creation and configuration

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Default values
PROJECT_ID=""
INSTANCE_NAME="nepalibazzar-postgres"
DB_VERSION="POSTGRES_14"
REGION="us-central1"
TIER="db-f1-micro"
DB_USER="nepalibazzar_user"
DB_NAME="nepalibazzar_db"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Nepali Bazzar - GCP Cloud SQL Setup${NC}"
echo -e "${BLUE}========================================${NC}\n"

# Step 1: Get project ID
echo -e "${YELLOW}Step 1: Verify GCP Project${NC}"
if [ -z "$PROJECT_ID" ]; then
    PROJECT_ID=$(gcloud config get-value project)
    if [ -z "$PROJECT_ID" ]; then
        echo -e "${RED}❌ No GCP project set. Please set default project:${NC}"
        echo "   gcloud config set project YOUR_PROJECT_ID"
        exit 1
    fi
fi
echo -e "${GREEN}✓ Project ID: $PROJECT_ID${NC}\n"

# Step 2: Enable required APIs
echo -e "${YELLOW}Step 2: Enable Required APIs${NC}"
echo "   Enabling Cloud SQL Admin API..."
gcloud services enable sqladmin.googleapis.com --project=$PROJECT_ID > /dev/null
echo "   Enabling Compute Engine API..."
gcloud services enable compute.googleapis.com --project=$PROJECT_ID > /dev/null
echo "   Enabling Service Networking API..."
gcloud services enable servicenetworking.googleapis.com --project=$PROJECT_ID > /dev/null
echo -e "${GREEN}✓ APIs enabled${NC}\n"

# Step 3: Create Cloud SQL instance
echo -e "${YELLOW}Step 3: Creating Cloud SQL Instance${NC}"
echo "   Instance Name: $INSTANCE_NAME"
echo "   Database Version: $DB_VERSION"
echo "   Region: $REGION"
echo "   Machine Type: $TIER"

if gcloud sql instances describe $INSTANCE_NAME --project=$PROJECT_ID > /dev/null 2>&1; then
    echo -e "${YELLOW}⚠️  Instance already exists. Checking status...${NC}"
    CURRENT_STATUS=$(gcloud sql instances describe $INSTANCE_NAME --project=$PROJECT_ID --format="value(state)")
    if [ "$CURRENT_STATUS" != "RUNNABLE" ]; then
        echo -e "${YELLOW}⚠️  Instance is not ready yet. Waiting for startup (this may take 2-5 minutes)...${NC}"
        MAX_WAIT=300  # 5 minutes
        WAITED=0
        while [ "$CURRENT_STATUS" != "RUNNABLE" ] && [ $WAITED -lt $MAX_WAIT ]; do
            sleep 10
            CURRENT_STATUS=$(gcloud sql instances describe $INSTANCE_NAME --project=$PROJECT_ID --format="value(state)" 2>/dev/null || echo "")
            WAITED=$((WAITED + 10))
            echo -n "."
        done
        echo ""
        if [ "$CURRENT_STATUS" = "RUNNABLE" ]; then
            echo -e "${GREEN}✓ Instance is now running${NC}\n"
        else
            echo -e "${RED}❌ Instance did not start in time${NC}"
            exit 1
        fi
    else
        echo -e "${GREEN}✓ Instance is already running${NC}\n"
    fi
else
    echo "   Creating instance (this may take 3-5 minutes)..."
    gcloud sql instances create $INSTANCE_NAME \
        --project=$PROJECT_ID \
        --database-version=$DB_VERSION \
        --tier=$TIER \
        --region=$REGION \
        --backup-start-time=02:00 \
        --quiet
    echo -e "${YELLOW}⚠️  Waiting for instance to be fully ready (this may take 2-5 minutes)...${NC}"
    MAX_WAIT=300  # 5 minutes
    WAITED=0
    CURRENT_STATUS=$(gcloud sql instances describe $INSTANCE_NAME --project=$PROJECT_ID --format="value(state)" 2>/dev/null || echo "")
    while [ "$CURRENT_STATUS" != "RUNNABLE" ] && [ $WAITED -lt $MAX_WAIT ]; do
        sleep 10
        CURRENT_STATUS=$(gcloud sql instances describe $INSTANCE_NAME --project=$PROJECT_ID --format="value(state)" 2>/dev/null || echo "")
        WAITED=$((WAITED + 10))
        echo -n "."
    done
    echo ""
    if [ "$CURRENT_STATUS" = "RUNNABLE" ]; then
        echo -e "${GREEN}✓ Cloud SQL instance created and running${NC}\n"
    else
        echo -e "${RED}❌ Instance creation failed or timed out${NC}"
        exit 1
    fi
fi

# Step 4: Create database user
echo -e "${YELLOW}Step 4: Creating Database User${NC}"
DB_PASSWORD=$(openssl rand -base64 32)
echo "   User: $DB_USER"
echo "   Password: (generated securely)"

# Check if user exists
if gcloud sql users describe $DB_USER --instance=$INSTANCE_NAME --project=$PROJECT_ID > /dev/null 2>&1; then
    echo -e "${YELLOW}⚠️  User already exists. Skipping creation.${NC}\n"
else
    gcloud sql users create $DB_USER \
        --instance=$INSTANCE_NAME \
        --project=$PROJECT_ID \
        --password=$DB_PASSWORD \
        --quiet
    echo -e "${GREEN}✓ Database user created${NC}\n"
fi

# Step 5: Create database
echo -e "${YELLOW}Step 5: Creating Database${NC}"
echo "   Database: $DB_NAME"

if gcloud sql databases describe $DB_NAME --instance=$INSTANCE_NAME --project=$PROJECT_ID > /dev/null 2>&1; then
    echo -e "${YELLOW}⚠️  Database already exists. Skipping creation.${NC}\n"
else
    gcloud sql databases create $DB_NAME \
        --instance=$INSTANCE_NAME \
        --project=$PROJECT_ID \
        --quiet
    echo -e "${GREEN}✓ Database created${NC}\n"
fi

# Step 6: Create environment file
echo -e "${YELLOW}Step 6: Creating Configuration File${NC}"
ENV_FILE="backend/.env.gcp"

cat > $ENV_FILE << EOF
# Google Cloud SQL Configuration
# Set these environment variables or use Cloud SQL Proxy

# Database Configuration
DB_USER=$DB_USER
DB_PASSWORD=$DB_PASSWORD
DB_HOST=127.0.0.1
DB_PORT=5432
DB_NAME=$DB_NAME
DB_SSL_MODE=disable

# Authentication
JWT_SECRET=$(openssl rand -base64 32)

# Server
PORT=8080

# GCP Configuration
GCP_PROJECT_ID=$PROJECT_ID
GCP_INSTANCE_NAME=$INSTANCE_NAME
GCP_REGION=$REGION
EOF

echo "   Created: $ENV_FILE"
echo -e "${GREEN}✓ Configuration file created${NC}\n"

# Step 7: Save credentials
echo -e "${YELLOW}Step 7: Saving Credentials${NC}"
CREDS_FILE="gcp_db_credentials.txt"

cat > $CREDS_FILE << EOF
========================================
Nepali Bazzar - GCP Cloud SQL Credentials
========================================

GCP Configuration:
  Project ID: $PROJECT_ID
  Instance Name: $INSTANCE_NAME
  Region: $REGION
  Database: $DB_NAME

Connection Details:
  Username: $DB_USER
  Password: $DB_PASSWORD
  Host (via Cloud SQL Proxy): 127.0.0.1
  Port: 5432
  Database: $DB_NAME

Next Steps:
  1. Install Cloud SQL Proxy:
     https://cloud.google.com/sql/docs/postgres/sql-proxy

  2. Start Cloud SQL Proxy:
     cloud-sql-proxy "$PROJECT_ID:$REGION:$INSTANCE_NAME" --port=5432

  3. Set environment variables:
     source backend/.env.gcp

  4. Run backend:
     cd backend
     go run cmd/server/main.go

Security Notes:
  • Keep this file safe - it contains your database password
  • Use Cloud SQL Proxy for secure connections
  • Rotate password regularly in production
  • Never commit credentials to version control

Connection String (Cloud SQL Proxy):
  postgres://$DB_USER:$DB_PASSWORD@127.0.0.1:5432/$DB_NAME?sslmode=disable

GCP Console:
  https://console.cloud.google.com/sql/instances

Last Updated: $(date)
EOF

echo "   Saved to: $CREDS_FILE"
echo -e "${GREEN}✓ Credentials saved securely${NC}\n"

# Step 8: Display next steps
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Setup Complete!${NC}"
echo -e "${BLUE}========================================${NC}\n"

echo -e "${YELLOW}📋 Next Steps:${NC}"
echo ""
echo -e "1. ${BLUE}Install Cloud SQL Proxy${NC}"
echo "   • macOS: brew install cloud-sql-proxy"
echo "   • Linux: curl https://dl.google.com/cloudsql/cloud_sql_proxy.linux.amd64 -o cloud-sql-proxy && chmod +x cloud-sql-proxy && sudo mv cloud-sql-proxy /usr/local/bin/"
echo "   • Windows: choco install cloud-sql-proxy"
echo ""
echo -e "2. ${BLUE}Start Cloud SQL Proxy${NC} (in separate terminal)"
echo "   cloud-sql-proxy \"$PROJECT_ID:$REGION:$INSTANCE_NAME\" --port=5432"
echo ""
echo -e "3. ${BLUE}Configure Backend${NC}"
echo "   cd backend"
echo "   source .env.gcp"
echo ""
echo -e "4. ${BLUE}Run Backend${NC}"
echo "   go run cmd/server/main.go"
echo ""
echo -e "5. ${BLUE}Test Admin Setup${NC}"
echo "   curl -X POST http://localhost:8080/api/v1/auth/admin/setup-super-admin \\"
echo "     -H 'Content-Type: application/json' \\"
echo "     -d '{\"email\":\"admin@nepalibazzar.com\",\"password\":\"AdminPass123!\",\"full_name\":\"Admin\"}'"
echo ""
echo -e "${YELLOW}📂 Credentials saved to:${NC} $CREDS_FILE"
echo -e "${YELLOW}📝 Configuration saved to:${NC} $ENV_FILE"
echo ""
echo -e "${YELLOW}🔒 Important:${NC}"
echo "   • Keep credentials file secure"
echo "   • Use Cloud SQL Proxy for local development"
echo "   • Use Private IP for production deployments"
echo ""
echo -e "${GREEN}✅ GCP Cloud SQL setup complete!${NC}\n"
