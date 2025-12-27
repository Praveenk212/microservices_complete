# MySQL Docker Setup for Microservices

This setup provides a MySQL 8.0 container with phpMyAdmin for easy database management, configured for your microservices architecture.

## Prerequisites

- Rancher Desktop installed and running
- Docker Compose available (comes with Rancher Desktop)

## What's Included

1. **MySQL 8.0 Container**
   - Port: 3306
   - Root Password: `root`
   - Admin User: `admin`
   - Admin Password: `admin123`
   - Pre-configured databases:
     - `product_service` (if switching from MongoDB)
     - `order_service`
     - `inventory_service`

2. **phpMyAdmin** (Optional Web UI)
   - Port: 8081
   - Access: http://localhost:8081
   - Login with: admin / admin123

## How to Use with Rancher Desktop

### Option 1: Using Docker Compose (Recommended)

1. **Start Rancher Desktop** (if not already running)

2. **Navigate to the project directory:**
   ```bash
   cd /Users/a3069001/Downloads/microservices
   ```

3. **Start MySQL container:**
   ```bash
   docker-compose up -d
   ```

4. **Verify containers are running:**
   ```bash
   docker ps
   ```

5. **View logs (optional):**
   ```bash
   docker-compose logs -f mysql
   ```

6. **Stop containers:**
   ```bash
   docker-compose down
   ```

7. **Stop and remove data (clean start):**
   ```bash
   docker-compose down -v
   ```

### Option 2: Using Rancher Desktop UI

1. Open Rancher Desktop
2. Go to **Images** tab
3. Pull `mysql:8.0` image
4. Go to **Containers** tab
5. Click **Run** and configure:
   - Image: `mysql:8.0`
   - Port: `3306:3306`
   - Environment variables:
     - `MYSQL_ROOT_PASSWORD=root`
     - `MYSQL_DATABASE=microservices_db`
     - `MYSQL_USER=admin`
     - `MYSQL_PASSWORD=admin123`

## Database Connection Details

Update your `application.properties` files with these settings:

### For Order Service and Inventory Service
```properties
spring.datasource.url=jdbc:mysql://localhost:3306/order_service
spring.datasource.username=admin
spring.datasource.password=admin123
spring.datasource.driver-class-name=com.mysql.cj.jdbc.Driver
spring.jpa.hibernate.ddl-auto=update
spring.jpa.show-sql=true
```

Replace `order_service` with `inventory_service` for the inventory service.

## Initial Data

The MySQL container comes pre-loaded with:
- Sample inventory items (iPhone_13, iPad_Air, MacBook_Pro, etc.)
- Database schemas for all services
- Proper user permissions

## Accessing phpMyAdmin

1. Open browser: http://localhost:8081
2. Login:
   - Server: `mysql`
   - Username: `admin`
   - Password: `admin123`

## Troubleshooting

### Container won't start
```bash
# Check if port 3306 is already in use
lsof -i :3306

# View container logs
docker-compose logs mysql
```

### Connection refused from Spring Boot
- Ensure container is running: `docker ps`
- Check application.properties has correct host (localhost or host.docker.internal)
- Verify MySQL is healthy: `docker-compose ps`

### Reset everything
```bash
# Stop and remove all containers and volumes
docker-compose down -v

# Start fresh
docker-compose up -d
```

## Managing Data

### Backup database
```bash
docker exec microservices-mysql mysqldump -u admin -padmin123 order_service > backup.sql
```

### Restore database
```bash
docker exec -i microservices-mysql mysql -u admin -padmin123 order_service < backup.sql
```

### Access MySQL CLI
```bash
docker exec -it microservices-mysql mysql -u admin -padmin123
```

## Network Configuration

All containers are on the `microservices-network` bridge network, making it easy to connect your Spring Boot services running in Docker.

If running Spring Boot locally (not in Docker), use `localhost:3306`.
If running Spring Boot in Docker, use `mysql:3306` as the host.

## Notes

- Data persists in the `mysql_data` Docker volume
- The `init-db` folder contains SQL scripts that run on first startup
- You can add more initialization scripts by adding `.sql` files to `init-db/`

