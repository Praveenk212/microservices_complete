# Quick Start Guide - MySQL Container for Rancher Desktop

## 🚀 Quick Start (3 Steps)

### 1. Start MySQL Container
```bash
cd /Users/a3069001/Downloads/microservices
docker-compose up -d
```

### 2. Wait for MySQL to be Ready (~10 seconds)
```bash
docker-compose logs -f mysql
# Press Ctrl+C when you see "ready for connections"
```

### 3. Verify It's Running
```bash
docker ps
```

You should see:
- `microservices-mysql` running on port 3306
- `microservices-phpmyadmin` running on port 8081

## 📊 Access Your Database

### Option A: Using phpMyAdmin (Web Interface)
1. Open browser: http://localhost:8081
2. Login:
   - Username: `admin`
   - Password: `admin123`

### Option B: Using MySQL CLI
```bash
docker exec -it microservices-mysql mysql -u admin -padmin123
```

### Option C: From Your Spring Boot Apps
Update your `application.properties`:
```properties
spring.datasource.url=jdbc:mysql://localhost:3306/order_service
spring.datasource.username=admin
spring.datasource.password=admin123
```

## 🎯 Pre-configured Databases

Your MySQL container already has these databases ready:
- ✅ `order_service` - For Order Service
- ✅ `inventory_service` - For Inventory Service (with sample data!)
- ✅ `product_service` - For Product Service (if switching from MongoDB)

### Sample Inventory Data Included:
- iPhone_13 (100 units)
- iPhone_13_red (50 units)
- iPad_Air (75 units)
- MacBook_Pro (30 units)
- AirPods_Pro (200 units)

## 🛠 Common Commands

### Using Makefile (Easy Way)
```bash
make mysql-start      # Start MySQL
make mysql-stop       # Stop MySQL
make mysql-restart    # Restart MySQL
make mysql-logs       # View logs
make mysql-shell      # Open MySQL CLI
make mysql-status     # Check status
make mysql-backup     # Backup databases
make mysql-clean      # Remove everything (WARNING: deletes data!)
make help            # Show all commands
```

### Using Docker Compose (Manual Way)
```bash
docker-compose up -d              # Start containers
docker-compose down               # Stop containers
docker-compose down -v            # Stop and remove data
docker-compose ps                 # Check status
docker-compose logs -f mysql      # View logs
docker-compose restart mysql      # Restart MySQL
```

## 🔍 Verify Everything Works

### Test 1: Check if MySQL is accessible
```bash
docker exec microservices-mysql mysql -u admin -padmin123 -e "SHOW DATABASES;"
```

Expected output:
```
+--------------------+
| Database           |
+--------------------+
| information_schema |
| inventory_service  |
| microservices_db   |
| order_service      |
| performance_schema |
| product_service    |
+--------------------+
```

### Test 2: Check inventory data
```bash
docker exec microservices-mysql mysql -u admin -padmin123 inventory_service -e "SELECT * FROM t_inventory;"
```

### Test 3: Access phpMyAdmin
Open http://localhost:8081 in your browser

## 🔧 Troubleshooting

### Port 3306 already in use?
```bash
# Find what's using the port
lsof -i :3306

# Stop existing MySQL (if you have one)
brew services stop mysql
# or
sudo systemctl stop mysql
```

### Container won't start?
```bash
# Check logs
docker-compose logs mysql

# Remove and start fresh
docker-compose down -v
docker-compose up -d
```

### Can't connect from Spring Boot?
1. Verify container is running: `docker ps`
2. Check connection string uses `localhost:3306`
3. Verify username/password: `admin` / `admin123`

## 📝 Next Steps

1. ✅ MySQL is running
2. Update your `application.properties` files in:
   - `order-service/src/main/resources/application.properties`
   - `inventory-service/src/main/resources/application.properties`
3. Start your Spring Boot applications
4. Test your APIs!

## 🛑 Stop Everything

```bash
docker-compose down
```

To also delete all data:
```bash
docker-compose down -v
```

---

**Need Help?** Check `DOCKER-MYSQL-README.md` for detailed documentation.

