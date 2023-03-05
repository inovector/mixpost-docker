#!/bin/sh

: "${APP_NAME:='Mixpost Lite'}"
: "${APP_ENV:=production}"
: "${APP_DEBUG:=false}"
: "${APP_URL:=http://localhost}"
: "${DB_HOST:=mysql}"
: "${DB_DATABASE:=}"
: "${DB_USERNAME:=}"
: "${DB_PASSWORD:=}"
: "${REDIS_HOST:=redis}"
: "${REDIS_PASSWORD:=}"

ENV_FILE_PATH=/var/www/html/.env

sed -i "s/APP_NAME='Mixpost Lite'/APP_NAME='$APP_NAME'/g" $ENV_FILE_PATH \
    && sed -i "s/APP_ENV=local/APP_ENV=$APP_ENV/g" $ENV_FILE_PATH \
    && sed -i "s/APP_DEBUG=true/APP_DEBUG=$APP_DEBUG/g" $ENV_FILE_PATH \
    && sed -i "s|APP_URL=http://localhost|APP_URL=$APP_URL|g" $ENV_FILE_PATH \
    && sed -i "s/DB_HOST=127.0.0.1/DB_HOST=$DB_HOST/g" $ENV_FILE_PATH \
    && sed -i "s/DB_DATABASE=laravel/DB_DATABASE=$DB_DATABASE/g" $ENV_FILE_PATH \
    && sed -i "s/DB_USERNAME=root/DB_USERNAME=$DB_USERNAME/g" $ENV_FILE_PATH \
    && sed -i "s/DB_PASSWORD=/DB_PASSWORD=$DB_PASSWORD/g" $ENV_FILE_PATH \
    && sed -i "s/REDIS_HOST=127.0.0.1/REDIS_HOST=$REDIS_HOST/g" $ENV_FILE_PATH \
    && sed -i "s/REDIS_PASSWORD=null/REDIS_PASSWORD=$REDIS_PASSWORD/g" $ENV_FILE_PATH

if [ "$APP_ENV" = "production" ]; then
    php artisan config:cache
fi

if [ "$APP_ENV" != "production" ]; then
    php artisan config:clear
fi

if [ ! -f /var/www/html/storage/logs/installed-do-not-delete ]; then
    # Wait for MySQL
    /usr/local/bin/wait-for-it.sh mysql:3306 -t 60

    php /var/www/html/artisan migrate --force

    php /var/www/html/artisan mixpost-auth:create --admin

    echo "Mixpost installation completed.\nThis file is intended to avoid repeated installation when the image is rebuilt or the container is started..\nDon't delete it!" >> /var/www/html/storage/logs/installed-do-not-delete
fi

service cron start

/usr/bin/supervisord -n -c /etc/supervisor/supervisord.conf &

echo "Mixpost has started!"

tail -f /dev/null