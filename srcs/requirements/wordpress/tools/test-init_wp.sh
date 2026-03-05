#!/bin/bash
set -e

echo "Starting WordPress init script..."

# Read secrets
DB_USER=$(cat "$MYSQL_USER_FILE")
DB_PASS=$(cat "$MYSQL_PASSWORD_FILE")
DB_NAME="$MYSQL_DATABASE"
WP_ADMIN_PASS=$(cat "$WP_ADMIN_PASSWORD_FILE")

# Directory
WP_PATH="/var/www/html"

mkdir -p $WP_PATH
cd $WP_PATH

# Wait for MariaDB
echo "Waiting for MariaDB..."
until mysql -h mariadb -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "SELECT 1;" >/dev/null 2>&1; do
  sleep 2
done
echo "MariaDB is ready."

# Download WordPress only if not installed
if [ ! -f wp-config.php ]; then
  echo "Downloading WordPress..."
  wp core download --allow-root

  echo "Creating wp-config.php..."
  cat > wp-config.php <<EOF
<?php
define('DB_NAME', '${DB_NAME}');
define('DB_USER', '${DB_USER}');
define('DB_PASSWORD', '${DB_PASS}');
define('DB_HOST', 'mariadb');
define('DB_CHARSET', 'utf8');
define('DB_COLLATE', '');

define('AUTH_KEY',         'put your unique phrase here');
define('SECURE_AUTH_KEY',  'put your unique phrase here');
define('LOGGED_IN_KEY',    'put your unique phrase here');
define('NONCE_KEY',        'put your unique phrase here');
define('AUTH_SALT',        'put your unique phrase here');
define('SECURE_AUTH_SALT', 'put your unique phrase here');
define('LOGGED_IN_SALT',   'put your unique phrase here');
define('NONCE_SALT',       'put your unique phrase here');

\$table_prefix = 'wp_';
define('WP_DEBUG', false);

if ( !defined('ABSPATH') )
  define('ABSPATH', dirname(__FILE__) . '/');

require_once ABSPATH . 'wp-settings.php';
EOF

  echo "Installing WordPress..."
  wp core install \
    --url="$DOMAIN_NAME" \
    --title="$WP_TITLE" \
    --admin_user="$WP_ADMIN_USER" \
    --admin_password="$WP_ADMIN_PASS" \
    --admin_email="$WP_ADMIN_EMAIL" \
    --skip-email \
    --allow-root

  echo "Creating extra user..."
  wp user create "$WP_USER" "$WP_EMAIL" \
    --role=author \
    --user_pass="$WP_PASSWORD" \
    --allow-root

  echo "Installing theme and plugins..."
  wp theme install astra --activate --allow-root
  wp plugin install redis-cache --activate --allow-root
  wp redis enable --allow-root
fi

echo "Starting PHP-FPM..."
#exec php-fpm8.2 -F
exec "$@" # Execute the command passed as arguments to the script
