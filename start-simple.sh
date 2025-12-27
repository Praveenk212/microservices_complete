#!/bin/bash

# Simple Startup Script - Start services one by one

echo "==================================="
echo "Microservices Startup"
echo "==================================="
echo ""

# Function to check if port is in use
check_port() {
    if lsof -i :$1 > /dev/null 2>&1; then
        echo "⚠️  Port $1 is already in use"
        return 1
    else
        echo "✅ Port $1 is available"
        return 0
    fi
}

# Function to wait for service
wait_for_service() {
    local url=$1
    local name=$2
    local max_wait=60
    local waited=0

    echo "Waiting for $name to start..."
    while [ $waited -lt $max_wait ]; do
        if curl -s $url > /dev/null 2>&1; then
            echo "✅ $name is running!"
            return 0
        fi
        sleep 2
        waited=$((waited + 2))
        echo -n "."
    done
    echo ""
    echo "⚠️  $name did not start within $max_wait seconds"
    return 1
}

# Check ports
echo "Step 1: Checking ports..."
check_port 8761 # Eureka
check_port 8080 # API Gateway
check_port 8081 # Order Service
check_port 3306 # MySQL
check_port 27017 # MongoDB
echo ""

# Start databases using Rancher Desktop
echo "Step 2: Starting databases..."
echo "Please ensure Rancher Desktop is running!"
echo "Then run these commands in Rancher Desktop or another terminal:"
echo ""
echo "  docker run -d --name microservices-mysql \\"
echo "    -e MYSQL_ROOT_PASSWORD=root \\"
echo "    -e MYSQL_DATABASE=microservices_db \\"
echo "    -e MYSQL_USER=admin \\"
echo "    -e MYSQL_PASSWORD=admin123 \\"
echo "    -p 3306:3306 mysql:latest"
echo ""
echo "  docker run -d --name microservices-mongodb \\"
echo "    -p 27017:27017 mongo:latest"
echo ""
read -p "Press ENTER when databases are running..."

# Start Eureka
echo ""
echo "Step 3: Starting Discovery Server (Eureka)..."
cd "$(dirname "$0")"
./gradlew :discovery-server:bootRun > logs/eureka.log 2>&1 &
EUREKA_PID=$!
echo "Eureka PID: $EUREKA_PID"
wait_for_service "http://localhost:8761" "Eureka"

# Start Product Service
echo ""
echo "Step 4: Starting Product Service..."
./gradlew :product_service:bootRun > logs/product.log 2>&1 &
PRODUCT_PID=$!
echo "Product Service PID: $PRODUCT_PID"
sleep 15

# Start Inventory Service
echo ""
echo "Step 5: Starting Inventory Service..."
./gradlew :inventory-service:bootRun > logs/inventory.log 2>&1 &
INVENTORY_PID=$!
echo "Inventory Service PID: $INVENTORY_PID"
sleep 15

# Start Order Service
echo ""
echo "Step 6: Starting Order Service..."
./gradlew :order-service:bootRun > logs/order.log 2>&1 &
ORDER_PID=$!
echo "Order Service PID: $ORDER_PID"
sleep 15

# Start API Gateway
echo ""
echo "Step 7: Starting API Gateway..."
./gradlew :api-gateway:bootRun > logs/gateway.log 2>&1 &
GATEWAY_PID=$!
echo "API Gateway PID: $GATEWAY_PID"
wait_for_service "http://localhost:8080" "API Gateway"

echo ""
echo "==================================="
echo "✅ All services started!"
echo "==================================="
echo ""
echo "Service PIDs:"
echo "  Eureka: $EUREKA_PID"
echo "  Product: $PRODUCT_PID"
echo "  Inventory: $INVENTORY_PID"
echo "  Order: $ORDER_PID"
echo "  Gateway: $GATEWAY_PID"
echo ""
echo "URLs:"
echo "  Eureka: http://localhost:8761"
echo "  API Gateway: http://localhost:8080"
echo "  Test: curl http://localhost:8080/api/product"
echo ""
echo "Logs are in ./logs/ directory"
echo ""
echo "To stop all services: pkill -f 'gradlew.*bootRun'"

