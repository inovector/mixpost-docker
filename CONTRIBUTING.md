# Contributing

Thank you for wanting to help.

This repository builds the Docker image of Mixpost Lite, `inovector/mixpost`. The Mixpost code itself lives in [inovector/mixpost](https://github.com/inovector/mixpost).

## Using Mixpost Pro, Enterprise or Cloud?

This repository is only for the Mixpost Lite image. For help with Mixpost Pro, Enterprise or Cloud, write to us in the chat on [mixpost.app](https://mixpost.app?utm_source=github&utm_medium=contributing&utm_campaign=support_chat&utm_content=docker_repo) (bottom-right corner), not in a GitHub issue.

## Problems with the image

Open an [issue](../../issues/new/choose) when the image does not build, the container does not start, or something in it does not work: nginx, PHP, cron, Horizon, or the database migrations it runs at start-up. Include the image tag, how you run it and the container logs, without passwords or `APP_KEY`.

## Problems in the app

If the container runs but something in Mixpost does not work, such as publishing, accounts or analytics, open an issue in [inovector/mixpost](https://github.com/inovector/mixpost/issues/new/choose). You can also ask on [Discord](https://mixpost.app/discord).

## Pull requests

Pull requests that improve the image are welcome: the `Dockerfile`, `start.sh`, the nginx, PHP, cron and supervisor configuration, and this documentation.

- **Keep one change per pull request**, and say what it fixes and how you tested it.
- **For a larger change**, such as a new base image or a new service in the container, open an issue first so we can agree on it.
- **Every pull request is tested.** The workflow builds the image with your change, starts it with MySQL and Redis, and checks that Mixpost loads. Nothing is published from a pull request.

Changes to Mixpost itself do not belong here: the app lives in [inovector/mixpost](https://github.com/inovector/mixpost), which does not accept pull requests.

## Security

Do not report security issues in public issues. Read [the security policy of inovector/mixpost](https://github.com/inovector/mixpost/security/policy) instead.
