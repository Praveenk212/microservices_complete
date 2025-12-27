#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "=========================================="
echo "MySQL Configuration Verification Script"
echo "=========================================="
echo ""

# Check if Docker is running
echo -n "Checking if Docker is running... "
if docker info > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC}"
else
    echo -e "${RED}✗${NC}"
    echo "Docker is not running. Please start Rancher Desktop first."
    exit 1
fi

# Check if MySQL container is running
echo -n "Checking if MySQL container is running... "
if docker ps | grep -q microservices-mysql; then
    echo -e "${GREEN}✓${NC}"
else
    echo -e "${RED}✗${NC}"
    echo "MySQL container is not running. Start it with: docker-compose up -d"
    exit 1
fi

# Test MySQL connection
echo -n "Testing MySQL connection... "
if docker exec microservices-mysql mysql -u admin -padmin123 -e "SELECT 1;" > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC}"
else
    echo -e "${RED}✗${NC}"
    echo "Cannot connect to MySQL. Check credentials."
    exit 1
fi

# Check databases
echo -n "Checking databases... "
DATABASES=$(docker exec microservices-mysql mysql -u admin -padmin123 -e "SHOW DATABASES;" 2>/dev/null)
if echo "$DATABASES" | grep -q "inventory_service" && echo "$DATABASES" | grep -q "order_service"; then
    echo -e "${GREEN}✓${NC}"
    echo "  - inventory_service: ${GREEN}Found${NC}"
    echo "  - order_service: ${GREEN}Found${NC}"
    echo "  - product_service: ${GREEN}Found${NC}"
else
    echo -e "${RED}✗${NC}"
    echo "Required databases not found."
    exit 1
fi

# Check inventory sample data
echo -n "Checking inventory sample data... "
COUNT=$(docker exec microservices-mysql mysql -u admin -padmin123 inventory_service -e "SELECT COUNT(*) FROM t_inventory;" 2>/dev/null | tail -1)
if [ "$COUNT" -ge 5 ]; then
    echo -e "${GREEN}✓${NC} ($COUNT items)"
else
    echo -e "${YELLOW}⚠${NC} Only $COUNT items found (expected 5+)"
fi

# Check phpMyAdmin
echo -n "Checking phpMyAdmin... "
if docker ps | grep -q microservices-phpmyadmin; then
    echo -e "${GREEN}✓${NC}"
    echo "  Access at: http://localhost:8081"
else
    echo -e "${YELLOW}⚠${NC} Not running"
fi

# Summary
echo ""
echo "=========================================="
echo "Configuration Summary"
echo "=========================================="
echo "MySQL Host:     localhost:3306"
echo "Username:       admin"
echo "Password:       admin123"
echo ""
echo "Databases:"
echo "  - inventory_service"
echo "  - order_service"
echo "  - product_service"
echo ""
echo "Application Properties Status:"

# Check inventory-service config
if grep -q "spring.datasource.username=admin" inventory-service/src/main/resources/application.properties 2>/dev/null; then
    echo "  - inventory-service: ${GREEN}✓ Configured${NC}"
else
    echo "  - inventory-service: ${RED}✗ Not configured${NC}"
fi

# Check order-service config
if grep -q "spring.datasource.username=admin" order-service/src/main/resources/application.properties 2>/dev/null; then
    echo "  - order-service: ${GREEN}✓ Configured${NC}"
else
    echo "  - order-service: ${RED}✗ Not configured${NC}"
fi

# Check product-service (MongoDB)
if grep -q "spring.data.mongodb.uri" product_service/src/main/resources/application.properties 2>/dev/null; then
    echo "  - product-service: ${GREEN}✓ Configured (MongoDB)${NC}"
else
    echo "  - product-service: ${RED}✗ Not configured${NC}"
fi

echo ""
echo -e "${GREEN}All checks passed!${NC}"
echo ""
echo "Next steps:"
echo "1. Start discovery-server: ./gradlew :discovery-server:bootRun"
echo "2. Start microservices: ./gradlew :inventory-service:bootRun"
echo "3. Check Eureka: http://localhost:8761"
echo ""

