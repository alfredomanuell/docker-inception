#!/bin/sh
set -e 

if [ -z "${DOMAIN_NAME}" ]; then
	echo "DOMAIN_NAME must be set" >&2
	exit 1
fi

export SERVER_NAME="${DOMAIN_NAME}"
mkdir -p /etc/nginx/sites-available /etc/nginx/sites-enabled

rm -f /etc/nginx/sites-enabled/*
envsubst '${SERVER_NAME}' < /templates/default.conf.template > /etc/nginx/sites-available/inception.conf
ln -sf /etc/nginx/sites-available/inception.conf /etc/nginx/sites-enabled/inception.conf

exec nginx -g "daemon off;"
