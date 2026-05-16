FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
	ca-certificates \
	tini \
	wget \
	curl \
	php8.2-fpm \
	php8.2-cli \
	php8.2-mysql \
	php8.2-curl \
	php8.2-gd \
	php8.2-mbstring \
	php8.2-zip \
	php8.2-intl \
	libpng-dev \
	libjpeg-dev \
	&& rm -rf /var/lib/apt/lists/*

RUN mkdir -p /opt/wp-base \
	&& wget -q https://wordpress.org/latest.tar.gz \
	&& tar -xzf latest.tar.gz \
	&& cp -R wordpress/* /opt/wp-base/ \
	&& rm -rf latest.tar.gz wordpress \
	&& chown -R www-data:www-data /opt/wp-base

RUN curl -fsSL -o /usr/local/bin/wp https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
	&& chmod +x /usr/local/bin/wp

COPY tools/setup.sh /setup.sh
RUN chmod +x /setup.sh

COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf

WORKDIR /

ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["/setup.sh"]
