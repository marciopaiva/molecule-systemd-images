# Local Testing Guide

## Requirements

- Podman >= 4.0
- Python 3.11+ (3.11 or 3.12 for images that need ansible-core 2.16, 3.13+ for `fedora:45`)
- Ansible Molecule (CalVer releases, e.g. 26.x) with `molecule-plugins[podman]`
- Ansible collections: `containers.podman`, `community.docker`, `ansible.posix`

## Quick Start

### Install Everything

```bash
pip install molecule 'molecule-plugins[podman]'
ansible-galaxy collection install containers.podman community.docker ansible.posix
```

### Build Specific Distribution

```bash
# Build latest versions
make amazonlinux    # Amazon Linux 2023
make rockylinux     # Rocky Linux 8, 9, 10
make almalinux      # AlmaLinux 8, 9, 10
make oraclelinux    # Oracle Linux 8, 9, 10
make debian         # Debian 12, 13
make fedora         # Fedora 31, 32, 36-45
make ubuntu         # Ubuntu 18.04-24.04, 26.04
make opensuse       # openSUSE Leap 15.4-15.6, 16.0, 16.1
make archlinux      # Arch Linux (rolling)

# Build all images
make build
```

### Test Individual Image

```bash
# Run interactive shell
podman run -it --rm mpaivabarbosa/molecule-systemd-almalinux:10 /bin/bash

# Test systemd
podman run -d --privileged mpaivabarbosa/molecule-systemd-oraclelinux:10

# Check OS version
podman run --rm mpaivabarbosa/molecule-systemd-almalinux:10 cat /etc/os-release
```

### Verify Molecule Setup

```bash
# Check Molecule version and installed drivers
molecule --version
molecule drivers

# Run the scenario in tests/molecule, as CI does
./scripts/molecule-test.sh ubuntu 24.04
```

The script reads the Python version from the image and picks a matching ansible-core. See [Choosing an ansible-core version](README.md#choosing-an-ansible-core-version).

## Troubleshooting

### Registry Login

Images are published to Docker Hub under `mpaivabarbosa/`:
```bash
podman login docker.io
```

### Build Issues
```bash
# Check Podman status
podman info

# Test simple build
podman build -t test ./images/debian-family/ubuntu/24.04
```

## Testing Workflow

1. **Build locally**: `make build`
2. **Smoke test**: `./scripts/test-image.sh <os> <version>`
3. **Run Molecule**: `./scripts/molecule-test.sh <os> <version>`
4. **Clean up**: `make clean`
