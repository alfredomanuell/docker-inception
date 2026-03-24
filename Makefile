DOCKER = docker compose -f srcs/docker-compose.yml
all: up

up:
	mkdir -p /home/achivela/data/mariadb
	$(DOCKER) up --build -d
down:
	$(DOCKER) down

fclean: down
	$(DOCKER) down -v --rmi all --remove-orphans
	sudo rm -rf /home/achivela/data/mariadb
re: fclean all




