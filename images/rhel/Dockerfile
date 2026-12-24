# Amazon Linux, CentOS, Rocky Linux, AlmaLinux, Oracle Linux and Fedora.
# Build with scripts/build-image.sh, which reads BASE_IMAGE from versions.json.
ARG BASE_IMAGE
FROM ${BASE_IMAGE}

LABEL org.opencontainers.image.source="https://github.com/marciopaiva/molecule-systemd-images" \
      org.opencontainers.image.licenses="MIT" \
      maintainer="Marcio Barbosa <mpaivabarbosa@gmail.com>"

# CentOS 8 is end-of-life, its packages only exist on vault.centos.org.
# Some releases ship `su` in util-linux-user instead of util-linux.
RUN if grep -q '^ID="centos"' /etc/os-release; then \
        sed -i -e 's/^mirrorlist/#mirrorlist/' \
            -e 's|^#baseurl=http://mirror.centos.org|baseurl=http://vault.centos.org|' \
            /etc/yum.repos.d/CentOS-*; \
    fi && \
    dnf update -y && \
    dnf install -y systemd python3 python3-pip sudo bash vim iproute procps-ng && \
    { command -v su || dnf install -y util-linux-user; } && \
    dnf clean all && \
    rm -rf /usr/share/doc /usr/share/man

# Remove units that make no sense in a container
RUN cd /lib/systemd/system/sysinit.target.wants/ && \
    for i in *; do [ "$i" = systemd-tmpfiles-setup.service ] || rm -f "$i"; done && \
    rm -f /lib/systemd/system/multi-user.target.wants/* \
        /etc/systemd/system/*.wants/* \
        /lib/systemd/system/local-fs.target.wants/* \
        /lib/systemd/system/sockets.target.wants/*udev* \
        /lib/systemd/system/sockets.target.wants/*initctl* \
        /lib/systemd/system/basic.target.wants/* \
        /lib/systemd/system/anaconda.target.wants/*

# /etc/shadow has mode 0000 in these base images. pam_unix then cannot read it
# and sudo >= 1.9 refuses to run with "Authentication service cannot retrieve
# authentication info". broken_shadow makes pam_unix rely on NSS instead.
RUN sed -i -E 's/^(account\s+required\s+pam_unix\.so)$/\1 broken_shadow/' /etc/pam.d/system-auth

# Create the `ansible` user with passwordless sudo
ENV ANSIBLE_USER=ansible SUDO_GROUP=wheel
RUN sed -i -e 's/^\(Defaults\s*requiretty\)/#--- \1/' \
        -e "/^%${SUDO_GROUP}/s/ALL$/NOPASSWD:ALL/" /etc/sudoers && \
    groupadd -r "${ANSIBLE_USER}" && \
    useradd -m -g "${ANSIBLE_USER}" -G "${SUDO_GROUP}" "${ANSIBLE_USER}" && \
    visudo -c

VOLUME [ "/sys/fs/cgroup", "/tmp", "/run" ]

CMD [ "/usr/sbin/init" ]
