#!/bin/bash
# Simple deployment test script 
# Use this to verify your setup works before running full deployment

set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

echo "🧪 Testing Deployment Prerequisites"
echo ""

# Check if running on Windows
if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "win32" ]]; then
    echo "Windows environment detected ✓"
    
    # Test basic commands
    if command -v gcloud &> /dev/null; then
        echo "✓ gcloud CLI found"
    else
        echo "❌ gcloud CLI not found - install Google Cloud SDK"
    fi
    
    if command -v firebase &> /dev/null; then
        echo "✓ firebase CLI found"
    else
        echo "❌ firebase CLI not found - run: npm install -g firebase-tools"
    fi
    
    if command -v flutter &> /dev/null; then
        echo "✓ flutter SDK found"
    else
        echo "❌ flutter SDK not found - install Flutter"
    fi
    
    if command -v docker &> /dev/null; then
        echo "✓ docker found"
    else
        echo "❌ docker not found - install Docker Desktop"
    fi
    
    echo ""
    echo "✅ Prerequisite check complete"
    echo ""
    echo "To deploy, choose one of these options:"
    echo "1. PowerShell (recommended): powershell -ExecutionPolicy Bypass -File deploy_full_stack.ps1"
    echo "2. Batch file: deploy_full_stack.bat"
    echo "3. Manual: Follow steps in DEPLOYMENT_README.md"
    
else
    echo "Linux/Mac environment detected ✓"
    echo "Run: ./deploy_full_stack.sh"
fi

echo ""
echo "📚 For full instructions, see: DEPLOYMENT_README.md"