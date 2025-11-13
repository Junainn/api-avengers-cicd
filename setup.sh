#!/bin/bash

# Quick Setup & Deployment Script
# This script automates the setup, build, and deployment of the CI/CD pipeline

set -e

echo "=========================================="
echo "CI/CD Pipeline - Quick Setup & Deploy"
echo "=========================================="

# Color codes
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Step 1: Verify prerequisites
echo -e "\n${BLUE}[STEP 1] Verifying prerequisites...${NC}"
if ! command -v docker &> /dev/null; then
    echo "ERROR: Docker is not installed"
    exit 1
fi
if ! command -v docker-compose &> /dev/null; then
    echo "ERROR: Docker Compose is not installed"
    exit 1
fi
echo -e "${GREEN}✓ Docker and Docker Compose are installed${NC}"

# Step 2: Clean up existing containers
echo -e "\n${BLUE}[STEP 2] Cleaning up existing containers...${NC}"
docker-compose down 2>/dev/null || true
echo -e "${GREEN}✓ Cleanup complete${NC}"

# Step 3: Build Docker image
echo -e "\n${BLUE}[STEP 3] Building Docker image...${NC}"
docker build -t demo-app:latest .
echo -e "${GREEN}✓ Docker image built successfully${NC}"

# Step 4: Start containers
echo -e "\n${BLUE}[STEP 4] Starting containers with Docker Compose...${NC}"
docker-compose up -d
echo -e "${GREEN}✓ Containers started${NC}"

# Step 5: Wait for app to be ready
echo -e "\n${BLUE}[STEP 5] Waiting for application to be ready...${NC}"
sleep 5

# Step 6: Run health check
echo -e "\n${BLUE}[STEP 6] Running health check...${NC}"
for i in {1..10}; do
    if curl -s http://localhost:3000/health > /dev/null 2>&1; then
        echo -e "${GREEN}✓ Health check PASSED${NC}"
        echo "Application is running at: http://localhost:3000"
        echo "Health endpoint: http://localhost:3000/health"
        break
    fi
    if [ $i -eq 10 ]; then
        echo "ERROR: Application health check failed after 10 attempts"
        docker-compose logs
        exit 1
    fi
    echo "  Attempt $i/10... waiting..."
    sleep 1
done

# Step 7: Display status
echo -e "\n${BLUE}[STEP 7] Displaying application status...${NC}"
docker ps --filter "name=demo-app-container"

echo -e "\n${GREEN}=========================================="
echo "Setup & Deployment Complete!"
echo "==========================================${NC}"
echo "Application URL: http://localhost:3000"
echo "Health Check: http://localhost:3000/health"
echo ""
echo "To view logs: docker-compose logs -f demo-app"
echo "To stop: docker-compose down"
