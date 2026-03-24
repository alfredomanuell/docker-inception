#!/bin/sh
set -e

chown -R mysql:mysql /var/lib/mysql /run/mysqld

if [ ! -d /var/lib/mysql/mysql ]; then
  mariadb-install-db
fi
 
export MYSQL_ADMIN_PASSWORD=$(cat /run/secrets/admin_password); 
export MYSQL_PASSWORD=$(cat /run/secrets/db_password);
export MYSQL_ROOT_PASSWORD=$(cat /run/secrets/root_password); 

envsubst < /Docker_init/init.template.sql > /Docker_init/init.sql;

exec mariadbd
