# syntax=docker/dockerfile:1
FROM docker.io/nousresearch/hermes-agent:v0.23.6@sha256:0baca7f8fc79c3cac0b06d3537e8d2e98b5ee1283f2d7d73a763d42cabfa579b

RUN apt-get update \
    && apt-get install -y --no-install-recommends openssh-server openssh-sftp-server tini \
    && rm -rf /var/lib/apt/lists/* \
    && rm -f /etc/ssh/ssh_host_*

# The base image's /usr/bin/tini is a shim that starts s6-overlay; tini-static is the real one.
COPY --chmod=0755 entrypoint.sh /usr/local/bin/hermes-runner

EXPOSE 2222
ENTRYPOINT ["/usr/bin/tini-static", "--", "/usr/local/bin/hermes-runner"]
