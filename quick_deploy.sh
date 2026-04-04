#!/bin/bash
# Quick Start Deployment Script
# One-command deployment for Nepali Bazzar

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🚀 Nepali Bazzar Quick Deploy${NC}"
echo ""

# Check if running on Windows (Git Bash/WSL)
if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "win32" ]]; then
    echo -e "${YELLOW}Windows detected. Checking for deployment options...${NC}"
    
    # Check if Docker is available
    if command -v docker &> /dev/null; then
        echo -e "${GREEN}Docker found! Using full deployment script...${NC}"
        
        # Use PowerShell if available, otherwise batch
        if command -v powershell.exe &> /dev/null; then
            powershell.exe -ExecutionPolicy Bypass -File deploy_full_stack.ps1 "$@"
        elif command -v pwsh &> /dev/null; then
            pwsh -File deploy_full_stack.ps1 "$@"
        else
            echo -e "${YELLOW}PowerShell not found. Using batch script...${NC}"
            ./deploy_full_stack.bat
        fi
    else
        echo -e "${YELLOW}Docker not found. Using Cloud Build deployment (no Docker required)...${NC}"
        echo -e "${BLUE}This will build your backend using Google Cloud Build instead of local Docker${NC}"
        echo ""
        ./deploy_cloud_build.bat
    fi
    exit $?
fi

# Linux/Mac deployment
echo -e "${GREEN}Starting automated deployment...${NC}"

# Make scripts executable
chmod +x deploy_full_stack.sh deploy_cloud_build.sh seed_database.sh

# Check for Docker
if command -v docker &> /dev/null; then
    echo -e "${GREEN}Docker found! Using full deployment...${NC}"
    ./deploy_full_stack.sh "$@"
else
    echo -e "${YELLOW}Docker not found. Using Cloud Build deployment...${NC}"
    ./deploy_cloud_build.sh "$@"
fi

echo ""
echo -e "${GREEN}🎉 Deployment completed!${NC}"
echo ""
echo "Next steps:"
echo "1. Visit your deployed apps"
echo "2. Login with admin credentials" 
echo "3. Start managing your marketplace"