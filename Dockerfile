# syntax=docker/dockerfile:1
FROM docker.io/nousresearch/hermes-agent:v1.0.8@sha256:9e2becbb852d515be0261ae813bffbfc5bd0389446e90e7518f93b4d58be90a0

ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update \
    && apt-get install -y --no-install-recommends openssh-server openssh-sftp-server tini \
    && rm -rf /var/lib/apt/lists/* \
    && rm -f /etc/ssh/ssh_host_*

# The base image's /usr/bin/tini is a shim that starts s6-overlay; tini-static is the real one.
COPY --chmod=0755 entrypoint.sh /usr/local/bin/hermes-runner

EXPOSE 2222
ENTRYPOINT ["/usr/bin/tini-static", "--", "/usr/local/bin/hermes-runner"]
