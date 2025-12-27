# ✅ STEP-BY-STEP: Fix Your 404 Error

## Current Problem
You're getting 404 errors because **NO SERVICES ARE RUNNING**.

## Solution: Start Services Manually

Follow these steps **EXACTLY** in order:

---

## 📋 STEP 1: Open 6 Terminal Windows

You need 6 separate terminal windows/tabs. Label them:
1. **Databases**
2. **Eureka**
3. **Product**
4. **Inventory**
5. **Order**
6. **Gateway**

---

## 🗄️ STEP 2: Start Databases (Terminal 1)

### Using Rancher Desktop:

**Make sure Rancher Desktop is running first!**

Then in Terminal 1, run:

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

You should see both containers running.

**Wait 30 seconds** for MySQL to fully initialize.

---

## 🔍 STEP 3: Start Discovery Server - Eureka (Terminal 2)

In Terminal 2:

```bash
cd /Users/a3069001/Downloads/microservices
./gradlew :discovery-server:bootRun
```

**WAIT** until you see this message:
```
Started DiscoveryServerApplication in X.XXX seconds
```

**Then open browser:** http://localhost:8761

You should see the Eureka dashboard.

**KEEP THIS TERMINAL OPEN!** Don't close it.

---

## 📦 STEP 4: Start Product Service (Terminal 3)

In Terminal 3:

```bash
cd /Users/a3069001/Downloads/microservices
./gradlew :product_service:bootRun
```

**WAIT** until you see:
```
Started ProductServiceApplication in X.XXX seconds
```

After 30 seconds, refresh Eureka dashboard - you should see `PRODUCT-SERVICES` registered.

**KEEP THIS TERMINAL OPEN!**

---

## 📊 STEP 5: Start Inventory Service (Terminal 4)

In Terminal 4:

```bash
cd /Users/a3069001/Downloads/microservices
./gradlew :inventory-service:bootRun
```

**WAIT** until you see:
```
Started InventoryServiceApplication in X.XXX seconds
```

Refresh Eureka - you should see `INVENTORYSERVICE` registered.

**KEEP THIS TERMINAL OPEN!**

---

## 🛒 STEP 6: Start Order Service (Terminal 5)

In Terminal 5:

```bash
cd /Users/a3069001/Downloads/microservices
./gradlew :order-service:bootRun
```

**WAIT** until you see:
```
Started OrderServiceApplication in X.XXX seconds
```

Refresh Eureka - you should see `ORDER-SERVICE` registered.

**KEEP THIS TERMINAL OPEN!**

---

## 🌐 STEP 7: Start API Gateway (Terminal 6)

In Terminal 6:

```bash
cd /Users/a3069001/Downloads/microservices
./gradlew :api-gateway:bootRun
```

**WAIT** until you see:
```
Started ApiGatewayApplication in X.XXX seconds
```

Refresh Eureka - you should see `API-GATEWAY` registered.

**KEEP THIS TERMINAL OPEN!**

---

## ✅ STEP 8: Verify Everything Works

### Check Eureka Dashboard
Open: http://localhost:8761

You should see **4 services** registered:
- ✅ API-GATEWAY
- ✅ ORDER-SERVICE  
- ✅ PRODUCT-SERVICES
- ✅ INVENTORYSERVICE

### Test API Gateway

Open a **NEW** terminal (Terminal 7) and run:

```bash
# Test if gateway is running
curl http://localhost:8080/api/product
```

**Expected result:** `[]` (empty array) or list of products

If you see this, **YOUR API GATEWAY IS WORKING!** 🎉

---

## 🧪 STEP 9: Test with HTTP Requests

Now open IntelliJ IDEA:

1. Navigate to: `/Users/a3069001/Downloads/microservices/httprequest/`
2. Open: `product-service.http`
3. Select environment: `local` (top-right dropdown)
4. Click the green ▶ arrow next to "Create a new product"
5. You should get HTTP 201 Created

Then try:
- `GET` products - should show your created product
- Create an order in `order-service.http`

