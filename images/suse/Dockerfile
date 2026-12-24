# openSUSE Leap.
# Build with scripts/build-image.sh, which reads BASE_IMAGE from versions.json.
ARG BASE_IMAGE
FROM ${BASE_IMAGE}

LABEL org.opencontainers.image.source="https://github.com/marciopaiva/molecule-systemd-images" \
      org.opencontainers.image.licenses="MIT" \
      maintainer="Marcio Barbosa <mpaivabarbosa@gmail.com>"

RUN zypper --non-interactive refresh && \
    zypper --non-interactive update && \
    zypper --non-interactive install -y systemd python3 python3-pip sudo bash vim iproute2 procps && \
    zypper clean --all && \
    rm -rf /usr/share/doc/* /usr/share/man/*

# Remove units that make no sense in a container
RUN cd /usr/lib/systemd/system/sysinit.target.wants/ && \
    for i in *; do [ "$i" = systemd-tmpfiles-setup.service ] || rm -f "$i"; done && \
    rm -f /usr/lib/systemd/system/multi-user.target.wants/* \
        /etc/systemd/system/*.wants/* \
        /usr/lib/systemd/system/local-fs.target.wants/* \
        /usr/lib/systemd/system/sockets.target.wants/*udev* \
        /usr/lib/systemd/system/sockets.target.wants/*initctl* \
        /usr/lib/systemd/system/basic.target.wants/*

# Create the `ansible` user with passwordless sudo. Leap 16 has no /etc/sudoers
# (it moved to /usr/etc), but both layouts read /etc/sudoers.d.
ENV ANSIBLE_USER=ansible
RUN groupadd -r "${ANSIBLE_USER}" && \
    useradd -m -g "${ANSIBLE_USER}" "${ANSIBLE_USER}" && \
    echo "${ANSIBLE_USER} ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/${ANSIBLE_USER}" && \
    chmod 0440 "/etc/sudoers.d/${ANSIBLE_USER}"

VOLUME [ "/sys/fs/cgroup", "/tmp", "/run" ]

CMD [ "/usr/lib/systemd/systemd" ]
