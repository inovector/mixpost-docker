"""Decide which Mixpost Lite versions to build, and which tags each one publishes.

Reads the released versions of inovector/mixpost and inovector/mixpostapp from Packagist, and the
tags already on Docker Hub. Each image gets the newest Mixpost App release of the same major version,
named exactly, so a new Mixpost App release is never hidden by the Docker build cache.
Writes the decision to $GITHUB_OUTPUT when run in GitHub Actions, and prints it either way.

Inputs, as environment variables:
  IMAGE          Docker Hub repository, e.g. inovector/mixpost
  MIN_VERSION    The oldest version the workflow builds on its own, e.g. 3.0.0
  MAX_BUILDS     The most versions one run builds, so a long backlog does not take a whole run
  INPUT_VERSION  A version to build, e.g. 3.0.2. Empty: every released version missing from Docker Hub.
  INPUT_CHANNEL  "release" publishes the version tags, "test" publishes only the `test` tag.
  INPUT_FORCE    "true" rebuilds INPUT_VERSION even if its tag already exists.
  INPUT_APP_VERSION
                 A Mixpost App release, e.g. 3.0.1. Rebuilds the newest Mixpost Lite version of the
                 same major version with it, even if that version is already on Docker Hub.
  WAIT_MINUTES   How long to wait for INPUT_VERSION or INPUT_APP_VERSION to appear on Packagist,
                 which can lag a few minutes behind a release on GitHub. Empty or 0: do not wait.
"""

import json
import os
import re
import sys
import time
import urllib.request

PACKAGE = 'inovector/mixpost'
APP_PACKAGE = 'inovector/mixpostapp'
WAIT_INTERVAL = 30
STABLE = re.compile(r'^v?(\d+)\.(\d+)\.(\d+)$')


def fetch_json(url):
    request = urllib.request.Request(url, headers={'User-Agent': 'mixpost-docker-build'})

    with urllib.request.urlopen(request, timeout=30) as response:
        return json.load(response)


def parse_version(value):
    match = STABLE.match(value.strip())

    return tuple(int(part) for part in match.groups()) if match else None


def format_version(version):
    return '.'.join(str(part) for part in version)


def released_versions(package=PACKAGE):
    packages = fetch_json(f'https://repo.packagist.org/p2/{package}.json')['packages'][package]

    return sorted({version for package in packages if (version := parse_version(package.get('version', '')))})


def published_tags(image):
    tags = set()
    url = f'https://hub.docker.com/v2/repositories/{image}/tags?page_size=100'

    while url:
        page = fetch_json(url)
        tags.update(tag['name'] for tag in page['results'])
        url = page.get('next')

    return tags


def release_tags(version, versions):
    major, minor, _ = version
    tags = [f'v{format_version(version)}']

    # A tag that names a range moves only to the highest version in that range, so a patch
    # for an older line never takes it from a newer one.
    if version == max(v for v in versions if v[:2] == (major, minor)):
        tags.append(f'v{major}.{minor}')

    if version == max(v for v in versions if v[0] == major):
        tags.append(f'v{major}')

    if version == versions[-1]:
        tags.append('latest')

    return tags


def app_version_for(version, app_versions):
    """The newest Mixpost App release of the same major version, or None."""
    matching = [v for v in app_versions if v[0] == version[0]]

    return max(matching) if matching else None


def build_entry(image, version, app_version, tags):
    return {
        'version': format_version(version),
        'app_version': format_version(app_version),
        'tags': ','.join(f'{image}:{tag}' for tag in tags),
    }


def parse_input(value, name):
    version = parse_version(value)

    if version is None:
        sys.exit(f'{name} "{value}" is not a version such as 3.0.2.')

    return version


def wait_for_release(package, version, wait_minutes):
    deadline = time.monotonic() + wait_minutes * 60

    while True:
        versions = released_versions(package)

        if version in versions:
            return versions

        if time.monotonic() >= deadline:
            sys.exit(f'{format_version(version)} is not a released version of {package} on Packagist.')

        print(f'{package} {format_version(version)} is not on Packagist yet, checking again in {WAIT_INTERVAL} seconds.', flush=True)
        time.sleep(WAIT_INTERVAL)


def plan(image, min_version, max_builds, input_version, channel, force, input_app_version='', wait_minutes=0):
    version = parse_input(input_version, 'Version') if input_version else None
    app_version = parse_input(input_app_version, 'Mixpost App version') if input_app_version else None

    versions = wait_for_release(PACKAGE, version, wait_minutes) if version else released_versions()
    app_versions = wait_for_release(APP_PACKAGE, app_version, wait_minutes) if app_version else released_versions(APP_PACKAGE)

    if not versions:
        sys.exit(f'Packagist lists no stable version of {PACKAGE}.')

    if app_version is not None and version is None:
        # A new Mixpost App release: rebuild the newest Mixpost Lite of its major version with it.
        same_major = [v for v in versions if v[0] == app_version[0]]

        if not same_major:
            # Mixpost App is released before the package of its major version: the release of
            # the package builds the image, with this Mixpost App.
            print(f'{PACKAGE} has no {app_version[0]}.x release yet, so there is no image to rebuild with Mixpost App {format_version(app_version)}.')

            return []

        version, force = max(same_major), True

    def entry(v, tags, required):
        app = app_version_for(v, app_versions)

        if app is None:
            message = f'{APP_PACKAGE} has no {v[0]}.x release yet, so {format_version(v)} cannot be built.'

            if required:
                sys.exit(message)

            print(f'Skipped: {message}')

            return None

        return build_entry(image, v, app, tags)

    if channel == 'test':
        return [entry(version or versions[-1], ['test'], required=True)]

    published = published_tags(image)

    def is_published(v):
        return f'v{format_version(v)}' in published

    if version is not None:
        if is_published(version) and not force:
            return []

        return [entry(version, release_tags(version, versions), required=True)]

    # Newest first, so a new release goes out before older gaps are filled in.
    missing = [v for v in reversed(versions) if v >= min_version and not is_published(v)]
    builds = [build for v in missing if (build := entry(v, release_tags(v, versions), required=False))]

    return builds[:max_builds]


def main():
    min_version = parse_version(os.environ.get('MIN_VERSION', '3.0.0'))

    if min_version is None:
        sys.exit('MIN_VERSION must be a version such as 3.0.0.')

    builds = plan(
        image=os.environ.get('IMAGE', 'inovector/mixpost'),
        min_version=min_version,
        max_builds=int(os.environ.get('MAX_BUILDS', '3')),
        input_version=os.environ.get('INPUT_VERSION', ''),
        channel=os.environ.get('INPUT_CHANNEL') or 'release',
        force=os.environ.get('INPUT_FORCE', 'false') == 'true',
        input_app_version=os.environ.get('INPUT_APP_VERSION', ''),
        wait_minutes=int(os.environ.get('WAIT_MINUTES') or '0'),
    )

    for build in builds:
        print(f"build {build['version']} (app {build['app_version']}) as {build['tags']}")

    if not builds:
        print('Nothing to build: every version is already on Docker Hub.')

    output = os.environ.get('GITHUB_OUTPUT')

    if output:
        with open(output, 'a') as file:
            file.write(f"has_builds={'true' if builds else 'false'}\n")
            file.write(f'builds={json.dumps(builds)}\n')


if __name__ == '__main__':
    main()
