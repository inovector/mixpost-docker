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
 - `-e DB_DATABASE=...` (the database name of the linked mysql container)
 - `-e DB_USERNAME=...` (the user of the linked mysql container)
 - `-e DB_PASSWORD=...` (the user password of the linked mysql container)
 - `-e REDIS_PASSWORD=...` (the redis password of the linked redis container)

 Optional:
 - `-e APP_NAME=...` (Your project name. Default value: `'Mixpost Lite'`)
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
        image: mixpost-lite
        environment:
            APP_URL: http://127.0.0.1:80
            DB_DATABASE: 'example_db_name'
            DB_USERNAME: 'example_db_user'
            DB_PASSWORD: 'example_db_password'
            REDIS_PASSWORD: 'example_redis_password'
        ports:
            - 80:80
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