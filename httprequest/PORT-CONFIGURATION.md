# Service Port Configuration

## Current Port Configuration (Local Environment)

### Service Ports Summary

| Service | Port | Type | Notes |
|---------|------|------|-------|
| **API Gateway** | `8080` | Fixed | Main entry point for all requests |
| **Discovery Server (Eureka)** | `8761` | Fixed | Service registry and dashboard |
| **Order Service** | `8081` | Fixed | ⚠️ Conflicts with phpMyAdmin |
| **Product Service** | `0` (Dynamic) | Random | Check Eureka for actual port |
| **Inventory Service** | `0` (Dynamic) | Random | Check Eureka for actual port |
| **phpMyAdmin** | `8081` | Fixed | Database management UI |
| **MySQL** | `3306` | Fixed | Database server |
| **MongoDB** | `27017` | Fixed | Database for Product Service |

## Port Configuration Files

### 1. API Gateway
**File:** `api-gateway/src/main/resources/application.properties`
```properties
# No server.port defined - defaults to 8080
eureka.client.serviceUrl.defaultZone=http://localhost:8761/eureka
spring.application.name=api-gateway
```

### 2. Discovery Server (Eureka)
**File:** `discovery-server/src/main/resources/application.properties`
```properties
server.port=8761
eureka.instance.hostname=localhost
eureka.client.register-with-eureka=false
eureka.client.fetch-registry=false
```

### 3. Order Service
**File:** `order-service/src/main/resources/application.properties`
```properties
server.port=8081
spring.application.name=order-service
spring.datasource.url=jdbc:mysql://localhost:3306/order_service
eureka.client.serviceUrl.defaultZone=http://localhost:8761/eureka
```

### 4. Product Service
**File:** `product_service/src/main/resources/application.properties`
```properties
server.port=0
spring.application.name=product-services
spring.data.mongodb.uri=mongodb://localhost:27017/product-service
eureka.client.serviceUrl.defaultZone=http://localhost:8761/eureka
```

### 5. Inventory Service
**File:** `inventory-service/src/main/resources/application.properties`
```properties
server.port=0
spring.application.name=inventoryservice
spring.datasource.url=jdbc:mysql://localhost:3306/inventory_service
eureka.client.serviceUrl.defaultZone=http://localhost:8761/eureka
```

## Understanding Port `0` (Dynamic Port)

When a service is configured with `server.port=0`, Spring Boot automatically assigns a random available port. This is useful for:
- **Running multiple instances** of the same service
- **Avoiding port conflicts** in development
- **Dynamic scaling** in production

To find the actual port:
1. Open Eureka Dashboard: http://localhost:8761
2. Find the service in the list
3. Look at the instance details - the port is shown in the URL

## Port Conflict Issue: Order Service vs phpMyAdmin

**Problem:** Both Order Service (8081) and phpMyAdmin (8081) use the same port.

**Solutions:**

### Option 1: Use API Gateway (Recommended)
Route all requests through API Gateway on port 8080:
```http
POST http://localhost:8080/api/order
```

### Option 2: Change Order Service Port
Edit `order-service/src/main/resources/application.properties`:
```properties
server.port=8082
```
Then restart the order service.

### Option 3: Stop phpMyAdmin
```bash
docker stop microservices-phpmyadmin
```

### Option 4: Change phpMyAdmin Port
Edit `docker-compose.yml`:
```yaml
phpmyadmin:
  ports:
    - "8090:80"  # Changed from 8081 to 8090
```
Then run:
```bash
docker-compose down
docker-compose up -d
```

## Environment Configuration for HTTP Requests

The `http-client.env.json` file contains environment variables for all service URLs:

### Local Environment
```json
{
  "local": {
    "apiGateway": "http://localhost:8080",
    "discoveryServer": "http://localhost:8761",
    "orderService": "http://localhost:8081",
    "productService": "http://localhost:0",
    "inventoryService": "http://localhost:0",
    "phpMyAdmin": "http://localhost:8081",
    "mysql": "localhost:3306",
    "mongodb": "mongodb://localhost:27017"
  }
}
```

### Development Environment (Example)
```json
{
  "dev": {
    "apiGateway": "http://localhost:8080",
    "discoveryServer": "http://localhost:8761",
    "orderService": "http://localhost:8082",
    "productService": "http://localhost:8083",
    "inventoryService": "http://localhost:8084",
    "phpMyAdmin": "http://localhost:8081",
    "mysql": "localhost:3306",
    "mongodb": "mongodb://localhost:27017"
  }
}
```

## How to Use Environment Variables

### In IntelliJ IDEA
1. Open any `.http` file
2. Look for the environment selector in the top-right corner
3. Select `local` or `dev` environment
4. All `{{variableName}}` will be replaced with values from `http-client.env.json`

### In VS Code (REST Client Extension)
1. Install the "REST Client" extension
2. Open any `.http` file
3. The extension automatically reads `http-client.env.json`
4. Variables like `{{apiGateway}}` are replaced automatically

## Changing Ports

### To Change API Gateway Port (Default: 8080)
Add to `api-gateway/src/main/resources/application.properties`:
```properties
server.port=8080
```

### To Change Order Service Port (Current: 8081)
Edit `order-service/src/main/resources/application.properties`:
```properties
server.port=8082  # Or any available port
```

### To Use Fixed Ports for Product/Inventory Services
Change `server.port=0` to a fixed port like:
```properties
server.port=8083  # For Product Service
server.port=8084  # For Inventory Service
```

## Recommended Configuration for Development

To avoid all port conflicts, use this configuration:

| Service | Recommended Port |
|---------|-----------------|
| API Gateway | 8080 |
| Discovery Server | 8761 |
| Order Service | 8082 |
| Product Service | 8083 |
| Inventory Service | 8084 |
| phpMyAdmin | 8081 |

### Steps to Apply:
1. Update each service's `application.properties`
2. Update `http-client.env.json` with new ports
3. Restart all services
4. Verify in Eureka dashboard

## Testing Connection

After changing ports, verify each service:

```bash
# Check API Gateway
curl http://localhost:8080/actuator/health

# Check Eureka
curl http://localhost:8761/eureka/apps

# Check Order Service (through gateway)
curl http://localhost:8080/api/order

# Check Product Service (through gateway)
curl http://localhost:8080/api/product
```

## Quick Reference

### Access Services
- **API Gateway:** http://localhost:8080
- **Eureka Dashboard:** http://localhost:8761
- **phpMyAdmin:** http://localhost:8081

### Default Credentials
- **MySQL:** admin / admin123
- **phpMyAdmin:** admin / admin123

### Check Service Registration
Open Eureka Dashboard and verify all services are registered:
```
http://localhost:8761
```

Look for:
- api-gateway
- order-service
- product-services
- inventoryservice

## Troubleshooting

### Service not accessible
1. Check if service is running: `jps` or `ps aux | grep java`
2. Check Eureka dashboard for registration
3. Verify port in application.properties
4. Check for port conflicts: `lsof -i :8080`

### Port already in use
```bash
# Find what's using the port
lsof -i :8081

# Kill the process
kill -9 <PID>
```

### Cannot find dynamic port
1. Open Eureka: http://localhost:8761
2. Find the service in the instances list
3. Look at the instance URL - shows actual port

