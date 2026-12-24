# Amazon Linux with systemd for Ansible Molecule

![Docker Pulls](https://img.shields.io/docker/pulls/mpaivabarbosa/molecule-systemd-amazonlinux?logo=docker&label=pulls)
![Image Size](https://img.shields.io/docker/image-size/mpaivabarbosa/molecule-systemd-amazonlinux/2023?logo=docker&label=size)

Amazon Linux images with systemd, for testing roles that target AWS.

⚠️ **For testing only.** These images run systemd in a privileged container and give the `ansible` user passwordless sudo. Do not use them in production.

Source and issues: [github.com/marciopaiva/molecule-systemd-images](https://github.com/marciopaiva/molecule-systemd-images)

## Tags

Supported releases, rebuilt and tested every week:

| Tag | Python | ansible-core | Upstream support ends | Platforms |
|---|---|---|---|---|
| `latest`, `2023` | 3.9 | current | 2029-06 | amd64, arm64 |

Older tags still on Docker Hub (`2`) are unmaintained and may not work.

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
  - name: amazonlinux-2023
    image: docker.io/mpaivabarbosa/molecule-systemd-amazonlinux:2023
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
podman run -d --name amazonlinux --privileged docker.io/mpaivabarbosa/molecule-systemd-amazonlinux:2023
podman exec amazonlinux systemctl is-system-running
podman exec -it amazonlinux bash
```

With Docker, also share the host cgroup namespace:

```bash
docker run -d --name amazonlinux --privileged --cgroupns=host \
  -v /sys/fs/cgroup:/sys/fs/cgroup:rw --tmpfs /run --tmpfs /tmp \
  mpaivabarbosa/molecule-systemd-amazonlinux:2023
```

`degraded` is a normal state here: some kernel mounts cannot start inside a container.

## What is included

- systemd as the default command
- Python 3 and pip
- An `ansible` user with passwordless sudo
- `bash`, `vim`, `ip`, `ps` and `sysctl`

## License

MIT for the build files ([LICENSE](https://github.com/marciopaiva/molecule-systemd-images/blob/master/LICENSE)). The packages in the image keep their own licenses.
