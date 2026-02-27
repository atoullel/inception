FROM debian:bookworm

# Install MariaDB server and clean up apt cache to reduce image size
RUN apt-get update && apt-get install -y mariadb-server \
	&& rm -rf /var/lib/apt/lists/*

# Pre-create required directories with correct permissions
RUN mkdir -p /var/run/mysqld /var/log/mysql \
    && chown -R mysql:mysql /var/run/mysqld /var/log/mysql

# Copy the custom configuration file and initialization script into the container
COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/
COPY tools/init_db.sh /usr/local/bin/init_db.sh

RUN chmod +x /usr/local/bin/init_db.sh

VOLUME /var/lib/mysql
EXPOSE 3306

# Switch to mysql user for the rest of the container
#USER mysql 
# For a robust setup(official images, signals handled right, etc...) gosu is a better alternative to manage permissions and run as non-root user

ENTRYPOINT ["/usr/local/bin/init_db.sh"]
#CMD ["mysqld"]
CMD ["mariadbd", "--user=mysql"]
