FROM ubuntu:22.04

LABEL maintainer="Dima Botezatu [dima@inovector.com]"

WORKDIR /var/www/html

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC

# Set up timezone
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# Install necessary packages
RUN apt-get update && apt-get upgrade -y \
    && mkdir -p /etc/apt/keyrings \ 
    && apt-get install -y curl gnupg ca-certificates nginx supervisor zip unzip mysql-client cron vim ffmpeg \
    && curl -sS 'https://keyserver.ubuntu.com/pks/lookup?op=get&search=0x14aa40ec0831756756d7f66c4f4ea0aae5267a6c' | gpg --dearmor | tee /etc/apt/keyrings/ppa_ondrej_php.gpg > /dev/null \
    && echo "deb [signed-by=/etc/apt/keyrings/ppa_ondrej_php.gpg] https://ppa.launchpadcontent.net/ondrej/php/ubuntu jammy main" > /etc/apt/sources.list.d/ppa_ondrej_php.list \
    && apt-get update \
    && apt-get install -y php8.3 php8.3-fpm php8.3-cli php8.3-mysql php8.3-gd php-pear php8.3-dev libuv1-dev \
        php8.3-curl php8.3-bcmath php8.3-mbstring php8.3-mysqli \
        php8.3-redis php8.3-xml php8.3-zip php8.3-intl \
    && curl -sLS https://getcomposer.org/installer | php -- --install-dir=/usr/bin/ --filename=composer \
    && apt-get -y autoremove \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Set up PHP-FPM and nginx configuration
COPY nginx/default.conf /etc/nginx/sites-available/default
RUN { \
    echo "daemon off;"; \
} >> /etc/nginx/nginx.conf \
&& mkdir -p /var/run/php-fpm

# Copy PHP and supervisor configuration files
COPY php.ini /etc/php/8.3/fpm/conf.d/99-app.ini
COPY supervisord.conf /etc/supervisor/supervisord.conf

# Set up cron job
ADD crontab /etc/cron.d/mixpost_crontab
RUN chmod 0644 /etc/cron.d/mixpost_crontab \
    && crontab /etc/cron.d/mixpost_crontab \
    && touch /var/log/cron.log

# Copy start and wait-for-it scripts, set execute permissions
COPY start.sh /usr/local/bin/start.sh
COPY wait-for-it.sh /usr/local/bin/wait-for-it.sh
RUN chmod +x /usr/local/bin/start.sh /usr/local/bin/wait-for-it.sh

# Copy create_env.sh script
COPY create_env.sh /var/www/startup/create_env.sh
RUN chmod +x /var/www/startup/create_env.sh

# Copy application files
COPY app /var/www/app

# Install Mixpost Lite
ARG MIXPOST_APP_VERSION=^2.0
ARG MIXPOST_PACKAGE_VERSION=^2.4

RUN echo "Download & Install Mixpost package v${MIXPOST_PACKAGE_VERSION}"

RUN rm -rf /var/www/html/*
RUN composer create-project "inovector/MixpostApp:${MIXPOST_APP_VERSION}" .
RUN composer require "inovector/mixpost:${MIXPOST_PACKAGE_VERSION}"

RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache

EXPOSE 80

ENTRYPOINT ["start.sh"]