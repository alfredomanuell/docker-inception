FROM debian:bookworm
 
RUN apt-get update && apt-get install -y ca-certificates tini\
    wget \
    curl \
    php \
    php-fpm \
    php-mysql \
    php-curl \
    php-gd \
    php-mbstring \
    php-zip \
    php-intl \
    libpng-dev \
    libjpeg-dev \
    git
 
RUN rm -rf /var/www/html/* \
    && wget https://wordpress.org/latest.tar.gz \
    && tar -xvzf latest.tar.gz \
    && cp -R wordpress/* /var/www/html/ \
    && chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html
 
RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp
 
COPY tools/setup.sh /setup.sh
RUN chmod +x /setup.sh

COPY conf/www.conf /etc/php/8.2/fpm/pool.d
 
WORKDIR /
 
ENTRYPOINT [ "/usr/bin/tini", "--" ]
CMD [ "/setup.sh" ]