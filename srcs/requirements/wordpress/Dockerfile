FROM debian:bookworm

RUN apt-get update && apt-get install -y \
    php-mysql \
    php-fpm \
    php-cli \
    curl \
    mariadb-client \
    && rm -rf /var/lib/apt/lists/*
# maybe add php-xml and php-mbstring as WordPress core itself may still use them

# php-mysql: allows PHP to communicate with MySQL/MariaDB databases
# php-fpm: FastCGI Process Manager for PHP, used to serve PHP applications
# php-cli: Command-line interface for PHP, useful for running wp-cli and other PHP scripts
# mariadb-client: allows the container to connect to the MariaDB server running in a separate container

# Install wp-cli
RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp

# Create wordpress directory
RUN mkdir -p /var/www/html

COPY tools/init_wp.sh /usr/local/bin/init_wp.sh
RUN chmod +x /usr/local/bin/init_wp.sh

WORKDIR /var/www/html

EXPOSE 9000

# Use Entrypoint so that the script cannot
ENTRYPOINT ["/usr/local/bin/init_wp.sh"]
# Start php-fpm in the foreground, allowing the container to run properly and not exit immediately
#CMD ["php-fpm", "-F"]
CMD /bin/sh -c 'exec $(find /usr/sbin -name "php-fpm*" | head -1) -F'