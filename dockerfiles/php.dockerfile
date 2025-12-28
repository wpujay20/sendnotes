FROM php:8.2-fpm-alpine
WORKDIR /var/www/html

# 1. Agregamos unzip, zip y git (git es necesario para Composer)
RUN apk add --no-cache \
    mysql-client msmtp perl wget procps shadow \
    libzip libpng libjpeg-turbo libwebp freetype icu \
    unzip zip git

# 2. Instalación de dependencias y extensiones
RUN apk add --no-cache --virtual build-essentials \
    icu-dev icu-libs zlib-dev g++ make automake autoconf libzip-dev \
    libpng-dev libwebp-dev libjpeg-turbo-dev freetype-dev && \
    docker-php-ext-configure gd --enable-gd --with-freetype --with-jpeg --with-webp && \
    docker-php-ext-install gd mysqli pdo_mysql intl bcmath opcache exif zip && \
    apk del build-essentials && rm -rf /usr/src/php*

# 3. Redis
RUN apk add --no-cache pcre-dev $PHPIZE_DEPS && \
    pecl install redis && \
    docker-php-ext-enable redis && \
    apk del pcre-dev $PHPIZE_DEPS

# --- ESTO ES LO NUEVO ---
# 4. Instalar Composer desde la imagen oficial
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# 5. Manejo de usuario (Laravel necesita escribir en /var/www/html)
RUN addgroup -g 1000 laravel && adduser -G laravel -g laravel -s /bin/sh -D laravel

# Cambiamos el dueño de la carpeta antes de cambiar al usuario
RUN chown -R laravel:laravel /var/www/html

USER laravel