# ---- Stage 1: Build frontend assets ----
FROM node:22-alpine AS frontend

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY resources/ resources/
COPY public/ public/
COPY vite.config.ts vite.config.js tsconfig.json components.json ./
COPY tailwind.config.js postcss.config.js ./

RUN npm run build

# ---- Stage 2: PHP application ----
FROM php:8.2-cli-alpine

# Install system dependencies
RUN apk add --no-cache \
    curl \
    libzip-dev \
    unzip \
    build-base \
    mariadb-dev \
    oniguruma-dev \
    sqlite \
    && docker-php-ext-install pdo pdo_mysql pdo_sqlite mbstring zip \
    && apk del build-base mariadb-dev oniguruma-dev

# Install Composer
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/bin --filename=composer

# Create a non-root user
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

WORKDIR /app

# Copy Composer manifests and install PHP dependencies (no dev, no scripts)
COPY composer.json composer.lock ./
RUN composer install --no-dev --no-interaction --no-scripts --optimize-autoloader

# Copy the full application
COPY . .

# Copy pre-built frontend assets from the frontend stage
COPY --from=frontend /app/public/build public/build

# Remove any stale cached config that may come from local dev
RUN rm -f bootstrap/cache/config.php

# Fix storage and bootstrap/cache permissions
RUN mkdir -p storage/framework/{sessions,views,cache} storage/logs bootstrap/cache \
    && chown -R appuser:appgroup storage bootstrap/cache \
    && chmod -R 775 storage bootstrap/cache

# Generate the class map (no artisan scripts; run with no-scripts above)
RUN php artisan package:discover --ansi

# Switch to non-root user
USER appuser

# Expose port
EXPOSE 8000

# Start the application
CMD sh -c "php artisan optimize:clear && php artisan serve --host=0.0.0.0 --port=${PORT:-8000}"