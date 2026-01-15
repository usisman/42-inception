# OS base image
FROM alpine:3.18

# -----------------------------
# Build arguments (from .env via docker-compose)
# -----------------------------
ARG PHP_VERSION=82
ARG DB_NAME
ARG DB_USER
ARG DB_PASS
ARG DOMAIN_NAME
ARG WP_USER
ARG WP_PASS

# -----------------------------
# Runtime environment variables
# (wp-setup.sh script needs them at container start)
# -----------------------------
ENV DB_NAME=$DB_NAME \
    DB_USER=$DB_USER \
    DB_PASS=$DB_PASS \
    DOMAIN_NAME=$DOMAIN_NAME \
    WP_USER=$WP_USER \
    WP_PASS=$WP_PASS

# -----------------------------
# Install PHP + extensions + tools
# -----------------------------
RUN apk update && apk upgrade && apk add --no-cache \
    php${PHP_VERSION} php${PHP_VERSION}-fpm php${PHP_VERSION}-phar \
    php${PHP_VERSION}-mysqli php${PHP_VERSION}-json \
    php${PHP_VERSION}-curl php${PHP_VERSION}-dom php${PHP_VERSION}-exif \
    php${PHP_VERSION}-fileinfo php${PHP_VERSION}-mbstring \
    php${PHP_VERSION}-openssl php${PHP_VERSION}-xml php${PHP_VERSION}-zip \
    php${PHP_VERSION}-redis wget unzip mysql-client && \
    rm -rf /var/cache/apk/*

# -----------------------------
# Install WP-CLI
# -----------------------------
RUN wget https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar && \
    chmod +x wp-cli.phar && \
    mv wp-cli.phar /usr/local/bin/wp

# -----------------------------
# PHP symlink (php → php82)
# -----------------------------
RUN ln -s /usr/bin/php${PHP_VERSION} /usr/bin/php

# Quick check PHP works
RUN php -v

# -----------------------------
# Configure PHP-FPM to listen on port 9000
# -----------------------------
RUN sed -i "s|listen = 127.0.0.1:9000|listen = 9000|g" /etc/php${PHP_VERSION}/php-fpm.d/www.conf && \
    sed -i "s|;listen.owner = nobody|listen.owner = nobody|g" /etc/php${PHP_VERSION}/php-fpm.d/www.conf && \
    sed -i "s|;listen.group = nobody|listen.group = nobody|g" /etc/php${PHP_VERSION}/php-fpm.d/www.conf

# -----------------------------
# Set working directory for WordPress
# -----------------------------
WORKDIR /var/www/html

# -----------------------------
# Download and extract WordPress
# -----------------------------
RUN wget -O wordpress.zip https://wordpress.org/wordpress-6.5.2.zip && \
    unzip wordpress.zip && \
    cp -rf wordpress/* . && \
    rm -rf wordpress wordpress.zip

# -----------------------------
# Copy build-time config script (creates wp-config.php)
# -----------------------------
COPY conf/wp-config.sh .
RUN sh wp-config.sh && rm wp-config.sh && chmod -R 0777 wp-content/

# -----------------------------
# Copy runtime setup script (installs WP via WP-CLI)
# -----------------------------
COPY conf/wp-setup.sh /usr/local/bin/wp-setup.sh
RUN chmod +x /usr/local/bin/wp-setup.sh

# -----------------------------
# Expose PHP-FPM port
# -----------------------------
EXPOSE 9000

# -----------------------------
# Start container: run setup + php-fpm
# -----------------------------
CMD ["sh", "-c", "/usr/local/bin/wp-setup.sh && exec /usr/sbin/php-fpm82 -F"]
