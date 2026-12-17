# Mixpost Lite Docker image

This repository builds [`inovector/mixpost`](https://hub.docker.com/r/inovector/mixpost), the Docker image of [Mixpost Lite](https://github.com/inovector/mixpost): the open source, self-hosted social media scheduler.

To run Mixpost with Docker, you do not need this repository. Follow the [Docker install guide](https://docs.mixpost.app/lite/installation/docker/), which uses the published image. Use this repository to see how the image is built, or to build it yourself.

## Building the image yourself

```bash
git clone https://github.com/inovector/mixpost-docker.git
cd mixpost-docker
docker build -t inovector/mixpost:local .
```

`MIXPOST_PACKAGE_VERSION` and `MIXPOST_APP_VERSION` choose the Mixpost Lite and Mixpost App versions, `^3.0` by default, e.g. `--build-arg MIXPOST_PACKAGE_VERSION=3.0.2`.

To run it, use the `docker-compose.yml` from the [Docker install guide](https://docs.mixpost.app/lite/installation/docker/) with `image: inovector/mixpost:local`.

The published image is built and released by a workflow: [docs/publishing.md](docs/publishing.md) explains how.

## Problems and questions

If the image does not build or the container does not start, open an [issue](../../issues/new/choose) here. For a problem inside Mixpost, open it in [inovector/mixpost](https://github.com/inovector/mixpost/issues/new/choose). [CONTRIBUTING.md](CONTRIBUTING.md) explains which goes where.

## License

This repository is open source software licensed under the [GNU Affero General Public License v3.0](LICENSE) or any later version, like Mixpost Lite, which the image contains. Copyright (c) 2023-present Inovector.
