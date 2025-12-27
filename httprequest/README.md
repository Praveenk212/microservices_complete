# HTTP Request Files for Microservices

This folder contains HTTP request files for testing all microservices endpoints with environment variable support.

## 📁 Files Overview

### 1. **http-client.env.json** ⭐
Environment configuration file with all service URLs. Switch between `local` and `dev` environments easily.

### 2. **complete-workflow.http**
Complete end-to-end workflow for testing all services in order. **Start here!**

### 3. **api-gateway.http**
API Gateway endpoints and routes testing

### 4. **product-service.http**
Product Service endpoints for creating and retrieving products

### 5. **order-service.http**
Order Service endpoints for placing orders

### 6. **inventory-service.http**
Inventory Service endpoints for checking stock availability

### 7. **discovery-server.http**
Eureka Discovery Server endpoints for viewing registered services

### 8. **PORT-CONFIGURATION.md**
Detailed documentation about service ports and configuration

## 🌐 Environment Configuration

All HTTP files now use environment variables from `http-client.env.json`:

### Available Environments

#### Local (default)
- API Gateway: `http://localhost:8080`
- Discovery Server: `http://localhost:8761`
- Order Service: `http://localhost:8081`
- Product Service: Dynamic (port 0)
- Inventory Service: Dynamic (port 0)

#### Dev
- API Gateway: `http://localhost:8080`
- Order Service: `http://localhost:8082`
- Product Service: `http://localhost:8083`
- Inventory Service: `http://localhost:8084`

### How to Switch Environments

#### In IntelliJ IDEA
1. Open any `.http` file
2. Look for the environment dropdown in the top-right corner
3. Select `local` or `dev`
4. All `{{variableName}}` variables will use values from selected environment

#### In VS Code with REST Client
1. Install "REST Client" extension
2. Open any `.http` file
3. Variables are automatically resolved from `http-client.env.json`

## 🚀 How to Use

### Using IntelliJ IDEA (Recommended)
1. Open any `.http` file in IntelliJ IDEA
2. You'll see green "Run" arrows (▶) next to each request
3. Click the arrow to execute the request
4. View the response in the bottom panel

### Using VS Code with REST Client Extension
1. Install the "REST Client" extension by Huachao Mao
2. Open any `.http` file
3. Click "Send Request" link above each request
4. View response in a new tab

### Using cURL (Command Line)
Copy the request details and convert to cURL:
```bash
curl -X POST http://localhost:8080/api/product \
  -H "Content-Type: application/json" \
  -d '{"name":"iPhone 13","description":"Apple iPhone 13","price":1200.00}'
```

## 🔧 Prerequisites

Before testing, ensure all services are running:

1. **Docker containers**:
   ```bash
   docker-compose up -d
   ```

2. **Discovery Server** (Port 8761):
   ```bash
   ./gradlew :discovery-server:bootRun
   ```

3. **API Gateway** (Port 8080):
   ```bash
   ./gradlew :api-gateway:bootRun
   ```

4. **Product Service** (Dynamic port):
   ```bash
   ./gradlew :product_service:bootRun
   ```

5. **Inventory Service** (Dynamic port):
   ```bash
   ./gradlew :inventory-service:bootRun
   ```

6. **Order Service** (Port 8081):
   ```bash
   ./gradlew :order-service:bootRun
   ```

## 🌐 Service URLs

| Service | URL | Notes |
|---------|-----|-------|
| API Gateway | http://localhost:8080 | Main entry point |
| Discovery Server | http://localhost:8761 | Eureka dashboard |
| Order Service | http://localhost:8081 | ⚠️ Conflicts with phpMyAdmin |
| Product Service | Dynamic | Check Eureka dashboard |
| Inventory Service | Dynamic | Check Eureka dashboard |
| phpMyAdmin | http://localhost:8081 | Database UI |
| MySQL | localhost:3306 | Database |

## 📝 Testing Workflow

### Step 1: Verify Services
```http
GET http://localhost:8761/eureka/apps
```
Check that all services are registered in Eureka.

### Step 2: Create Products
```http
POST http://localhost:8080/api/product
Content-Type: application/json

{
  "name": "iPhone 13",
  "description": "Apple iPhone 13 with A15 Bionic chip",
  "price": 1200.00
}
```

### Step 3: Check Inventory
```http
GET http://localhost:8080/api/inventory?skuCode=iphone_13
```

### Step 4: Place Order
```http
POST http://localhost:8080/api/order
Content-Type: application/json

{
  "orderLineListDto": [
    {
      "skuCode": "iphone_13",
      "price": 1200.00,
      "quantity": 1
    }
  ]
}
```

## 🐛 Common Issues

### Port Conflicts
- **Order Service (8081) conflicts with phpMyAdmin (8081)**
  - Solution: Use API Gateway (port 8080) to access order service
  - Or stop phpMyAdmin: `docker stop microservices-phpmyadmin`

### Service Not Found
- Ensure the service is registered in Eureka
- Check http://localhost:8761 dashboard

### Connection Refused
- Verify Docker containers are running: `docker ps`
- Check service logs for errors

## 📊 Database Access

### phpMyAdmin (Web UI)
- URL: http://localhost:8081
- Username: `admin`
- Password: `admin123`

### MySQL (Direct)
```bash
mysql -h localhost -P 3306 -u admin -p
# Password: admin123
```

### MongoDB (Product Service)
```bash
mongosh mongodb://localhost:27017/product-service
```

## 💡 Tips

1. **Start with complete-workflow.http** - it has all requests in the correct order
2. **Check Eureka first** - ensure all services are registered
3. **Use API Gateway** - route through port 8080 for better service discovery
4. **Check responses** - look for error messages and status codes
5. **View in phpMyAdmin** - verify data is saved correctly

## 🔍 Response Examples

### Successful Product Creation
```
HTTP/1.1 201 Created
```

### Successful Order
```
HTTP/1.1 201 Created
Content-Type: text/plain

Hurray! Your Order placed successfully
```

### Inventory Response
```json
[
  {
    "skuCode": "iphone_13",
    "isInStock": true
  }
]
```

## 📚 Additional Resources

- Eureka Dashboard: http://localhost:8761
- phpMyAdmin: http://localhost:8081
- Project Root: `/Users/a3069001/Downloads/microservices`

Happy Testing! 🎉

