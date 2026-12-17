#!/bin/sh

: "${DB_HOST:=mysql}"
: "${DB_PORT:=3306}"
: "${DB_DATABASE}"
: "${DB_USERNAME}"
: "${DB_PASSWORD}"

# Print a fatal error and keep the container alive without starting Mixpost.
# Exiting would make Docker restart the container in a loop and hide the error.
fatal() {
  printf '\033[0;31mFatal: %s\033[0m\n' "$1"
  printf 'Mixpost was not started. Fix the problem, then restart the container.\n'
  tail -f /dev/null
}

# Whether the installed Mixpost version has this Artisan command
hasCommand() {
  php artisan list --raw | grep -q "^$1 "
}

handleLegacyMigrations() {
  # Update migration timestamps (In the case of a legacy project)
  # Sync the timestamps of the migration files with the timestamps in the migrations table
  php artisan mixpost:update-migration-timestamps

  export MYSQL_PWD="$DB_PASSWORD"

  MIGRATIONS_TABLE_EXISTS=$(mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USERNAME" -D "$DB_DATABASE" -N -B -e \
  "SELECT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = '$DB_DATABASE' AND table_name = 'migrations') AS table_exists;")

  if [ "$MIGRATIONS_TABLE_EXISTS" -eq 1 ]; then

    # Check if old Mixpost migrations exist
    LEGACY_MIGRATIONS_EXISTS=$(mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USERNAME" -D "$DB_DATABASE" -N -B -e \
    "SELECT EXISTS (SELECT 1 FROM migrations WHERE migration LIKE '%_create_mixpost_accounts_table') AS exists_flag;")

    if [ "$LEGACY_MIGRATIONS_EXISTS" -eq 1 ]; then
        rm database/migrations/*_create_mixpost_tables.php
    fi

  fi

  unset MYSQL_PWD
}

 # Copy commands
cp -r /var/www/app/commands/* app/Console/Commands

 # Copy migration files for updates
cp -r /var/www/app/migrations database

# Permissions
chown -R www-data:www-data /var/www/html

# Create .env file
/var/www/startup/create_env.sh

# Laravel stuff
php artisan optimize

# Wait for MySQL
/usr/local/bin/wait-for-it.sh $DB_HOST:$DB_PORT -t 30

handleLegacyMigrations

# Migrate database tables. Starting Mixpost on a half-migrated database would hide the failure.
php artisan migrate --force || fatal "The database migrations did not finish. Check the error above."

# Mixpost Lite 3 and later bring their schema changes as upgrade migrations
if hasCommand mixpost:upgrade-database; then
    php artisan mixpost:upgrade-database --force || fatal "The Mixpost database upgrade did not finish. Check the error above."
fi

# Clear Mixpost cache
php artisan mixpost:clear-settings-cache
php artisan mixpost:clear-services-cache

# Mixpost Lite 2 creates a default admin. Lite 3 and later ask for the first account on their installation page instead.
if hasCommand mixpost-auth:create; then
    export MYSQL_PWD="$DB_PASSWORD"

    DEFAULT_ADMIN_USER_EXISTS=$(mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USERNAME" -D "$DB_DATABASE" -N -B -e \
    "SELECT EXISTS (SELECT 1 FROM users WHERE email = 'admin@example.com') AS email_exists;")

    if [ "$DEFAULT_ADMIN_USER_EXISTS" -eq 0 ]; then
        php artisan mixpost-auth:create --admin
    fi

    unset MYSQL_PWD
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