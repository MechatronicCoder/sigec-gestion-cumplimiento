# Imagen de producción de SIGEC: Nginx, PHP-FPM, el código y el frontend compilado.
# La configuración llega por variables de entorno; la misma imagen sirve para dev, test y prod.

# 1. Frontend compilado
FROM node:22-alpine AS frontend
WORKDIR /app
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY frontend/ ./
RUN npm run build

# 2. PHP con sus extensiones y Nginx
FROM php:8.4-fpm-alpine AS base
RUN apk add --no-cache bash nginx freetype icu-libs libpng libzip \
    && apk add --no-cache --virtual .build-deps $PHPIZE_DEPS freetype-dev icu-dev libpng-dev libzip-dev \
    && docker-php-ext-configure gd --with-freetype \
    && docker-php-ext-install -j"$(nproc)" bcmath exif gd intl opcache pcntl pdo_mysql zip \
    && apk del .build-deps \
    && mv "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini"
WORKDIR /var/www/html

# 3. Dependencias de PHP, sin las de desarrollo
FROM base AS vendor
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
COPY backend/composer.json backend/composer.lock ./
RUN composer install --no-dev --no-scripts --no-autoloader --no-interaction --no-progress --prefer-dist
COPY backend/ ./
RUN composer dump-autoload --no-dev --optimize

# 4. Imagen final
FROM base
COPY docker/nginx.conf /etc/nginx/nginx.conf
COPY docker/php.ini "$PHP_INI_DIR/conf.d/zz-sigec.ini"
COPY docker/php-fpm.conf /usr/local/etc/php-fpm.d/zz-sigec.conf
COPY --chmod=755 docker/start.sh /usr/local/bin/start-sigec
COPY --from=vendor /var/www/html ./
COPY --from=frontend /app/dist /var/www/spa
RUN chown -R www-data:www-data storage bootstrap/cache /var/lib/nginx /run/nginx

USER www-data
EXPOSE 8080
# La imagen base de PHP-FPM usa SIGQUIT; start-sigec espera SIGTERM
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s \
    CMD wget -q -O /dev/null http://127.0.0.1:8080/up || exit 1
CMD ["start-sigec"]
