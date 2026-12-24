# CentOS with systemd for Ansible Molecule

![Docker Pulls](https://img.shields.io/docker/pulls/mpaivabarbosa/molecule-systemd-centos?logo=docker&label=pulls)
![Image Size](https://img.shields.io/docker/image-size/mpaivabarbosa/molecule-systemd-centos/8?logo=docker&label=size)

CentOS Linux 8 image with systemd, kept for roles that still have to support it. CentOS Linux is end-of-life. For new work use [Rocky Linux](https://hub.docker.com/r/mpaivabarbosa/molecule-systemd-rockylinux) or [AlmaLinux](https://hub.docker.com/r/mpaivabarbosa/molecule-systemd-almalinux).

⚠️ **For testing only.** These images run systemd in a privileged container and give the `ansible` user passwordless sudo. Do not use them in production.

Source and issues: [github.com/marciopaiva/molecule-systemd-images](https://github.com/marciopaiva/molecule-systemd-images)

## Tags

### End-of-life tags

These releases get no security fixes from the distribution. Use them only for roles that still have to support them.

| Tag | Python | ansible-core | Upstream support ends | Platforms |
|---|---|---|---|---|
| `8` | 3.6 | 2.16 | 2021-12 | amd64 |

Older tags still on Docker Hub (`7`, `latest`) are unmaintained and may not work.

## Choosing an ansible-core version

Current ansible-core releases need Python 3.9 or newer on the managed host. For `8`, install ansible-core 2.16, which needs Python 3.11 or 3.12 on the machine that runs Molecule:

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
  - name: centos-8
    image: docker.io/mpaivabarbosa/molecule-systemd-centos:8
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
podman run -d --name centos --privileged docker.io/mpaivabarbosa/molecule-systemd-centos:8
podman exec centos systemctl is-system-running
podman exec -it centos bash
```

With Docker, also share the host cgroup namespace:

```bash
docker run -d --name centos --privileged --cgroupns=host \
  -v /sys/fs/cgroup:/sys/fs/cgroup:rw --tmpfs /run --tmpfs /tmp \
  mpaivabarbosa/molecule-systemd-centos:8
```

`degraded` is a normal state here: some kernel mounts cannot start inside a container.

## What is included

- systemd as the default command
- Python 3 and pip
- An `ansible` user with passwordless sudo
- `bash`, `vim`, `ip`, `ps` and `sysctl`

## Notes

- Packages come from `vault.centos.org`, which no longer changes.
- There is no maintained `latest` tag. The one on Docker Hub dates from 2020, so always use `8`.

## License

MIT for the build files ([LICENSE](https://github.com/marciopaiva/molecule-systemd-images/blob/master/LICENSE)). The packages in the image keep their own licenses.
