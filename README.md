[<img src="./art/standwithua.png" />](https://supportukrainenow.org)

* * *

[<img src="./art/logo.svg" alt="Logo Mixpost" />](https://mixpost.app)


# Welcome to Mixpost

Mixpost it's the coolest Self-hosted social media management software. 

Easily create, schedule, publish, and manage social media content in one place, with no limits or monthly subscription fees. More details on [mixpost.app](https://mixpost.app/).

Join our community:

- [Discord](https://discord.gg/5YdseZnK2Z)
- [Facebook Private Group](https://www.facebook.com/groups/inovector)

## About this Docker image

This image will install [Mixpost Lite](https://github.com/inovector/MixpostApp) (Free version) and work out all the necessary configurations.

## How to use this image

```bash
docker run --name mixpost-lite --link some-mysql:mysql --link some-redis:redis -p 80:80 -d mixpost-lite
```

This image does not come with MySQL and Redis pre-installed. You will have to run a MySQL and Redis container.

Environment variables for configuring your Mixpost instance:

Required:

 - `-e APP_URL=...` (your app url, for example: https://my-project.com)
 - `-e APP_KEY=...` (your app key. Generate a base64 secret here: https://generate-random.org/laravel-key-generator?count=1)
 - `-e DB_DATABASE=...` (the database name of the linked mysql container)
 - `-e DB_USERNAME=...` (the user of the linked mysql container)
 - `-e DB_PASSWORD=...` (the user password of the linked mysql container)
 - `-e REDIS_PASSWORD=...` (the redis password of the linked redis container)

 Optional:
 - `-e APP_NAME=...` (Your project name. Default value: `'Mixpost'`)
 - `-e APP_ENV=...` (Available options: `local`/`production`/`testing`. Default value: `production`)
 - `-e APP_DEBUG=...` (Available options: `true`/`false`. Default value: `false`)
 - `-e DB_HOST=...` (The IP and port of the linked mysql container. Default value: `mysql`)
 - `-e REDIS_HOST=...` (The IP and port of the linked redis container. Default value: `redis`)


## Via [docker-compose](https://github.com/docker/compose)

This is the easiest way to run Mixpost. Example `docker-compose.yml` for Mixpost Lite:

```yml
version: '3.1'

services:
    mixpost:
        image: inovector/mixpost:latest
        environment:
            APP_URL: http://127.0.0.1:80
            APP_KEY: example_secret_key # Generate a base64 secret here: https://generate-random.org/laravel-key-generator?count=1
            DB_DATABASE: 'example_db_name'
            DB_USERNAME: 'example_db_user'
            DB_PASSWORD: 'example_db_password'
            REDIS_PASSWORD: 'example_redis_password'
        ports:
            - 9000:80
        volumes:
            - mixpost-storage:/var/www/html/storage/app
            - mixpost-logs:/var/www/html/storage/logs
        depends_on:
            - mysql
            - redis  
    mysql:
        image: 'mysql/mysql-server:8.0'
        ports:
            - '3306:3306'
        environment:
            MYSQL_DATABASE: 'example_db_name'
            MYSQL_USER: 'example_db_user'
            MYSQL_PASSWORD: 'example_db_password'
        volumes:
            - 'mixpost-mysql:/var/lib/mysql'
        healthcheck:
            test: ["CMD", "mysqladmin", "ping", "-p example_db_password"]
            retries: 3
            timeout: 5s
    redis:
        image: 'redis:latest'
        command: redis-server --appendonly yes --replica-read-only no --requirepass "example_redis_password"
        ports:
            - '6379:6379'
        volumes:
            - 'mixpost-redis:/data'
        healthcheck:
            test: ["CMD", "redis-cli", "ping"]
            retries: 3
            timeout: 5s
volumes:
    mixpost-mysql:
        driver: local
    mixpost-redis:
        driver: local
    mixpost-storage:
        driver: local
    mixpost-logs:
        driver: local
```

Just create a `docker-compose.yml` file on your server, and change the values (which start with the example_*) with real values.

*For passwords, we recommend using strong values. You can use [this](https://passwordsgenerator.net/) tool to generate strong passwords:*

Then execute this command: `docker-compose up`

An **admin user** will be created automatically. Check the container logs to find out the password.

You can log in to Mixpost at /mixpost using the admin user account created.

### Important information
Mixpost uses encrypting and decrypting text via OpenSSL using AES-256 and AES-128 encryption to secure your credentials of services and connected social accounts.
That said, we don't recommend you change `APP_KEY` environment. By changing the `APP_KEY`, some functions in the applications will stop working, namely: service credentials and connected social account tokens will no longer be able to be decrypted. You will have to re-enter your service credentials and reconnect your social accounts. For Mastodon, you have to re-create a new app, see the [instruction](https://www.notion.so/inovector/Mastodon-Integration-ba7eace49b804a70a573bc16bde947b6).

Change the `API_KEY` only if you have a serious reason such as: your access to the server has been compromised.

## Building the image for using on your machine:

Create a file `docker-compose.yml`

```yml
version: '3'
services:
    app:
        container_name: 'mixpost-lite-container'
        build:
            context: ./docker-image # this folder repository (the image installation files)
            dockerfile: Dockerfile
            args:
                - MIXPOST_APP_VERSION=${MIXPOST_APP_VERSION}
                - MIXPOST_PACKAGE_VERSION=${MIXPOST_PACKAGE_VERSION}
        environment: 
            APP_NAME: 'Mixpost Vision'
            APP_URL: http://127.0.0.1:81
            APP_KEY: ${APP_KEY} # Generate a base64 secret here: https://generate-random.org/laravel-key-generator?count=1
            DB_DATABASE: '${DB_DATABASE}'
            DB_USERNAME: '${DB_USERNAME}'
            DB_PASSWORD: '${DB_PASSWORD}'
            REDIS_PASSWORD: '${REDIS_PASSWORD}'
        image: inovector/mixpost
        ports:
            - '${APP_PORT:-80}:80'
        volumes:
            - mixpost-storage:/var/www/html/storage/app
            - mixpost-logs:/var/www/html/storage/logs
        depends_on:
            - mysql
            - redis
        restart: unless-stopped
    mysql:
        image: 'mysql/mysql-server:8.0'
        ports:
            - '${FORWARD_DB_PORT:-3306}:3306'
        environment:
            MYSQL_ROOT_PASSWORD: '${DB_PASSWORD}'
            MYSQL_DATABASE: '${DB_DATABASE}'
            MYSQL_USER: '${DB_USERNAME}'
            MYSQL_PASSWORD: '${DB_PASSWORD}'
        volumes:
            - 'mixpost-mysql:/var/lib/mysql'
        healthcheck:
          test: ["CMD", "mysqladmin", "ping", "-p${DB_PASSWORD}"]
          retries: 3
          timeout: 5s
        restart: unless-stopped
    redis:
        image: 'redis:latest'
        command: redis-server --appendonly yes --replica-read-only no --requirepass "${REDIS_PASSWORD}"
        ports:
          - '${FORWARD_REDIS_PORT:-6379}:6379'
        volumes:
          - 'mixpost-redis:/data'
        healthcheck:
          test: ["CMD", "redis-cli", "ping"]
          retries: 3
          timeout: 5s
        restart: unless-stopped
volumes:
    mixpost-mysql:
        driver: local
    mixpost-redis:
        driver: local
    mixpost-storage:
        driver: local
    mixpost-logs:
        driver: local
```

You also need to create an `.env` file:

```env
MIXPOST_APP_VERSION=1.0.5
MIXPOST_PACKAGE_VERSION=1.1.2

APP_KEY=base64:YTMzb3ZidmphYXNxeHEydG0zMnFjZ3l0bnBmbHBsOTA=
APP_PORT=81

DB_DATABASE=mixpost_db
DB_USERNAME=mixpost
DB_PASSWORD=password

REDIS_PASSWORD=redis-password

FORWARD_DB_PORT=3306
FORWARD_REDIS_PORT=6379
```

## Building the image for multiple platforms and push to Docker Hub

- Open the Docker Desktop dashboard then open up Preferences (cog icon). 
- Go to “Experimental Features” then turn it on and apply it.
- Next create a new builder instance with docker `buildx create --use`. This lets you specify multiple docker platforms at once.
- To build your Dockerfile for typical x86 systems and Apple Silicon Macs, run `docker buildx build --platform linux/amd64,linux/arm64 --push -t <tag_to_push>`. 

Examples: 

```bash
docker buildx build --platform linux/amd64,linux/arm64 --push -t inovector/mixpost .
```

Build for a specific version:

```bash
docker buildx build --build-arg MIXPOST_APP_VERSION=1.0.11 --build-arg MIXPOST_PACKAGE_VERSION=1.4.0 --platform linux/amd64,linux/arm64 --push -t inovector/mixpost:v1.4.0 .
```

And for latest, if the version is latest.

```bash
docker buildx build --build-arg MIXPOST_APP_VERSION=1.0.11 --build-arg MIXPOST_PACKAGE_VERSION=1.4.0 --platform linux/amd64,linux/arm64 --push -t inovector/mixpost:latest .
```

And for test.

```bash
docker buildx build --build-arg MIXPOST_APP_VERSION=1.0.6 --build-arg MIXPOST_PACKAGE_VERSION=1.1.2 --platform linux/amd64 --push -t inovector/mixpost:test .
```

*Pay attention to which version of the mixpost package the Mixpost App (standalone) uses to match the version of the image.*
- Image version = mixpost-package version
- Image version != Mixpost App (standalone) version