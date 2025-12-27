# 🚀 Manual Service Startup Guide

## Problem: Getting 404 Error

The 404 error occurs because **no services are currently running**. You need to start all services in the correct order.

## Prerequisites Check

Before starting, verify:

```bash
# 1. Check Java is installed
java -version

# 2. Check if any ports are in use
lsof -i :8080  # API Gateway
lsof -i :8761  # Eureka
lsof -i :8081  # Order Service
lsof -i :3306  # MySQL
lsof -i :27017 # MongoDB
```

## Quick Start (Manual Method)

### Step 1: Start Databases

#### Option A: Using Rancher Desktop
1. Open Rancher Desktop
2. Make sure it's running
3. Start containers from Rancher Desktop UI or command line:

```bash
# Start MySQL
docker run -d --name microservices-mysql \
  -e MYSQL_ROOT_PASSWORD=root \
  -e MYSQL_DATABASE=microservices_db \
  -e MYSQL_USER=admin \
  -e MYSQL_PASSWORD=admin123 \
  -p 3306:3306 \
  mysql:latest

# Start MongoDB  
docker run -d --name microservices-mongodb \
  -p 27017:27017 \
  mongo:latest

# Verify they're running
docker ps
```

#### Option B: If Docker doesn't work
Install MySQL and MongoDB locally and run them as services.

### Step 2: Start Services in Order

Open **5 separate terminal windows** and run these commands:

#### Terminal 1: Discovery Server (Eureka)
```bash
cd /Users/a3069001/Downloads/microservices
./gradlew :discovery-server:bootRun
```
**Wait until you see:** "Started DiscoveryServerApplication"
**Check:** http://localhost:8761

#### Terminal 2: Product Service
```bash
cd /Users/a3069001/Downloads/microservices
./gradlew :product_service:bootRun
```
**Wait until you see:** "Started ProductServiceApplication"

#### Terminal 3: Inventory Service
```bash
cd /Users/a3069001/Downloads/microservices
./gradlew :inventory-service:bootRun
```
**Wait until you see:** "Started InventoryServiceApplication"

#### Terminal 4: Order Service
```bash
cd /Users/a3069001/Downloads/microservices
./gradlew :order-service:bootRun
```
**Wait until you see:** "Started OrderServiceApplication"

#### Terminal 5: API Gateway
```bash
cd /Users/a3069001/Downloads/microservices
./gradlew :api-gateway:bootRun
```
**Wait until you see:** "Started ApiGatewayApplication"

### Step 3: Verify Everything is Running

#### Check Eureka Dashboard
Open browser: http://localhost:8761

You should see these services registered:
- API-GATEWAY
- ORDER-SERVICE
- PRODUCT-SERVICES
- INVENTORYSERVICE

#### Test API Gateway
```bash
curl http://localhost:8080/api/product
```

If you get a response (even empty array `[]`), the gateway is working!

## Troubleshooting Common Issues

### Issue 1: Port Already in Use

**Error:** "Port 8080 is already in use"

**Solution:**
```bash
# Find what's using the port
lsof -i :8080

# Kill the process
kill -9 <PID>
```

### Issue 2: Services Not Registering with Eureka

**Symptoms:** Services start but don't appear in Eureka dashboard

**Solutions:**
1. Wait 30 seconds - registration takes time
2. Check Eureka URL in application.properties:
   ```properties
   eureka.client.serviceUrl.defaultZone=http://localhost:8761/eureka
   ```
3. Restart the service

### Issue 3: MySQL Connection Refused

**Error:** "Connection refused to MySQL"

**Solutions:**
```bash
# Check if MySQL is running
docker ps | grep mysql

# If not running, start it
docker start microservices-mysql

# Or run a new container
docker run -d --name microservices-mysql \
  -e MYSQL_ROOT_PASSWORD=root \
  -e MYSQL_DATABASE=microservices_db \
  -e MYSQL_USER=admin \
  -e MYSQL_PASSWORD=admin123 \
  -p 3306:3306 \
  mysql:latest

# Wait 20 seconds for MySQL to be ready
sleep 20
```

### Issue 4: MongoDB Connection Failed

**Error:** "Failed to connect to MongoDB"

**Solutions:**
```bash
# Start MongoDB
docker run -d --name microservices-mongodb \
  -p 27017:27017 \
  mongo:latest

# Verify it's running
docker ps | grep mongo
```

### Issue 5: 404 Error After Starting Services

