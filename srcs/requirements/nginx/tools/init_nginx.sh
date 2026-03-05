#!/bin/bash
set -e

# Create SSL directory
mkdir -p /etc/nginx/ssl

# Generate self-signed certificate
openssl req -x509 -nodes -days 365 \
-subj "/C=FR/ST=IDF/L=Paris/O=42/OU=student/CN=$DOMAIN_NAME" \
-newkey rsa:2048 \
-keyout /etc/nginx/ssl/nginx.key \
-out /etc/nginx/ssl/nginx.crt

# Start nginx
exec nginx -g "daemon off;"
