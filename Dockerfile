FROM python:3.12-alpine@sha256:3ed2b2d6f92e4b4fce1ae0ea0e6759f05799626387ec288962e947565ab7d3dc

ARG VERSION=0.0.0

ENV SSH_SCAN_HOST="github.com"

LABEL license="MIT"
LABEL version="${VERSION}"
LABEL maintainer="Jonathan Freedman <jonafree@gmail.com>"

COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv

RUN apk add --no-cache git openssh && \
    git config --system --add safe.directory '*'

COPY . /tmp/avakas
COPY scripts/docker-entrypoint /usr/local/bin/docker-entrypoint

RUN uv venv /opt/avakas && \
    uv pip install --python /opt/avakas/bin/python /tmp/avakas && \
    rm -rf /tmp/avakas

RUN mkdir -p /avakas-home/.ssh && \
    chmod a+rwx /avakas-home && \
    chmod a+rwx /avakas-home/.ssh
ENV HOME=/avakas-home

ENTRYPOINT ["docker-entrypoint"]
