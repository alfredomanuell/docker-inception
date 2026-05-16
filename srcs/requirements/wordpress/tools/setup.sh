#!/bin/bash
set -e

export WP_SITE_ADMIN_PASSWORD
export MYSQL_PASSWORD
export WP_AUTHOR_PASSWORD
WP_SITE_ADMIN_PASSWORD=$(cat /run/secrets/admin_password)
MYSQL_PASSWORD=$(cat /run/secrets/db_password)
WP_AUTHOR_PASSWORD=$(cat /run/secrets/user_password)

if ! install -o www-data -g www-data -d /var/www/html 2>/dev/null; then
	mkdir -p /var/www/html
	chown www-data:www-data /var/www/html
fi

if [ ! -f /var/www/html/wp-load.php ]; then
	find /var/www/html -mindepth 1 -delete 2>/dev/null || true
	cp -a /opt/wp-base/. /var/www/html/
	chown -R www-data:www-data /var/www/html
fi

cd /var/www/html

until bash -c "cat < /dev/null > /dev/tcp/${DB_HOST}/3306" 2>/dev/null; do
	sleep 2
done

if [ ! -f wp-config.php ]; then
	wp config create \
		--dbname="${MYSQL_DATABASE}" \
		--dbuser="${MYSQL_USER}" \
		--dbpass="${MYSQL_PASSWORD}" \
		--dbhost="${DB_HOST}" \
		--path=/var/www/html \
		--allow-root \
		--skip-check
fi

if ! wp core is-installed --path=/var/www/html --allow-root 2>/dev/null; then
	wp core install \
		--url="https://${DOMAIN_NAME}" \
		--title="${WP_SITE_TITLE:-Inception}" \
		--admin_user="${WP_ADMIN_LOGIN}" \
		--admin_password="${WP_SITE_ADMIN_PASSWORD}" \
		--admin_email="${WP_ADMIN_EMAIL}" \
		--skip-email \
		--path=/var/www/html \
		--allow-root
	wp user create "${WP_AUTHOR_LOGIN}" "${WP_AUTHOR_EMAIL}" \
		--role=author \
		--user_pass="${WP_AUTHOR_PASSWORD}" \
		--path=/var/www/html \
		--allow-root
fi

if wp core is-installed --path=/var/www/html --allow-root 2>/dev/null; then
	if ! wp user get "${WP_AUTHOR_LOGIN}" --path=/var/www/html --allow-root --field=ID >/dev/null 2>&1; then
		wp user create "${WP_AUTHOR_LOGIN}" "${WP_AUTHOR_EMAIL}" \
			--role=author \
			--user_pass="${WP_AUTHOR_PASSWORD}" \
			--path=/var/www/html \
			--allow-root
	fi
fi

exec php-fpm8.2 -F
