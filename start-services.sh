#!/bin/bash

# Microservices Startup Script
# This script starts all services in the correct order

set -e  # Exit on error

echo "🚀 Starting Microservices..."
echo ""

# Color codes for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Get the script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Step 1: Start Docker containers
echo -e "${YELLOW}Step 1: Starting Docker containers (MySQL, MongoDB, phpMyAdmin)...${NC}"
cd "$SCRIPT_DIR"
docker-compose up -d

# Wait for MySQL to be healthy
echo -e "${YELLOW}Waiting for MySQL to be ready...${NC}"
sleep 10

# Check if MySQL is running
if docker ps | grep -q microservices-mysql; then
    echo -e "${GREEN}✓ MySQL is running${NC}"
else
    echo -e "${RED}✗ MySQL failed to start${NC}"
    exit 1
fi

echo ""

# Step 2: Check if MongoDB is needed and running
echo -e "${YELLOW}Step 2: Checking MongoDB (for Product Service)...${NC}"
if ! docker ps | grep -q mongo; then
    echo -e "${RED}⚠ MongoDB not found in docker-compose. Product service may need it.${NC}"
    echo -e "${YELLOW}Starting standalone MongoDB...${NC}"
    docker run -d --name microservices-mongo -p 27017:27017 mongo:latest || true
fi

if docker ps | grep -q mongo; then
    echo -e "${GREEN}✓ MongoDB is running${NC}"
fi

echo ""

# Step 3: Build all services
echo -e "${YELLOW}Step 3: Building all services...${NC}"
cd "$SCRIPT_DIR"
./gradlew clean build -x test
echo -e "${GREEN}✓ Build completed${NC}"
echo ""

# Step 4: Start Discovery Server (Eureka) first
echo -e "${YELLOW}Step 4: Starting Discovery Server (Eureka) on port 8761...${NC}"
cd "$SCRIPT_DIR"
./gradlew :discovery-server:bootRun > logs/discovery-server.log 2>&1 &
DISCOVERY_PID=$!
echo "Discovery Server PID: $DISCOVERY_PID"

# Wait for Eureka to start
echo "Waiting for Eureka to start (30 seconds)..."
sleep 30

# Check if Eureka is running
if curl -s http://localhost:8761/actuator/health > /dev/null 2>&1 || curl -s http://localhost:8761 > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Discovery Server (Eureka) is running on http://localhost:8761${NC}"
else
    echo -e "${RED}✗ Discovery Server failed to start. Check logs/discovery-server.log${NC}"
fi

echo ""

# Step 5: Start Product Service
echo -e "${YELLOW}Step 5: Starting Product Service (dynamic port)...${NC}"
cd "$SCRIPT_DIR"
./gradlew :product_service:bootRun > logs/product-service.log 2>&1 &
PRODUCT_PID=$!
echo "Product Service PID: $PRODUCT_PID"
sleep 15

echo ""

# Step 6: Start Inventory Service
echo -e "${YELLOW}Step 6: Starting Inventory Service (dynamic port)...${NC}"
cd "$SCRIPT_DIR"
./gradlew :inventory-service:bootRun > logs/inventory-service.log 2>&1 &
INVENTORY_PID=$!
echo "Inventory Service PID: $INVENTORY_PID"
sleep 15

echo ""

# Step 7: Start Order Service
echo -e "${YELLOW}Step 7: Starting Order Service on port 8081...${NC}"
cd "$SCRIPT_DIR"
./gradlew :order-service:bootRun > logs/order-service.log 2>&1 &
ORDER_PID=$!
echo "Order Service PID: $ORDER_PID"
sleep 15

echo ""

# Step 8: Start API Gateway last
echo -e "${YELLOW}Step 8: Starting API Gateway on port 8080...${NC}"
cd "$SCRIPT_DIR"
./gradlew :api-gateway:bootRun > logs/api-gateway.log 2>&1 &
GATEWAY_PID=$!
echo "API Gateway PID: $GATEWAY_PID"
sleep 20

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}🎉 All services started!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# Display service URLs
echo "📍 Service URLs:"
echo "  • API Gateway:        http://localhost:8080"
echo "  • Eureka Dashboard:   http://localhost:8761"
echo "  • Order Service:      http://localhost:8081"
echo "  • phpMyAdmin:         http://localhost:8081"
echo "  • MySQL:              localhost:3306"
echo "  • MongoDB:            localhost:27017"
echo ""

echo "📊 Service Status:"
echo "  • Discovery Server PID: $DISCOVERY_PID"
echo "  • Product Service PID:  $PRODUCT_PID"
echo "  • Inventory Service PID: $INVENTORY_PID"
echo "  • Order Service PID:    $ORDER_PID"
echo "  • API Gateway PID:      $GATEWAY_PID"
echo ""

echo "📝 Log files location: ./logs/"
echo ""

# Wait a bit and check Eureka
echo -e "${YELLOW}Checking Eureka for registered services...${NC}"
sleep 10

# Try to get services from Eureka
if curl -s http://localhost:8761/eureka/apps | grep -q "application"; then
    echo -e "${GREEN}✓ Services are registering with Eureka${NC}"
    echo ""
    echo "Registered services:"
    curl -s http://localhost:8761/eureka/apps | grep "<name>" | sed 's/<[^>]*>//g' | sed 's/^[[:space:]]*/  • /'
else
    echo -e "${YELLOW}⚠ Services may still be registering with Eureka. Check http://localhost:8761${NC}"
fi

echo ""
echo -e "${GREEN}========================================${NC}"
echo "✅ Startup complete! You can now test your APIs."
echo ""
echo "Quick test commands:"
echo "  curl http://localhost:8080/api/product"
echo "  curl http://localhost:8761/eureka/apps"
echo ""
echo "To stop all services, run: ./stop-services.sh"
echo -e "${GREEN}========================================${NC}"

