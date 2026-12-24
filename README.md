<div align="center">

<img src="docs/assets/logo.svg" width="96" alt="">

# Molecule Systemd Images

**Test Ansible roles against real systemd, on 10 Linux distributions.**

[![Build](https://img.shields.io/github/actions/workflow/status/marciopaiva/molecule-systemd-images/build.yml?branch=master&style=flat-square&label=build)](https://github.com/marciopaiva/molecule-systemd-images/actions/workflows/build.yml)
[![Release](https://img.shields.io/github/v/release/marciopaiva/molecule-systemd-images?style=flat-square&color=0891b2)](https://github.com/marciopaiva/molecule-systemd-images/releases)
[![Docker Pulls](https://img.shields.io/docker/pulls/mpaivabarbosa/molecule-systemd-ubuntu?style=flat-square&label=ubuntu%20pulls&color=0891b2)](https://hub.docker.com/u/mpaivabarbosa)
[![License](https://img.shields.io/github/license/marciopaiva/molecule-systemd-images?style=flat-square&color=0891b2)](LICENSE)

[Quick start](#quick-start) · [Images](#supported-images) · [ansible-core versions](#choosing-an-ansible-core-version) · [Troubleshooting](#troubleshooting) · [Docker Hub](https://hub.docker.com/u/mpaivabarbosa)

</div>

- **Ready for Molecule**: systemd, Python 3 and an `ansible` user with passwordless sudo
- **amd64 and arm64**: runs natively on Apple silicon and ARM servers (Arch Linux is amd64 only)
- **Rebuilt every week**: each image has to pass a real Molecule run before it is published

> [!WARNING]
> For testing only. The containers run privileged, so do not use them in production.

## Quick start

You need [Podman](https://podman.io/docs/installation) and Python 3.12 or newer.

**1. Install Molecule**

```bash
pip install molecule 'molecule-plugins[podman]'
ansible-galaxy collection install containers.podman community.docker ansible.posix
```

**2. Choose your images** in `molecule/default/molecule.yml`

```yaml
driver:
  name: containers

platforms:
  - name: ubuntu
    image: docker.io/mpaivabarbosa/molecule-systemd-ubuntu:26.04
    privileged: true
    pre_build_image: true
    override_command: false
    volumes:
      - /sys/fs/cgroup:/sys/fs/cgroup:ro

  - name: rockylinux
    image: docker.io/mpaivabarbosa/molecule-systemd-rockylinux:10
    privileged: true
    pre_build_image: true
    override_command: false
    volumes:
      - /sys/fs/cgroup:/sys/fs/cgroup:ro

provisioner:
  name: ansible
  config_options:
    defaults:
      remote_user: ansible

verifier:
  name: ansible
```

**3. Run your tests**

```bash
molecule test
```

Tasks that need root also need `become: true`. For one platform per distribution, copy [`examples/molecule.yml`](examples/molecule.yml).

## Supported images

Image names follow `docker.io/mpaivabarbosa/molecule-systemd-<distribution>:<tag>`.

<!-- images:start -->
| Distribution | Tags |
|---|---|
| [Amazon Linux](https://hub.docker.com/r/mpaivabarbosa/molecule-systemd-amazonlinux) | `latest` `2023` |
| [Rocky Linux](https://hub.docker.com/r/mpaivabarbosa/molecule-systemd-rockylinux) | `latest` `10` `9` `8` |
| [AlmaLinux](https://hub.docker.com/r/mpaivabarbosa/molecule-systemd-almalinux) | `latest` `10` `9` `8` |
| [Oracle Linux](https://hub.docker.com/r/mpaivabarbosa/molecule-systemd-oraclelinux) | `latest` `10` `9` `8` |
| [Debian](https://hub.docker.com/r/mpaivabarbosa/molecule-systemd-debian) | `latest` `13` `12` |
| [Fedora](https://hub.docker.com/r/mpaivabarbosa/molecule-systemd-fedora) | `latest` `45` `44` |
| [Ubuntu](https://hub.docker.com/r/mpaivabarbosa/molecule-systemd-ubuntu) | `latest` `26.04` `24.04` `22.04` |
| [openSUSE Leap](https://hub.docker.com/r/mpaivabarbosa/molecule-systemd-opensuse) | `latest` `16.1` `16.0` |
| [Arch Linux](https://hub.docker.com/r/mpaivabarbosa/molecule-systemd-archlinux) | `latest` |

<details>
<summary><b>19 frozen end-of-life tags</b></summary>

These stay on Docker Hub, but are no longer rebuilt and get no security fixes.

| Distribution | Frozen tags |
|---|---|
| [CentOS](https://hub.docker.com/r/mpaivabarbosa/molecule-systemd-centos) | `8` |
| [Fedora](https://hub.docker.com/r/mpaivabarbosa/molecule-systemd-fedora) | `43` `42` `41` `40` `39` `38` `37` `36` `32` `31` |
| [Ubuntu](https://hub.docker.com/r/mpaivabarbosa/molecule-systemd-ubuntu) | `23.04` `21.04` `20.04` `19.10` `18.04` |
| [openSUSE Leap](https://hub.docker.com/r/mpaivabarbosa/molecule-systemd-opensuse) | `15.6` `15.5` `15.4` |

</details>
<!-- images:end -->

## Choosing an ansible-core version

The Python inside the image decides which ansible-core works. A plain `pip install molecule` is fine for most images, but not for these:

<!-- core:start -->
| Images | ansible-core | Python on your machine |
|---|---|---|
| `fedora:45` | 2.22 or newer | 3.13 or newer |
| `fedora:32` `ubuntu:20.04` | 2.16 to 2.19 | 3.11 or 3.12 |
| `centos:8` `rockylinux:8` `almalinux:8` `oraclelinux:8` `fedora:31` `ubuntu:19.10` `ubuntu:18.04` `opensuse:15.6` `opensuse:15.5` `opensuse:15.4` | 2.16 | 3.11 or 3.12 |
<!-- core:end -->

For the images that need 2.16:

```bash
pip install molecule 'molecule-plugins[podman]' 'ansible-core==2.16.*'
```

## Troubleshooting

| Symptom | Fix |
|---|---|
| `Ansible requires Python 3.9 or newer on the target`, or a Python `SyntaxError` | Use [ansible-core 2.16](#choosing-an-ansible-core-version) |
| `Module result deserialization failed` on Fedora 45 | Use Python 3.13 or newer on your machine, so that `pip` installs ansible-core 2.22 |
| `Failed to connect to bus` | Set `privileged: true` and `override_command: false` on the platform |
| `systemctl is-system-running` reports `degraded` | Nothing to fix. Some kernel mounts cannot start in a container |

More in the [troubleshooting guide](docs/TROUBLESHOOTING.md), or [open an issue](https://github.com/marciopaiva/molecule-systemd-images/issues).

## Build and test locally

```bash
./scripts/build-image.sh ubuntu 24.04   # Build one image
make test IMAGE=ubuntu:24.04            # Run the same tests as CI
make help                               # Show everything else
```

All images are defined in [`versions.json`](versions.json). To add a version, see [CONTRIBUTING](docs/CONTRIBUTING.md). To report a vulnerability, see [SECURITY](docs/SECURITY.md).

## License

[MIT](LICENSE)
