#!/bin/bash

ROOT_PASS=$(cat "$MYSQL_ROOT_PASSWORD_FILE")
DB_USER="$MYSQL_USER"
DB_PASS=$(cat "$MYSQL_PASSWORD_FILE")
DB_NAME="$MYSQL_DATABASE"

#if [ ! -d "/var/lib/mysql/mysql" ]; then
if [ ! -d "/var/lib/mysql/$DB_NAME" ]; then
  mariadb-install-db 
  mariadbd --user=mysql --bootstrap <<-EOF
		USE mysql;
		FLUSH PRIVILEGES ;
		GRANT ALL ON *.* TO 'root'@'%' identified by '$ROOT_PASS' WITH GRANT OPTION ;
		SET PASSWORD FOR 'root'@'%' = PASSWORD('$ROOT_PASS');
		
		CREATE DATABASE $DB_NAME;
		CREATE USER '$DB_USER'@'%' IDENTIFIED BY '$DB_PASS';
		GRANT ALL ON $DB_NAME.* TO '$DB_USER'@'%';
		FLUSH PRIVILEGES ;
		EOF
fi

exec "$@" # Execute the command passed as arguments to the script