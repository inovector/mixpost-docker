# Publishing to Docker Hub

The [Build image](../.github/workflows/build-image.yml) workflow publishes `inovector/mixpost` without anyone running a build.

- **On each release** of [inovector/mixpost](https://github.com/inovector/mixpost), the release calls this workflow with its version. The workflow waits until Packagist lists the version, up to 20 minutes, then builds it for `linux/amd64` and `linux/arm64`.
- **Once a day** it compares the Mixpost Lite releases on Packagist with the tags on Docker Hub, and builds any version that is missing, newest first, from 3.0.0 up and at most 3 per run. This catches a release whose build failed.
- **Before publishing**, it starts the image with MySQL and Redis and checks that Mixpost loads. Nothing is published if it does not.
- **Tags:** `v3.0.2` for the version, plus `v3.0`, `v3` and `latest` when it is the newest release in that range. A patch for an older version never takes `latest`.
- **On each release** of [inovector/MixpostApp](https://github.com/inovector/MixpostApp), the application skeleton, the newest image of that major version is rebuilt with it and published again under the same tags.
- **The image version is the `inovector/mixpost` version.** Each image gets the newest Mixpost App release of the same major version, named exactly, so the build cache never keeps an older one.

Run it by hand from the **Actions** tab, **Build image**, **Run workflow**, to:

- build one version right away, by entering it, e.g. `3.0.2`
- rebuild a published version, with **force**
- publish the `test` tag, with the **test** channel

It needs two secrets: `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN`, a Docker Hub access token with read and write access to `inovector/mixpost`. Set them once for the organization, so this repository, inovector/mixpost and inovector/MixpostApp can use them.

## Building by hand

If you need to publish without the workflow, build with `buildx` for both platforms, naming the Mixpost App version exactly:

```bash
docker buildx build --build-arg MIXPOST_APP_VERSION=3.0.0 --build-arg MIXPOST_PACKAGE_VERSION=3.0.0 --platform linux/amd64,linux/arm64 --push -t inovector/mixpost:v3.0.0 .
```
