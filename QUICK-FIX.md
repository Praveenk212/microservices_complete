# 🎯 QUICK FIX FOR 404 ERROR

## The Problem
**You're getting 404 errors because NO SERVICES ARE RUNNING!**

## The Solution
Start all services in 6 separate terminal windows.

## Quick Start Commands

### Terminal 1 - Databases
```bash
docker run -d --name microservices-mysql -e MYSQL_ROOT_PASSWORD=root -e MYSQL_DATABASE=microservices_db -e MYSQL_USER=admin -e MYSQL_PASSWORD=admin123 -p 3306:3306 mysql:latest
docker run -d --name microservices-mongodb -p 27017:27017 mongo:latest
```
**Wait 30 seconds**

### Terminal 2 - Eureka (Discovery Server)
```bash
cd /Users/a3069001/Downloads/microservices
./gradlew :discovery-server:bootRun
```
**Wait for "Started DiscoveryServerApplication"**  
**Check:** http://localhost:8761

### Terminal 3 - Product Service
```bash
cd /Users/a3069001/Downloads/microservices
./gradlew :product_service:bootRun
```
**Wait for "Started ProductServiceApplication"**

### Terminal 4 - Inventory Service
```bash
cd /Users/a3069001/Downloads/microservices
./gradlew :inventory-service:bootRun
```
**Wait for "Started InventoryServiceApplication"**

### Terminal 5 - Order Service
```bash
cd /Users/a3069001/Downloads/microservices
./gradlew :order-service:bootRun
```
**Wait for "Started OrderServiceApplication"**

### Terminal 6 - API Gateway
```bash
cd /Users/a3069001/Downloads/microservices
./gradlew :api-gateway:bootRun
```
**Wait for "Started ApiGatewayApplication"**

## Verify It Works

```bash
# Open new terminal and test
curl http://localhost:8080/api/product
```

**Expected:** `[]` or list of products (NOT 404!)

## Check Eureka Dashboard
Open: http://localhost:8761

Should show **4 services**:
- API-GATEWAY
- ORDER-SERVICE
- PRODUCT-SERVICES
- INVENTORYSERVICE

## Then Test HTTP Requests

1. Open IntelliJ IDEA
2. Go to: `httprequest/product-service.http`
3. Select `local` environment
4. Click green ▶ arrow to create product

## Full Details
See: **START-GUIDE.md** for complete step-by-step instructions

## Stop Everything
```bash
# Press Ctrl+C in each terminal
# Then stop Docker:
docker stop microservices-mysql microservices-mongodb
docker rm microservices-mysql microservices-mongodb
```

---

**Remember:** Keep all terminal windows open while testing! Services stop if you close them.

