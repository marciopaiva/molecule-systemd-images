# Security Policy

These images are for testing Ansible roles with Molecule. They run systemd in a **privileged** container and give the `ansible` user passwordless sudo, so a process inside can take over the host. Never use them in production or expose them to untrusted code or networks.

## Reporting a Vulnerability

Please do not open a public issue. Use GitHub's private reporting instead: [Report a vulnerability](https://github.com/marciopaiva/molecule-systemd-images/security/advisories/new).

Include the image and tag, the steps to reproduce, and the impact. This is a volunteer project, so there is no guaranteed response time.

Vulnerabilities in distribution packages should be reported to the distribution. The weekly rebuild picks up its fixes.

## Supported Images

| Images | Security updates |
|---|---|
| Supported releases | Weekly rebuild with the distribution's current packages |
| Frozen (end-of-life) releases | None, these tags are no longer rebuilt |
| Tags no longer listed in the README | None |

The [README](../README.md#supported-images) lists which releases are supported and which are frozen.

## What the Build Does

- Starts from the distribution's image on Docker Hub
- Runs a smoke test and a Molecule scenario before pushing
- Scans with Trivy for HIGH and CRITICAL findings. The result is in the workflow log and does not block the push
- Pins GitHub Actions to commit hashes, and Trivy to a version and checksum
- Builds and tests without registry credentials. A separate job pushes only images that passed on every architecture

The images are not signed and the builds are not reproducible.

## Recommendations

- Run Molecule on a disposable CI runner or a virtual machine
- Prefer rootless Podman, which limits what a privileged container can reach
- Pin a digest when you need the exact same image every time, because supported tags are rebuilt every week
- Scan an image yourself with `trivy image mpaivabarbosa/molecule-systemd-ubuntu:26.04`
