NAME = inception

CERT_DIR = srcs/requirements/nginx/tools
CERT_KEY = $(CERT_DIR)/usisman.42.fr.key
CERT_CRT = $(CERT_DIR)/usisman.42.fr.crt

DATA_DIR = /home/${USER}/data
DB_DIR = $(DATA_DIR)/mariadb
WP_DIR = $(DATA_DIR)/wordpress

all: dirs certs
	@printf "Building and setting configuration for ${NAME}...\n"
	@docker-compose -f srcs/docker-compose.yml --env-file srcs/.env up -d --build

dirs:
	@mkdir -p $(DB_DIR)
	@mkdir -p $(WP_DIR)

certs:
	@mkdir -p $(CERT_DIR)
	@if [ ! -f $(CERT_KEY) ] || [ ! -f $(CERT_CRT) ]; then \
		printf "Generating SSL certificates...\n"; \
		openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
			-subj "/C=TR/ST=Istanbul/L=Istanbul/O=42/OU=student/CN=usisman.42.fr" \
			-keyout $(CERT_KEY) \
			-out $(CERT_CRT); \
	else \
		printf "SSL certificates already exist, skipping generation.\n"; \
	fi

down:
	@printf "Stopping ${NAME}...\n"
	@docker-compose -f srcs/docker-compose.yml down

clean: down
	@printf "Stopping and cleaning up dangling docker resources of ${NAME}...\n"
	@docker system prune -a --force

fclean: down
	@printf "Complete cleanup of docker resources and certificates (volumes/data preserved)\n"
	@docker stop $$(docker ps -qa) || true
	@docker system prune --all --force
	@docker network prune --force
	@docker image prune --all --force
	@docker container prune --force
	@docker builder prune --all --force
	@rm -rf $(CERT_DIR)

vclean: fclean
	@printf "Cleaning volumes and host data directories...\n"
	@if [ -d "$(DATA_DIR)" ]; then sudo rm -rf $(DATA_DIR); fi
	@if [ -n "$$(docker volume ls -q)" ]; then docker volume rm $$(docker volume ls -q); fi

re: fclean all

.PHONY: all dirs certs build down re clean fclean vclean
