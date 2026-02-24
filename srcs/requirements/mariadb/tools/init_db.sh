#!/bin/bash
set -e 

# Read secrets
ROOT_PASS=$(cat "$MYSQL_ROOT_PASSWORD_FILE")
DB_USER=$(cat "$MYSQL_USER_FILE")
DB_PASS=$(cat "$MYSQL_PASSWORD_FILE")
DB_NAME="$MYSQL_DATABASE"

# Create log and socket directories
#mkdir -p /var/log/mysql /run/mysqld
#chown -R mysql:mysql /var/log/mysql /run/mysqld

# Initialize database
if [ ! -d "/var/lib/mysql/mysql" ]; then
	echo "Initializing database..."
	mysql_install_db --user=mysql --datadir=/var/lib/mysql
	mysqld --bootstrap <<EOF
ALTER USER 'root'@'localhost' IDENTIFIED BY '${ROOT_PASS}';
CREATE DATABASE IF NOT EXISTS ${DB_NAME};
CREATE USER IF NOT EXISTS '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASS}';
GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'%';
FLUSH PRIVILEGES;
EOF
fi
exec "$@"