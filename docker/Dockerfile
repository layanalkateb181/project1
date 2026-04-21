FROM php:8.3-fpm
# 1. تثبيت المتطلبات الأساسية (إضافة procps لـ pgrep و netcat-openbsd لانتظار قاعدة البيانات)
RUN apt-get update && apt-get install -y \
    libpq-dev libzip-dev zip unzip git curl pkg-config libbrotli-dev procps netcat-openbsd \
    libmagickwand-dev zlib1g-dev ghostscript --no-install-recommends \
    && rm -rf /var/lib/apt/lists/*


# 2. تثبيت إضافات PHP الضرورية (تم إضافة تثبيت وتفعيل redis هنا)
RUN docker-php-ext-install pdo pdo_pgsql zip pcntl bcmath \
    && pecl install  redis  \
    && docker-php-ext-enable  redis 

# 3. تثبيت Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/app
RUN git config --global --add safe.directory /var/www/app


# 4. نسخ ملفات المشروع
COPY . .

# 5. تثبيت المكتبات وتفعيل Octane
RUN composer install --no-interaction --prefer-dist --optimize-autoloader \
    && chown -R www-data:www-data /var/www/app/storage /var/www/app/bootstrap/cache

# 6. إعداد الـ Entrypoint
COPY docker/entrypoint.sh /usr/local/bin/entrypoint
RUN chmod +x /usr/local/bin/entrypoint

ENTRYPOINT ["entrypoint"]