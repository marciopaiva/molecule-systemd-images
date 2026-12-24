# Debian and Ubuntu.
# Build with scripts/build-image.sh, which reads BASE_IMAGE from versions.json.
ARG BASE_IMAGE
FROM ${BASE_IMAGE}

LABEL org.opencontainers.image.source="https://github.com/marciopaiva/molecule-systemd-images" \
      org.opencontainers.image.licenses="MIT" \
      maintainer="Marcio Barbosa <mpaivabarbosa@gmail.com>"

ENV DEBIAN_FRONTEND=noninteractive

# End-of-life Ubuntu interim releases only exist on old-releases.ubuntu.com.
# Debian 13 does not get systemd-cron, all other releases do.
# hadolint ignore=SC2086
RUN . /etc/os-release && \
    case "$ID:$VERSION_ID" in \
        ubuntu:19.10 | ubuntu:21.04 | ubuntu:23.04) \
            sed -i -E 's/(archive|security)\.ubuntu\.com/old-releases.ubuntu.com/' /etc/apt/sources.list ;; \
    esac && \
    case "$ID:$VERSION_ID" in debian:13) cron= ;; *) cron=systemd-cron ;; esac && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        systemd $cron python3 python3-pip python3-apt sudo bash vim ca-certificates iproute2 procps && \
    apt-get clean && \
    rm -rf /usr/share/doc /usr/share/man /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Remove units that make no sense in a container
RUN rm -f /lib/systemd/system/multi-user.target.wants/* \
    /etc/systemd/system/*.wants/* \
    /lib/systemd/system/local-fs.target.wants/* \
    /lib/systemd/system/sockets.target.wants/*udev* \
    /lib/systemd/system/sockets.target.wants/*initctl* \
    /lib/systemd/system/sysinit.target.wants/systemd-tmpfiles-setup* \
    /lib/systemd/system/systemd-update-utmp*

# Create the `ansible` user with passwordless sudo
ENV ANSIBLE_USER=ansible SUDO_GROUP=sudo
RUN sed -i "/^%${SUDO_GROUP}/s/ALL$/NOPASSWD:ALL/" /etc/sudoers && \
    groupadd -r "${ANSIBLE_USER}" && \
    useradd -m -g "${ANSIBLE_USER}" -G "${SUDO_GROUP}" "${ANSIBLE_USER}" && \
    visudo -c

VOLUME [ "/sys/fs/cgroup", "/tmp", "/run" ]

CMD [ "/lib/systemd/systemd" ]
