.PHONY: help mysql-start mysql-stop mysql-restart mysql-logs mysql-clean mysql-backup mysql-shell

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Available targets:'
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'

mysql-start: ## Start MySQL container
	@echo "Starting MySQL container..."
	docker-compose up -d
	@echo "Waiting for MySQL to be ready..."
	@sleep 5
	@docker-compose ps
	@echo "\nMySQL is running!"
	@echo "  - MySQL: localhost:3306"
	@echo "  - phpMyAdmin: http://localhost:8081"
	@echo "  - Username: admin"
	@echo "  - Password: admin123"

mysql-stop: ## Stop MySQL container
	@echo "Stopping MySQL container..."
	docker-compose stop

mysql-restart: ## Restart MySQL container
	@echo "Restarting MySQL container..."
	docker-compose restart

mysql-logs: ## View MySQL logs
	docker-compose logs -f mysql

mysql-clean: ## Stop and remove MySQL container and volumes (WARNING: deletes all data)
	@echo "WARNING: This will delete all MySQL data!"
	@read -p "Are you sure? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		docker-compose down -v; \
		echo "MySQL container and data removed."; \
	fi

mysql-backup: ## Backup all databases
	@echo "Creating backup..."
	@mkdir -p backups
	@docker exec microservices-mysql mysqldump -u admin -padmin123 --all-databases > backups/backup_$$(date +%Y%m%d_%H%M%S).sql
	@echo "Backup created in backups/ directory"

mysql-shell: ## Open MySQL shell
	docker exec -it microservices-mysql mysql -u admin -padmin123

mysql-status: ## Check MySQL container status
	@docker-compose ps

