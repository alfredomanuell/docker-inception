#!/bin/sh
set -e

chown -R mysql:mysql /var/lib/mysql /run/mysqld

export MYSQL_ADMIN_PASSWORD
export MYSQL_PASSWORD
export MYSQL_ROOT_PASSWORD
MYSQL_ADMIN_PASSWORD=$(cat /run/secrets/admin_password)
MYSQL_PASSWORD=$(cat /run/secrets/db_password)
MYSQL_ROOT_PASSWORD=$(cat /run/secrets/root_password)

export MYSQL_DATABASE
export MYSQL_USER
export MYSQL_ADMIN_USER

envsubst < /Docker_init/init.template.sql > /Docker_init/init.sql

if [ ! -d /var/lib/mysql/mysql ]; then
	mariadb-install-db --user=mysql --datadir=/var/lib/mysql >/dev/null

	mariadbd --user=mysql --datadir=/var/lib/mysql \
		--skip-networking \
		--socket=/run/mysqld/mysqld.sock \
		--pid-file=/run/mysqld/mysqld.pid &
	mariapid=$!

	i=0
	while ! mariadb-admin ping --protocol=socket --socket=/run/mysqld/mysqld.sock --silent 2>/dev/null; do
		i=$((i + 1))
		if [ "$i" -gt 60 ]; then
			echo "MariaDB bootstrap start failed" >&2
			exit 1
		fi
		sleep 1
	done

	mariadb --protocol=socket --socket=/run/mysqld/mysqld.sock -u root < /Docker_init/init.sql

	mariadb-admin --protocol=socket --socket=/run/mysqld/mysqld.sock shutdown
	wait "$mariapid" || true
fi

exec mariadbd --user=mysql --datadir=/var/lib/mysql
