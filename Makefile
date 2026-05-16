DOCKER = docker compose -f srcs/docker-compose.yml --env-file srcs/.env

all: up

up:
	@test -f srcs/.env || (echo "Missing srcs/.env — copy srcs/.env.example and edit." >&2; exit 1)
	@set -a && . ./srcs/.env && set +a && \
		test -n "$$DATA_ROOT" || (echo "DATA_ROOT must be set in srcs/.env (e.g. /home/<login>/data)" >&2; exit 1) && \
		mkdir -p "$$DATA_ROOT/mariadb" "$$DATA_ROOT/wordpress"
	$(DOCKER) up --build -d

down:
	$(DOCKER) down

fclean: down
	$(DOCKER) down -v --rmi all --remove-orphans
	@if [ -f srcs/.env ]; then set -a && . ./srcs/.env && set +a && sudo rm -rf "$$DATA_ROOT/mariadb" "$$DATA_ROOT/wordpress"; fi

re: fclean all
