# Example Configurations

This directory contains example configurations for using the Molecule Systemd Images.

## molecule.yml

Complete example configuration file showing:

- **Modern distributions** - Latest recommended versions
- **Optimized settings** - Best practices for the Molecule containers driver
- **Full test sequence** - Complete testing workflow

## Usage

1. **Copy to your role:**
   ```bash
   cp examples/molecule.yml examples/requirements.yml your-role/molecule/default/
   ```

2. **Customize platforms:**
   - Remove distributions you don't need
   - Add specific versions if required
   - Adjust hostnames and settings

3. **Run tests:**
   ```bash
   cd your-role
   molecule test
   ```

## Platform Selection

**For comprehensive testing:**
- Use one platform per distribution, as in `molecule.yml`
- Images with Python 3.8 or older need ansible-core 2.16, so keep them in a separate scenario or CI job. See [Choosing an ansible-core version](../README.md#choosing-an-ansible-core-version)

**For focused testing:**
- Choose 2-3 key distributions
- Include at least one from each family

**For CI/CD:**
- Use latest versions only
- Consider build time vs coverage trade-offs

## Performance Tips

- Use `pre_build_image: true` to avoid rebuilding
- Enable `privileged: true` for systemd support
- Mount `/sys/fs/cgroup:ro` for proper systemd operation
- Set `override_command: false` to use systemd init
