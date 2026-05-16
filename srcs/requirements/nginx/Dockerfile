FROM debian:bookworm-slim

ARG TLS_CN=localhost

RUN apt-get update \
	&& apt-get install -y --no-install-recommends nginx openssl gettext-base \
	&& rm -rf /var/lib/apt/lists/* \
	&& rm -f /etc/nginx/sites-enabled/default /etc/nginx/sites-available/default

RUN openssl req -x509 -nodes -newkey rsa:2048 -days 825 \
	-keyout /etc/ssl/private/inception.key \
	-out /etc/ssl/certs/inception.crt \
	-subj "/CN=${TLS_CN}"

COPY conf/default.conf.template /templates/default.conf.template
COPY tools/nginx-entrypoint.sh /nginx-entrypoint.sh
RUN chmod +x /nginx-entrypoint.sh

WORKDIR /

ENTRYPOINT ["/nginx-entrypoint.sh"]
