# Arch Linux with systemd for Ansible Molecule

![Docker Pulls](https://img.shields.io/docker/pulls/mpaivabarbosa/molecule-systemd-archlinux?logo=docker&label=pulls)
![Image Size](https://img.shields.io/docker/image-size/mpaivabarbosa/molecule-systemd-archlinux/latest?logo=docker&label=size)

Arch Linux image with systemd, for testing roles against a rolling release.

⚠️ **For testing only.** These images run systemd in a privileged container and give the `ansible` user passwordless sudo. Do not use them in production.

Source and issues: [github.com/marciopaiva/molecule-systemd-images](https://github.com/marciopaiva/molecule-systemd-images)

## Tags

Supported releases, rebuilt and tested every week:

| Tag | Python | ansible-core | Upstream support ends | Platforms |
|---|---|---|---|---|
| `latest` | rolling | current | rolling | amd64 |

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
  - name: archlinux-latest
    image: docker.io/mpaivabarbosa/molecule-systemd-archlinux:latest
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
podman run -d --name archlinux --privileged docker.io/mpaivabarbosa/molecule-systemd-archlinux:latest
podman exec archlinux systemctl is-system-running
podman exec -it archlinux bash
```

With Docker, also share the host cgroup namespace:

```bash
docker run -d --name archlinux --privileged --cgroupns=host \
  -v /sys/fs/cgroup:/sys/fs/cgroup:rw --tmpfs /run --tmpfs /tmp \
  mpaivabarbosa/molecule-systemd-archlinux:latest
```

`degraded` is a normal state here: some kernel mounts cannot start inside a container.

## What is included

- systemd as the default command
- Python 3 and pip
- An `ansible` user with passwordless sudo
- `bash`, `vim`, `ip`, `ps` and `sysctl`

## Notes

- The `pacman` module is part of the `community.general` collection, so add it to your `requirements.yml`.
- Update the whole system (`update_cache: true` and `upgrade: true`) before installing packages. Arch does not support partial upgrades.

## License

MIT for the build files ([LICENSE](https://github.com/marciopaiva/molecule-systemd-images/blob/master/LICENSE)). The packages in the image keep their own licenses.
