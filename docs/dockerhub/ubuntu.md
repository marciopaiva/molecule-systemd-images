# Ubuntu with systemd for Ansible Molecule

![Docker Pulls](https://img.shields.io/docker/pulls/mpaivabarbosa/molecule-systemd-ubuntu?logo=docker&label=pulls)
![Image Size](https://img.shields.io/docker/image-size/mpaivabarbosa/molecule-systemd-ubuntu/26.04?logo=docker&label=size)

Ubuntu LTS images with systemd, for testing Ansible roles with Molecule.

⚠️ **For testing only.** These images run systemd in a privileged container and give the `ansible` user passwordless sudo. Do not use them in production.

Source and issues: [github.com/marciopaiva/molecule-systemd-images](https://github.com/marciopaiva/molecule-systemd-images)

## Tags

Supported releases, rebuilt and tested every week:

| Tag | Python | ansible-core | Upstream support ends | Platforms |
|---|---|---|---|---|
| `latest`, `26.04` | 3.14 | current | 2031-05 | amd64, arm64 |
| `24.04` | 3.12 | current | 2029-05 | amd64, arm64 |
| `22.04` | 3.10 | current | 2027-06 | amd64, arm64 |

### Frozen tags

These releases are end-of-life. The tags stay available but are **no longer rebuilt** and get no security fixes.

| Tag | Python | ansible-core | Upstream support ends | Platforms |
|---|---|---|---|---|
| `23.04` | 3.11 | current | 2024-01 | amd64 |
| `21.04` | 3.9 | current | 2022-01 | amd64 |
| `20.04` | 3.8 | 2.16 to 2.19 | 2025-05 | amd64 |
| `19.10` | 3.7 | 2.16 | 2020-07 | amd64 |
| `18.04` | 3.6 | 2.16 | 2023-05 | amd64 |

## Choosing an ansible-core version

Current ansible-core releases need Python 3.9 or newer on the managed host. For `20.04`, `19.10`, `18.04`, install ansible-core 2.16, which needs Python 3.11 or 3.12 on the machine that runs Molecule:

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
  - name: ubuntu-26-04
    image: docker.io/mpaivabarbosa/molecule-systemd-ubuntu:26.04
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
podman run -d --name ubuntu --privileged docker.io/mpaivabarbosa/molecule-systemd-ubuntu:26.04
podman exec ubuntu systemctl is-system-running
podman exec -it ubuntu bash
```

With Docker, also share the host cgroup namespace:

```bash
docker run -d --name ubuntu --privileged --cgroupns=host \
  -v /sys/fs/cgroup:/sys/fs/cgroup:rw --tmpfs /run --tmpfs /tmp \
  mpaivabarbosa/molecule-systemd-ubuntu:26.04
```

`degraded` is a normal state here: some kernel mounts cannot start inside a container.

## What is included

- systemd as the default command
- Python 3 and pip
- An `ansible` user with passwordless sudo
- `bash`, `vim`, `ip`, `ps` and `sysctl`

## Notes

- Only LTS releases are added. The dates are for standard support, without Ubuntu Pro.
- `python3-apt` is installed, so the `ansible.builtin.apt` module works without extra steps.
- The package index is not kept in the image. Use `update_cache: true` on the first `apt` task.

## License

MIT for the build files ([LICENSE](https://github.com/marciopaiva/molecule-systemd-images/blob/master/LICENSE)). The packages in the image keep their own licenses.