---

## 🔥 Common Issues & Solutions

### Issue: "Port 8761 already in use"

This happens if Gradle didn't cleanproperly. Solution:

```bash
# Kill any Java processes
pkill -f java

# Or kill specific port
lsof -ti:8761 | xargs kill -9

# Then try starting Eureka again
```

### Issue: "Cannot connect to MySQL"

MySQL takes time to start. Wait 30 seconds after starting the container.

Check if it's running:
```bash
docker ps | grep mysql
```

If not running:
```bash
docker start microservices-mysql
```

### Issue: Services not showing in Eureka

- **Wait 30-60 seconds** - registration takes time
- Check the service terminal for errors
- Look for "Registering application" message in logs

### Issue: Still getting 404

Check this checklist:
1. ✅ Is Eureka running? → http://localhost:8761
2. ✅ Are all 4 services registered in Eureka?
3. ✅ Is API Gateway running? → `curl http://localhost:8080`
4. ✅ Are you using correct URL? → `http://localhost:8080/api/product`
5. ✅ Is `local` environment selected in IntelliJ HTTP client?

### Issue: Build fails

```bash
cd /Users/a3069001/Downloads/microservices
./gradlew clean build -x test
```

---

## 📊 Quick Reference

| Service | Terminal | Port | URL | Check |
|---------|----------|------|-----|-------|
| MySQL | 1 | 3306 | - | `docker ps` |
| MongoDB | 1 | 27017 | - | `docker ps` |
| Eureka | 2 | 8761 | http://localhost:8761 | Browser |
| Product | 3 | Dynamic | Check Eureka | Eureka dashboard |
| Inventory | 4 | Dynamic | Check Eureka | Eureka dashboard |
| Order | 5 | 8081 | - | Eureka dashboard |
| Gateway | 6 | 8080 | http://localhost:8080 | `curl` command |

---

## 🎯 Success Checklist

Before testing HTTP requests, verify:

- [ ] Docker containers running (`docker ps` shows mysql and mongo)
- [ ] Terminal 2 shows "Started DiscoveryServerApplication"  
- [ ] Terminal 3 shows "Started ProductServiceApplication"
- [ ] Terminal 4 shows "Started InventoryServiceApplication"
- [ ] Terminal 5 shows "Started OrderServiceApplication"
- [ ] Terminal 6 shows "Started ApiGatewayApplication"
- [ ] Eureka dashboard shows 4 registered services
- [ ] `curl http://localhost:8080/api/product` returns response (not 404)

---

## 🚀 After Everything is Running

1. Open IntelliJ IDEA
2. Go to: `/Users/a3069001/Downloads/microservices/httprequest/`
3. Open: `complete-workflow.http`
4. Select: `local` environment (dropdown in top-right)
5. Run each request by clicking the green ▶ arrow
6. Start from Step 2.1 (Create iPhone 13)

---

## 💡 Pro Tips

1. **Don't close terminal windows** - services will stop
2. **Wait for "Started" message** before proceeding to next service
3. **Check Eureka dashboard** after each service starts
4. **Services take 15-30 seconds** to register with Eureka
5. **If something fails**, check that terminal's output for error messages

---

## 🛑 To Stop Everything

When you're done testing:

1. Press `Ctrl+C` in each terminal (2-6) to stop services
2. Stop Docker containers:
```bash
docker stop microservices-mysql microservices-mongodb
docker rm microservices-mysql microservices-mongodb
```

Or use the stop script:
```bash
cd /Users/a3069001/Downloads/microservices
./stop-services.sh
```

---

## 📝 Summary

**The 404 error happens because services aren't running.**

**Solution:** Start all 6 services manually in separate terminals in this order:
1. Databases (MySQL, MongoDB)
2. Eureka
3. Product Service
4. Inventory Service
5. Order Service
6. API Gateway

**Then test:** http://localhost:8080/api/product

**You'll know it works when:** You get `[]` or actual data, not 404!

---

**Good luck! 🍀 Follow these steps carefully and your services will work!**

