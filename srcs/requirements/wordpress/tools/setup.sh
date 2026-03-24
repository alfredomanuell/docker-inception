#!/bin/bash

export WP_ADMIN_PASSWORD=$(cat /run/secrets/admin_password); 
export MYSQL_PASSWORD=$(cat /run/secrets/db_password);
export WP_USER_PASSWORD=$(cat /run/secrets/user_password); 

cd /var/www/html;
wp core download --allow-root
 
wp config create --dbname=${MYSQL_DATABASE} --dbuser=${MYSQL_ADMIN_USER} --dbhost=${DB_HOST} --dbpass="${WP_ADMIN_PASSWORD}" --path=/var/www/html --allow-root

wp core install --url="${DOMAIN_NAME}" --title="Inception" --admin_user="${MYSQL_ADMIN_USER}" --admin_password="${WP_ADMIN_PASSWORD}" --admin_email="${WP_ADMIN_EMAIL}" --skip-email --allow-root

wp user create "${WP_USER}" "${WP_USER_EMAIL}" --role=author --user_pass="${WP_USER_PASSWORD}" --path=/var/www/html --allow-root

php-fpm8.2 -F