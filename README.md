# docker-pandoc

A [Debian](https://hub.docker.com/_/debian)-based image for building documents
using [Pandoc](https://pandoc.org). This includes [GNU
Make](https://www.gnu.org/software/make/).

The latest Docker image can be found on:

- [Docker Hub](https://hub.docker.com/r/frankhjung/pandoc):
  `frankhjung/pandoc:latest`
- [GitHub Container Registry](https://github.com/frankhjung/docker-pandoc/pkgs/container/pandoc):
  `ghcr.io/frankhjung/pandoc:latest`

## Pandoc Versions

To check available Pandoc versions, refer to the package list for the Debian
release. For example, Debian testing (Forky) uses the [Pandoc 3.11-1
package](https://packages.debian.org/search?suite=testing&searchon=names&keywords=pandoc).

## Updating the Pandoc Version

The Pandoc version is defined by `ARG PANDOC_VERSION` at the top of
[Dockerfile](Dockerfile). Both the [Makefile](Makefile) and
[.github/workflows/docker.yml](.github/workflows/docker.yml) read this value
automatically.

To update the version:

1. Check the available Pandoc version in the [Debian package
   repository](https://packages.debian.org/search?suite=testing&searchon=names&keywords=pandoc).
2. Update `ARG PANDOC_VERSION` in [Dockerfile](Dockerfile) to match the Debian
   package version (for example, `3.11`).
3. Commit and push to `master` so the workflow builds and tags the updated
   images.

Note: The `version` label on the Docker image reflects `ARG PANDOC_VERSION`,
while `apt-get` installs the `pandoc` package from `debian:testing-slim`.

## Makefile Targets

Use the [Makefile](Makefile) for local builds and diagnostics (`make` defaults
to `version`):

| Target        | Description                                          |
| ------------- | ---------------------------------------------------- |
| `help`        | Show available targets with coloured output          |
| `build-image` | Build the Docker image (`pandoc:<version>`, `latest`) |
| `images`      | List local images for this project                   |
| `doctor`      | Show Docker context, builder, and project images     |
| `test-image`  | Test image by running its default command            |
| `version`     | Build the image and show the container Pandoc output |

## Using the Docker Image

### Docker Hub

Pull and run the latest image from Docker Hub:

```bash
docker pull frankhjung/pandoc:latest
docker run frankhjung/pandoc:latest
```

Or use a specific version:

```bash
docker pull frankhjung/pandoc:3.11
docker run frankhjung/pandoc:3.11
```

### GitHub Container Registry

Pull and run the latest image from GHCR:

```bash
docker pull ghcr.io/frankhjung/pandoc:latest
docker run ghcr.io/frankhjung/pandoc:latest
```

Or use a specific version:

```bash
docker pull ghcr.io/frankhjung/pandoc:3.11
docker run ghcr.io/frankhjung/pandoc:3.11
```

## Login

For Docker Hub:

```bash
echo [token] | docker login -u frankhjung --password-stdin
```

For GitHub Container Registry:

```bash
echo [token] | docker login ghcr.io -u frankhjung --password-stdin
```

## Build

Build the image locally with Make:

```bash
make build-image
```

Or build directly with Docker:

```bash
docker build --tag frankhjung/pandoc:latest .
```

Build with a specific `PANDOC_VERSION` label:

```bash
docker build --build-arg PANDOC_VERSION=3.11 --tag frankhjung/pandoc:3.11 .
```

## Run

```bash
docker run frankhjung/pandoc:latest
```

## Tag

### Tagging Images

The GitHub Actions workflow automatically tags images with `latest`, the
`PANDOC_VERSION` from [Dockerfile](Dockerfile), and the commit SHA:

- `frankhjung/pandoc:latest`
- `frankhjung/pandoc:3.11`
- `frankhjung/pandoc:<commit-sha>`
- `ghcr.io/frankhjung/pandoc:latest`
- `ghcr.io/frankhjung/pandoc:3.11`
- `ghcr.io/frankhjung/pandoc:<commit-sha>`

### Manual Tagging

Get the version from the run output to set the tag:

```bash
export VERSION=3.11
docker tag frankhjung/pandoc:latest frankhjung/pandoc:${VERSION}
```

Verify the image labels with:

```bash
docker image inspect --format='{{json .Config.Labels}}' frankhjung/pandoc:latest
```

### Example Output

```text
$ docker run frankhjung/pandoc:latest
pandoc 2.17.1.1
Compiled with pandoc-types 1.22.2.1, texmath 0.12.4, skylighting 0.12.3.1,
citeproc 0.6.0.1, ipynb 0.2
User data directory: /root/.local/share/pandoc
Copyright (C) 2006-2022 John MacFarlane. Web:  https://pandoc.org
This is free software; see the source for copying conditions. There is no
warranty, not even for merchantability or fitness for a particular purpose.
```

## Push

Push the image and all tags to Docker Hub:

```bash
docker push -a frankhjung/pandoc
```

## Using in a Pipeline

You can use this image in your CI/CD pipeline to convert documents with Pandoc.
Here are some examples:

### GitHub Actions

```yaml
name: Build Documentation
on: [push]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Convert Markdown to PDF
        run: |
          docker run --rm -v $PWD:/opt/workspace \
            ghcr.io/frankhjung/pandoc:latest \
            pandoc README.md -o README.pdf
      - name: Upload PDF
        uses: actions/upload-artifact@v3
        with:
          name: documentation
          path: '*.pdf'
```

### GitLab CI

```yaml
build-docs:
  image: ghcr.io/frankhjung/pandoc:latest
  script:
    - pandoc README.md -o README.pdf
  artifacts:
    paths:
      - '*.pdf'
```

### Using with Make

If you have a Makefile in your project:

```yaml
build-docs:
  image: ghcr.io/frankhjung/pandoc:latest
  script:
    - make docs
  artifacts:
    paths:
      - build/
```

## Pipeline Configuration

The combined Docker Hub and GHCR workflow (`.github/workflows/docker.yml`)
requires the following repository secrets:

- `DOCKERHUB_TOKEN` - Docker Hub access token
- `DOCKERHUB_USERNAME` - Docker Hub username
- `GITHUB_TOKEN` - Automatically provided by GitHub Actions with
  `write:packages` permission

## Links

- [Docker: Debian](https://hub.docker.com/_/debian)
- [Pandoc](https://pandoc.org/)
