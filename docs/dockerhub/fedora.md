# Fedora with systemd for Ansible Molecule

![Docker Pulls](https://img.shields.io/docker/pulls/mpaivabarbosa/molecule-systemd-fedora?logo=docker&label=pulls)
![Image Size](https://img.shields.io/docker/image-size/mpaivabarbosa/molecule-systemd-fedora/45?logo=docker&label=size)

Fedora images with systemd, for testing roles against recent software and upcoming RHEL features.

⚠️ **For testing only.** These images run systemd in a privileged container and give the `ansible` user passwordless sudo. Do not use them in production.

Source and issues: [github.com/marciopaiva/molecule-systemd-images](https://github.com/marciopaiva/molecule-systemd-images)

## Tags

Supported releases, rebuilt and tested every week:

| Tag | Python | ansible-core | Upstream support ends | Platforms |
|---|---|---|---|---|
| `latest`, `45` | 3.15 | 2.22 or newer | 2027-12 | amd64, arm64 |
| `44` | 3.14 | current | 2027-06 | amd64, arm64 |

### Frozen tags

These releases are end-of-life. The tags stay available but are **no longer rebuilt** and get no security fixes.

| Tag | Python | ansible-core | Upstream support ends | Platforms |
|---|---|---|---|---|
| `43` | 3.14 | current | 2026-12 | amd64 |
| `42` | 3.13 | current | 2026-05 | amd64 |
| `41` | 3.13 | current | 2025-12 | amd64 |
| `40` | 3.12 | current | 2025-05 | amd64 |
| `39` | 3.12 | current | 2024-11 | amd64 |
| `38` | 3.11 | current | 2024-05 | amd64 |
| `37` | 3.11 | current | 2023-12 | amd64 |
| `36` | 3.10 | current | 2023-05 | amd64 |
| `32` | 3.8 | 2.16 to 2.19 | 2021-05 | amd64 |
| `31` | 3.7 | 2.16 | 2020-11 | amd64 |

## Choosing an ansible-core version

`45` has Python 3.15, which needs ansible-core 2.22 or newer. That release needs Python 3.13 or newer on the machine that runs Molecule. On an older Python, `pip` silently installs an older ansible-core, and every module fails with `Module result deserialization failed`.

Current ansible-core releases need Python 3.9 or newer on the managed host. For `32`, `31`, install ansible-core 2.16, which needs Python 3.11 or 3.12 on the machine that runs Molecule:

```bash
pip install molecule 'molecule-plugins[podman]' 'ansible-core==2.16.*'
```

With a newer release, fact gathering fails with `Ansible requires Python 3.9 or newer on the target` or a Python syntax error.

## Use with Molecule

```bash
pip install molecule 'molecule-plugins[podman]'
ansible-galaxy collection install containers.podman community.docker ansible.posix
```

`molecule/default/molecule.yml`:

```yaml
driver:
  name: containers

platforms:
  - name: fedora-45
    image: docker.io/mpaivabarbosa/molecule-systemd-fedora:45
    privileged: true
    volumes:
      - /sys/fs/cgroup:/sys/fs/cgroup:ro
    pre_build_image: true
    override_command: false

provisioner:
  name: ansible
  config_options:
    defaults:
      remote_user: ansible

verifier:
  name: ansible
```

Set `become: true` in your playbook when a task needs root, then run `molecule test`.

## Run without Molecule

```bash
podman run -d --name fedora --privileged docker.io/mpaivabarbosa/molecule-systemd-fedora:45
podman exec fedora systemctl is-system-running
podman exec -it fedora bash
```

With Docker, also share the host cgroup namespace:

```bash
docker run -d --name fedora --privileged --cgroupns=host \
  -v /sys/fs/cgroup:/sys/fs/cgroup:rw --tmpfs /run --tmpfs /tmp \
  mpaivabarbosa/molecule-systemd-fedora:45
```

`degraded` is a normal state here: some kernel mounts cannot start inside a container.

## What is included

- systemd as the default command
- Python 3 and pip
- An `ansible` user with passwordless sudo
- `bash`, `vim`, `ip`, `ps` and `sysctl`

## Notes

- Fedora supports each release for about 13 months, so expect tags to reach end-of-life quickly.
- `31` and `32` sometimes need 90 seconds to boot. If a role fails early, wait until `systemctl is-system-running` reports `running` or `degraded`.

## License

MIT for the build files ([LICENSE](https://github.com/marciopaiva/molecule-systemd-images/blob/master/LICENSE)). The packages in the image keep their own licenses.
