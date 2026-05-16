FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
	mariadb-client \
	mariadb-server \
	gettext-base \
	&& rm -rf /var/lib/apt/lists/*

RUN mkdir -p /var/lib/mysql /run/mysqld \
	&& chown -R mysql:mysql /var/lib/mysql /run/mysqld

COPY conf/my.cnf /etc/mysql/mariadb.conf.d/50-server.cnf
RUN mkdir -p /Docker_init
COPY conf/init.template.sql /Docker_init/
COPY tools/setup.sh /setup.sh
RUN chmod +x /setup.sh
COPY conf/mariadb.cnf /etc/mysql/mariadb.cnf

WORKDIR /

ENTRYPOINT ["/setup.sh"]
