# Arch Linux.
# Build with scripts/build-image.sh, which reads BASE_IMAGE from versions.json.
ARG BASE_IMAGE
FROM ${BASE_IMAGE}

LABEL org.opencontainers.image.source="https://github.com/marciopaiva/molecule-systemd-images" \
      org.opencontainers.image.licenses="MIT" \
      maintainer="Marcio Barbosa <mpaivabarbosa@gmail.com>"

# Refresh the keyring first, or signatures of new packages may not verify
RUN pacman -Sy --noconfirm archlinux-keyring && \
    pacman -Syu --noconfirm systemd python python-pip sudo bash vim iproute2 procps-ng && \
    pacman -Scc --noconfirm && \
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

# Create the `ansible` user with passwordless sudo
ENV ANSIBLE_USER=ansible SUDO_GROUP=wheel
RUN sed -i "s/^# \(%${SUDO_GROUP} ALL=(ALL:ALL)\) ALL$/\1 NOPASSWD:ALL/" /etc/sudoers && \
    groupadd -r "${ANSIBLE_USER}" && \
    useradd -m -g "${ANSIBLE_USER}" -G "${SUDO_GROUP}" "${ANSIBLE_USER}" && \
    visudo -c

VOLUME [ "/sys/fs/cgroup", "/tmp", "/run" ]

CMD [ "/usr/lib/systemd/systemd" ]
