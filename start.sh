#!/bin/sh

: "${DB_HOST:=mysql}"
: "${DB_PORT:=3306}"

# Create .env file
/var/www/startup/create_env.sh

# Laravel stuff
php artisan optimize

# Clear Mixpost cache
php artisan mixpost:clear-settings-cache
php artisan mixpost:clear-services-cache

# Permissions
chown -R www-data:www-data /var/www/html

if [ ! -f /var/www/html/storage/logs/installed-do-not-delete ]; then
    # Wait for MySQL
    /usr/local/bin/wait-for-it.sh $DB_HOST:$DB_PORT -t 30

    php /var/www/html/artisan migrate --force

    php /var/www/html/artisan mixpost-auth:create --admin

    echo "Mixpost installation completed.\nThis file is intended to avoid repeated installation when the image is rebuilt or the container is started..\nDon't delete it!" >> /var/www/html/storage/logs/installed-do-not-delete
fi

# Start cron
service cron start

# Start supervisor
/usr/bin/supervisord -n -c /etc/supervisor/supervisord.conf &

  echo "
      __  ___ _                            __ 
    /  |/  /(_)_  __ ____   ____   _____ / /_
    / /|_/ // /| |/_// __ \ / __ \ / ___// __/
  / /  / // /_>  < / /_/ // /_/ /(__  )/ /_  
  /_/  /_//_//_/|_|/ .___/ \____//____/ \__/  
                  /_/                         
  ";

  echo "------- Mixpost has started! -------"

tail -f /dev/null