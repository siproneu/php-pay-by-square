FROM php:8.3.36-apache
RUN apt-get update && apt-get install -y \
        libfreetype-dev \
        libjpeg62-turbo-dev \
        libpng-dev \
        xz-utils \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) gd
COPY . /var/www/html/
RUN mkdir -p /tmp/phpqrcode/cache /tmp/phpqrcode/log && \
    chown -R www-data:www-data /tmp/phpqrcode && \
    chmod -R 755 /tmp/phpqrcode
# Errors go to the Apache error log (stderr, so the container log), never
# into the response body. error_log is left unset on purpose: mod_php then
# logs through Apache, which can write to stderr as www-data.
RUN { echo 'display_errors=Off'; \
      echo 'log_errors=On'; \
    } > /usr/local/etc/php/conf.d/zz-bysquare.ini
