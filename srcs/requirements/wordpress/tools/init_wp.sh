#!/bin/bash

set -e

DB_NAME="$MYSQL_DATABASE"
DB_USER=$(cat $MYSQL_USER_FILE)
DB_PASS=$(cat $MYSQL_PASSWORD_FILE)

if [ ! -f /var/www/html/wp-load.php ]; then
    wp core download --allow-root

    wp config create --allow-root \
        --dbname=$MYSQL_DATABASE \
        --dbuser=$DB_USER \
        --dbpass=$DB_PASS \
        --dbhost=mariadb

    wp core install --allow-root \
        --url=$DOMAIN_NAME \
        --title="Inception" \
        --admin_user=$WP_ADMIN_USER \
        --admin_password=$(cat $WP_ADMIN_PASSWORD_FILE) \
        --admin_email=$WP_ADMIN_EMAIL
    
    wp user create $WP_USER $WP_EMAIL \
    --user_pass=$(cat $WP_USER_PASSWORD_FILE) \
    --role=author \
    --allow-root
fi

exec "$@" # Execute the command passed as arguments to the script
