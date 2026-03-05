<?php
define('DB_NAME', getenv('MYSQL_DATABASE'));
define('DB_USER', trim(file_get_contents(getenv('MYSQL_USER_FILE'))));
define('DB_PASSWORD', trim(file_get_contents(getenv('MYSQL_PASSWORD_FILE'))));
define('DB_HOST', 'mariadb');
define('DB_CHARSET', 'utf8');
define('DB_COLLATE', '');

define('AUTH_KEY',         'unique-key');
define('SECURE_AUTH_KEY',  'unique-key');
define('LOGGED_IN_KEY',    'unique-key');
define('NONCE_KEY',        'unique-key');
define('AUTH_SALT',        'unique-key');
define('SECURE_AUTH_SALT', 'unique-key');
define('LOGGED_IN_SALT',   'unique-key');
define('NONCE_SALT',       'unique-key');

$table_prefix = 'wp_';
define('WP_DEBUG', false);

if ( !defined('ABSPATH') )
    define('ABSPATH', dirname(__FILE__) . '/');

require_once ABSPATH . 'wp-settings.php';
