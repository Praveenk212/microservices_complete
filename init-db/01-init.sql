-- Initialize databases for microservices
CREATE DATABASE IF NOT EXISTS product_service;
CREATE DATABASE IF NOT EXISTS order_service;
CREATE DATABASE IF NOT EXISTS inventory_service;

-- Grant privileges to admin user
GRANT ALL PRIVILEGES ON product_service.* TO 'admin'@'%';
GRANT ALL PRIVILEGES ON order_service.* TO 'admin'@'%';
GRANT ALL PRIVILEGES ON inventory_service.* TO 'admin'@'%';

FLUSH PRIVILEGES;

-- Use inventory_service database and create initial data
USE inventory_service;

CREATE TABLE IF NOT EXISTS t_inventory (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    sku_code VARCHAR(255),
    quantity INT
);

-- Insert sample inventory data
INSERT INTO t_inventory (sku_code, quantity) VALUES
('iPhone_13', 100),
('iPhone_13_red', 50),
('iPad_Air', 75),
('MacBook_Pro', 30),
('AirPods_Pro', 200);

-- Use order_service database
USE order_service;

CREATE TABLE IF NOT EXISTS t_order (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    order_number VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS t_order_line_items (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    sku_code VARCHAR(255),
    price DECIMAL(19, 2),
    quantity INT
);

-- Use product_service database (if not using MongoDB)
-- Note: product_service uses MongoDB by default based on the configuration
-- This is here for reference if you switch to MySQL

SELECT 'Databases initialized successfully!' AS message;

