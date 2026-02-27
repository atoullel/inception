NAME = inception

COMPOSE_FILE = srcs/docker-compose.yml
COMPOSE = docker-compose -f $(COMPOSE_FILE)

DATA_DIR = /home/alexis/data

all: up

prepare:
	mkdir -p $(DATA_DIR)/db_data
	mkdir -p $(DATA_DIR)/wp_data

up: prepare
	@echo "Starting containers..."
	$(COMPOSE) up --build

down:
	@echo "Stopping containers..."
	$(COMPOSE) down

build:
	@echo "Building images..."
	$(COMPOSE) build

clean:
	@echo "Stopping containers..."
	$(COMPOSE) down

fclean:
	@echo "Stopping containers and removing volumes..."
	$(COMPOSE) down -v
	sudo rm -rf $(DATA_DIR)/db_data
	sudo rm -rf $(DATA_DIR)/wp_data

re: fclean up

logs:
	$(COMPOSE) logs -f

ps:
	$(COMPOSE) ps

.PHONY: all up down build clean fclean re logs ps
