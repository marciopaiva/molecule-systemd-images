# openSUSE Leap with systemd for Ansible Molecule

![Docker Pulls](https://img.shields.io/docker/pulls/mpaivabarbosa/molecule-systemd-opensuse?logo=docker&label=pulls)
![Image Size](https://img.shields.io/docker/image-size/mpaivabarbosa/molecule-systemd-opensuse/16.1?logo=docker&label=size)

openSUSE Leap images with systemd, for testing roles that target openSUSE and SUSE Linux Enterprise.

⚠️ **For testing only.** These images run systemd in a privileged container and give the `ansible` user passwordless sudo. Do not use them in production.

Source and issues: [github.com/marciopaiva/molecule-systemd-images](https://github.com/marciopaiva/molecule-systemd-images)

## Tags

Supported releases, rebuilt and tested every week:

| Tag | Python | ansible-core | Upstream support ends | Platforms |
|---|---|---|---|---|
| `latest`, `16.1` | 3.13 | current | 2028-11 | amd64, arm64 |
| `16.0` | 3.13 | current | 2027-10 | amd64, arm64 |

### Frozen tags

These releases are end-of-life. The tags stay available but are **no longer rebuilt** and get no security fixes.

| Tag | Python | ansible-core | Upstream support ends | Platforms |
|---|---|---|---|---|
| `15.6` | 3.6 | 2.16 | 2026-04 | amd64 |
| `15.5` | 3.6 | 2.16 | 2024-12 | amd64 |
| `15.4` | 3.6 | 2.16 | 2023-12 | amd64 |

## Choosing an ansible-core version

Current ansible-core releases need Python 3.9 or newer on the managed host. For `15.6`, `15.5`, `15.4`, install ansible-core 2.16, which needs Python 3.11 or 3.12 on the machine that runs Molecule:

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
  - name: opensuse-16-1
    image: docker.io/mpaivabarbosa/molecule-systemd-opensuse:16.1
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
podman run -d --name opensuse --privileged docker.io/mpaivabarbosa/molecule-systemd-opensuse:16.1
podman exec opensuse systemctl is-system-running
podman exec -it opensuse bash
```

With Docker, also share the host cgroup namespace:

```bash
docker run -d --name opensuse --privileged --cgroupns=host \
  -v /sys/fs/cgroup:/sys/fs/cgroup:rw --tmpfs /run --tmpfs /tmp \
  mpaivabarbosa/molecule-systemd-opensuse:16.1
```

`degraded` is a normal state here: some kernel mounts cannot start inside a container.

## What is included

- systemd as the default command
- Python 3 and pip
- An `ansible` user with passwordless sudo
- `bash`, `vim`, `ip`, `ps` and `sysctl`

## Notes

- The `zypper` module is part of the `community.general` collection, so add it to your `requirements.yml`.
- The `ansible` user gets sudo from `/etc/sudoers.d/ansible`, not from a `wheel` group.
- Leap 16 keeps its default sudo policy in `/usr/etc/sudoers`.

## License

MIT for the build files ([LICENSE](https://github.com/marciopaiva/molecule-systemd-images/blob/master/LICENSE)). The packages in the image keep their own licenses.
