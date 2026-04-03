#!/bin/sh
set -e

# 1. التأكد من وجود ملف .env
if [ ! -f .env ]; then
    echo "Creating .env file from .env.example..."
    cp .env.example .env
fi

# 2. توليد المفتاح إذا لم يكن موجوداً
if ! grep -q "APP_KEY=base64" .env; then
    echo "Generating APP_KEY..."
    php artisan key:generate --force
fi

# 3. انتظار قاعدة البيانات (PostgreSQL)
echo "Waiting for PostgreSQL to be ready on db:5432..."
while ! nc -z db 5432; do
  sleep 1
done
echo "PostgreSQL is up and running!"

# 4. تنظيف الكاش (ضروري جداً عند تغيير البيئة من Octane لعادي)
php artisan config:clear
php artisan route:clear
php artisan view:clear
php artisan cache:clear

# حذف ملفات الكاش يدوياً لضمان عدم وجود تضارب
rm -f bootstrap/cache/config.php
rm -f bootstrap/cache/packages.php
rm -f bootstrap/cache/services.php
rm -f bootstrap/cache/routes-v7.php

# 5. تنفيذ الهجرات
php artisan migrate --force

# 6. ضبط الصلاحيات لمجلدات التخزين (Storage)
# بما أننا نستخدم FPM، يجب أن يمتلك المستخدم www-data صلاحية الكتابة
chown -R www-data:www-data storage bootstrap/cache
chmod -R 775 storage bootstrap/cache

echo "Application is ready to start..."

exec "$@"