## Building the image for using on your machine:

- Create new folder
- Download this repo: `git clone git@gitlab.com:dima.botezatu/mixpost-docker.git` docker-image
- Create a file `docker-compose.yml`

```yml
services:
    mixpost:
        build:
            context: ./docker-image
            dockerfile: Dockerfile
            args:
                - MIXPOST_APP_VERSION=${MIXPOST_APP_VERSION}
                - MIXPOST_PACKAGE_VERSION=${MIXPOST_PACKAGE_VERSION}
        env_file:
            - .env
        image: inovector/mixpost
        ports:
            - '${APP_PORT:-80}:80'
        volumes:
            - storage:/var/www/html/storage/app
            - logs:/var/www/html/storage/logs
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
            - 'mysql:/var/lib/mysql'
        healthcheck:
          test: ["CMD", "mysqladmin", "ping", "-p${DB_PASSWORD}"]
          retries: 3
          timeout: 5s
        restart: unless-stopped
    redis:
        image: 'redis:latest'
        command: redis-server --appendonly yes --replica-read-only no
        volumes:
          - 'redis:/data'
        healthcheck:
          test: ["CMD", "redis-cli", "ping"]
          retries: 3
          timeout: 5s
        restart: unless-stopped 
volumes:
    mysql:
        driver: local
    redis:
        driver: local
    storage:
        driver: local
    logs:
        driver: local

```

You also need to create an `.env` file:

```env
MIXPOST_APP_VERSION=dev-v2-next
MIXPOST_PACKAGE_VERSION=dev-v2-next

APP_ENV=local
APP_DEBUG=true

APP_NAME="Mixpost Lite"
APP_URL=http://127.0.0.1:81
APP_KEY=base64:mXxVH00L5b+A+cYRXlbAr3bA5KzMyuKAWhD6Ee2KIyc= # Generate a base64 secret with this tool: https://mixpost.app/tools/encryption-key-generator
APP_PORT=81

DB_DATABASE=mixpost_db
DB_USERNAME=mixpost
DB_PASSWORD=password

FORWARD_DB_PORT=3306
```

```bash
docker-compose build
docker-compose up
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
docker buildx build --build-arg MIXPOST_APP_VERSION=1.0.12 --build-arg MIXPOST_PACKAGE_VERSION=1.7.2 --platform linux/amd64,linux/arm64 --push -t inovector/mixpost:v1.7.2 .
```

And for latest, if the version is latest.

```bash
docker buildx build --build-arg MIXPOST_APP_VERSION=1.0.12 --build-arg MIXPOST_PACKAGE_VERSION=1.7.2 --platform linux/amd64,linux/arm64 --push -t inovector/mixpost:latest .
```

And for test.

```bash
docker buildx build --build-arg MIXPOST_APP_VERSION=1.0.6 --build-arg MIXPOST_PACKAGE_VERSION=1.7.2 --platform linux/amd64 --push -t inovector/mixpost:test .
```

*Pay attention to which version of the mixpost package the Mixpost App (standalone) uses to match the version of the image.*
- Image version = mixpost-package version
- Image version != Mixpost App (standalone) version