#!/bin/bash

# Microservices Stop Script
# This script stops all running services

echo "🛑 Stopping all microservices..."

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Stop Java processes
echo -e "${YELLOW}Stopping Java services...${NC}"

# Find and kill all Spring Boot applications
pkill -f "discovery-server" || true
pkill -f "api-gateway" || true
pkill -f "order-service" || true
pkill -f "product_service" || true
pkill -f "inventory-service" || true

# Alternative method using port numbers
lsof -ti:8080 | xargs kill -9 2>/dev/null || true  # API Gateway
lsof -ti:8081 | xargs kill -9 2>/dev/null || true  # Order Service
lsof -ti:8761 | xargs kill -9 2>/dev/null || true  # Eureka

echo -e "${GREEN}✓ Java services stopped${NC}"

# Stop Docker containers
echo -e "${YELLOW}Stopping Docker containers...${NC}"
cd "$(dirname "$0")"
docker-compose down

# Stop standalone MongoDB if running
docker stop microservices-mongo 2>/dev/null || true
docker rm microservices-mongo 2>/dev/null || true

echo -e "${GREEN}✓ Docker containers stopped${NC}"

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}✅ All services stopped successfully!${NC}"
echo -e "${GREEN}========================================${NC}"

