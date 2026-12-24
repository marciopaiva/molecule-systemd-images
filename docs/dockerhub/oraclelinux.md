# Oracle Linux with systemd for Ansible Molecule

![Docker Pulls](https://img.shields.io/docker/pulls/mpaivabarbosa/molecule-systemd-oraclelinux?logo=docker&label=pulls)
![Image Size](https://img.shields.io/docker/image-size/mpaivabarbosa/molecule-systemd-oraclelinux/10?logo=docker&label=size)

Oracle Linux images with systemd, for testing roles that target Oracle Linux and RHEL.

⚠️ **For testing only.** These images run systemd in a privileged container and give the `ansible` user passwordless sudo. Do not use them in production.

Source and issues: [github.com/marciopaiva/molecule-systemd-images](https://github.com/marciopaiva/molecule-systemd-images)

## Tags

Supported releases, rebuilt and tested every week:

| Tag | Python | ansible-core | Upstream support ends | Platforms |
|---|---|---|---|---|
| `latest`, `10` | 3.12 | current | 2035-06 | amd64, arm64 |
| `9` | 3.9 | current | 2032-06 | amd64, arm64 |
| `8` | 3.6 | 2.16 | 2029-07 | amd64, arm64 |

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
  - name: oraclelinux-10
    image: docker.io/mpaivabarbosa/molecule-systemd-oraclelinux:10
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
podman run -d --name oraclelinux --privileged docker.io/mpaivabarbosa/molecule-systemd-oraclelinux:10
podman exec oraclelinux systemctl is-system-running
podman exec -it oraclelinux bash
```

With Docker, also share the host cgroup namespace:

```bash
docker run -d --name oraclelinux --privileged --cgroupns=host \
  -v /sys/fs/cgroup:/sys/fs/cgroup:rw --tmpfs /run --tmpfs /tmp \
  mpaivabarbosa/molecule-systemd-oraclelinux:10
```

`degraded` is a normal state here: some kernel mounts cannot start inside a container.

## What is included

- systemd as the default command
- Python 3 and pip
- An `ansible` user with passwordless sudo
- `bash`, `vim`, `ip`, `ps` and `sysctl`

## Notes

- Version 8 ships Python 3.6, which current ansible-core releases no longer support on managed hosts. See the ansible-core section above.

## License

MIT for the build files ([LICENSE](https://github.com/marciopaiva/molecule-systemd-images/blob/master/LICENSE)). The packages in the image keep their own licenses.