**Possible Causes:**

1. **API Gateway not started**
   - Check: http://localhost:8080
   - Solution: Start API Gateway

2. **Services not registered with Eureka**
   - Check: http://localhost:8761
   - Solution: Wait 30 seconds or restart services

3. **Wrong URL/Path**
   - Correct paths:
     - Products: `http://localhost:8080/api/product`
     - Orders: `http://localhost:8080/api/order`
   - Note: Must use `/api/` prefix

4. **Service crashed**
   - Check terminal for errors
   - Look for stack traces
   - Common issues:
     - Database connection failed
     - Port already in use
     - Missing dependencies

### Issue 6: Build Failures

**Error:** "Build failed"

**Solutions:**
```bash
# Clean and rebuild
cd /Users/a3069001/Downloads/microservices
./gradlew clean build -x test

# If that fails, try building each service individually
./gradlew :discovery-server:clean :discovery-server:build
./gradlew :api-gateway:clean :api-gateway:build
./gradlew :product_service:clean :product_service:build
./gradlew :inventory-service:clean :inventory-service:build
./gradlew :order-service:clean :order-service:build
```

## Quick Health Check Commands

```bash
# Check if Eureka is running
curl http://localhost:8761/actuator/health || curl http://localhost:8761

# Check if API Gateway is running  
curl http://localhost:8080/actuator/health || echo "Gateway not responding"

# Get all registered services from Eureka
curl http://localhost:8761/eureka/apps

# Test product service through gateway
curl http://localhost:8080/api/product

# Test creating a product
curl -X POST http://localhost:8080/api/product \
  -H "Content-Type: application/json" \
  -d '{"name":"Test","description":"Test product","price":"99.99"}'
```

## Service Startup Order (Important!)

Always start services in this order:

1. **Databases first** (MySQL, MongoDB)
2. **Discovery Server** (Eureka) - Wait for it to fully start
3. **Business Services** (Product, Inventory, Order) - Can start in parallel
4. **API Gateway last** - After business services are registered

## Configuration Summary

| Service | Port | URL |
|---------|------|-----|
| API Gateway | 8080 | http://localhost:8080 |
| Eureka | 8761 | http://localhost:8761 |
| Order Service | 8081 | http://localhost:8081/api/order |
| Product Service | Dynamic | Check Eureka |
| Inventory Service | Dynamic | Check Eureka |
| MySQL | 3306 | localhost:3306 |
| MongoDB | 27017 | localhost:27017 |

## What to Check if HTTP Requests Fail

1. ✅ **Databases running?** → `docker ps`
2. ✅ **Eureka running?** → http://localhost:8761
3. ✅ **Services registered?** → Check Eureka dashboard
4. ✅ **API Gateway running?** → http://localhost:8080
5. ✅ **Correct URL?** → Must use gateway URL with `/api/` prefix
6. ✅ **Environment selected?** → `local` in IntelliJ HTTP client

## Environment Variables in HTTP Files

Make sure you have selected the **`local`** environment in IntelliJ:

1. Open any `.http` file
2. Look at top-right corner
3. Select `local` from dropdown
4. Variables will resolve to:
   - `{{apiGateway}}` → http://localhost:8080
   - `{{discoveryServer}}` → http://localhost:8761

## Still Having Issues?

### Check Logs

Each service prints logs in its terminal. Look for:
- "Started [ServiceName]Application" - Service started successfully
- Red error messages - Configuration issues
- "Registering application" - Eureka registration
- "DiscoveryClient" messages - Service discovery working

### Common Error Messages

**"Connection refused"** → Database or Eureka not running  
**"Port already in use"** → Kill the process using that port  
**"Unable to register with Eureka"** → Check Eureka URL  
**"404 Not Found"** → Service not running or wrong URL  
**"503 Service Unavailable"** → Service registered but not ready  

## Success Indicators

You know everything is working when:

✅ Eureka dashboard shows all 4 services (at http://localhost:8761)  
✅ `curl http://localhost:8080/api/product` returns a response (even empty array)  
✅ No error messages in terminal windows  
✅ All services show "Started" in their logs  

## Next Steps After Successful Startup

1. Open IntelliJ IDEA
2. Navigate to `/httprequest` folder
3. Open `complete-workflow.http`
4. Select `local` environment
5. Click green arrows to execute requests
6. Start testing your APIs!

---

**Remember:** If you reboot your machine, you'll need to start everything again!

