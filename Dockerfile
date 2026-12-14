ARG PANDOC_VERSION=3.11
FROM debian:testing-slim

# Re-declare ARG after FROM to make it available in the build stage
ARG PANDOC_VERSION

LABEL org.opencontainers.image.authors="frankhjung@linux.com"
LABEL org.opencontainers.image.version="${PANDOC_VERSION}"
LABEL org.opencontainers.image.source="https://github.com/frankhjung/docker-pandoc"

RUN DEBIAN_FRONTEND=noninteractive apt-get update \
  && DEBIAN_FRONTEND=noninteractive apt-get install --yes --no-install-recommends \
    lmodern \
    make \
    pandoc \
    texlive-fonts-recommended \
    texlive-latex-base \
    texlive-latex-recommended \
    texlive-xetex \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/workspace
CMD ["/usr/bin/pandoc", "--version"]
