# Contributing to Molecule Systemd Images

Thank you for your interest in contributing! This document provides guidelines for contributing to the project.

## 🚀 Quick Start

1. **Fork the repository**
2. **Clone your fork**
3. **Create a feature branch**
4. **Make your changes**
5. **Test locally**
6. **Submit a pull request**

## 📁 Project Structure

```
molecule-systemd-images/
├── versions.json        # Every image: base, Python, end of support, architectures
├── images/              # One Dockerfile per family
│   ├── rhel/            # Amazon Linux, CentOS, Rocky, Alma, Oracle Linux, Fedora
│   ├── debian/          # Debian and Ubuntu
│   ├── suse/            # openSUSE Leap
│   └── arch/            # Arch Linux
├── scripts/             # Build, test and generator scripts
├── docs/                # Documentation
│   └── dockerhub/       # Docker Hub pages, generated from versions.json
├── tests/molecule/      # Molecule scenario run against every image
└── examples/            # Usage examples
```

## 🐳 Adding a New Version

1. Add an entry to `versions.json`:

   ```json
   {
     "version": "28.04",
     "base": "ubuntu:28.04",
     "python": "3.16",
     "eol": "2033-05",
     "latest": true,
     "status": "supported",
     "arch": ["amd64", "arm64"]
   }
   ```

   Remove `latest` from the previous version. The CI matrix, the Makefile and the tags follow from this file.

2. Update the generated documentation: `make readme`
3. Build and test it: `./scripts/build-image.sh ubuntu 28.04 && make test IMAGE=ubuntu:28.04`

When a release reaches end-of-life, set its `status` to `frozen`. Its tag stays on Docker Hub but is no longer rebuilt.

A new distribution needs its own entry under `distros`. If no existing family fits, also add `images/<family>/Dockerfile`.

## 🧪 Testing Guidelines

### Local Testing

```bash
# Build one image
./scripts/build-image.sh ubuntu 24.04

# Smoke test and Molecule scenario
make test IMAGE=ubuntu:24.04

# Generated files are up to date
make check
```

### Required Tests

All images must pass:
- ✅ Basic container run
- ✅ Systemd availability
- ✅ Python 3 installation
- ✅ Ansible user creation
- ✅ Sudo privileges
- ✅ Molecule scenario in `tests/molecule`

## 📝 Documentation Standards

### README Updates

The files in `docs/dockerhub/` and the image list in `README.md` are generated. Edit `versions.json` or the templates in `scripts/images.py`, then run `make readme`.

### Commit Messages

Use conventional commits:
```
feat: add Rocky Linux 9 support
fix: correct CentOS 8 repository URLs
docs: update contributing guidelines
```

## 🔧 Development Workflow

### 1. Local Development

```bash
# Clone repository
git clone https://github.com/marciopaiva/molecule-systemd-images.git
cd molecule-systemd-images

# Create feature branch
git checkout -b feature/add-new-os

# Make changes
# ...

# Test changes
./scripts/build-image.sh newos version
make test IMAGE=newos:version
```

### 2. Pull Request Process

1. **Ensure all tests pass**
2. **Update documentation**
3. **Add changelog entry**
4. **Request review**

### 3. Review Criteria

- ✅ Builds successfully
- ✅ Passes all tests
- ✅ Documentation updated
- ✅ Follows project conventions
- ✅ No security vulnerabilities

## 🐛 Bug Reports

### Before Reporting

1. Check existing issues
2. Test with latest version
3. Verify it's not a configuration issue

### Bug Report Template

```markdown
**Description**
Brief description of the issue

**Environment**
- OS: [e.g., Ubuntu 24.04]
- Container Engine: [e.g., Podman 4.0]
- Image: [e.g., mpaivabarbosa/molecule-systemd-ubuntu:24.04]

**Steps to Reproduce**
1. Step one
2. Step two
3. Step three

**Expected Behavior**
What should happen

**Actual Behavior**
What actually happens

**Additional Context**
Any other relevant information
```

## 💡 Feature Requests

### Guidelines

- Explain the use case
- Provide implementation suggestions
- Consider backward compatibility
- Discuss maintenance implications

## 📋 Code Style

### Dockerfile Standards

```dockerfile
# Use official base images
FROM ubuntu:24.04

# Group RUN commands
RUN apt-get update && \
    apt-get install -y \
        package1 \
        package2 && \
    apt-get clean

# Clear package caches
RUN rm -rf /var/lib/apt/lists/*
```

### Shell Script Standards

```bash
#!/bin/bash
set -e  # Exit on error

# Use meaningful variable names
CONTAINER_ENGINE="${CONTAINER_ENGINE:-podman}"

# Add error handling
if ! command -v "${CONTAINER_ENGINE}" &> /dev/null; then
    echo "Error: ${CONTAINER_ENGINE} not found"
    exit 1
fi
```

## 🔒 Security Guidelines

- Never include credentials in code
- Use official base images only
- Keep packages updated
- Follow least privilege principle
- Scan for vulnerabilities

## 📞 Getting Help

- **Issues**: GitHub Issues for bugs and features
- **Security**: See SECURITY.md for security issues

## 📄 License

By contributing, you agree that your contributions will be licensed under the MIT License.
