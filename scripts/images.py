#!/usr/bin/env python3
"""Everything derived from versions.json.

  images.py list [--all] [OS ...]   os and version of every image to build
  images.py show OS VERSION         family, base image and "latest" flag
  images.py distros                 distribution names
  images.py matrix                  GitHub Actions matrices
  images.py readme [--check]        write (or verify) README.md and docs/dockerhub
  images.py upstream                compare with endoflife.date, exit 1 on news
"""

import argparse
import datetime
import json
import pathlib
import sys
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
RUNNERS = {"amd64": "ubuntu-24.04", "arm64": "ubuntu-24.04-arm"}
UPSTREAM = {"amazonlinux": "amazon-linux", "rockylinux": "rocky-linux", "oraclelinux": "oracle-linux"}
REPO = "https://github.com/marciopaiva/molecule-systemd-images"


def minor(image):
    return 99 if image["python"] == "rolling" else int(image["python"].split(".")[1])


def core(image):
    """ansible-core releases that support the Python in this image."""
    if minor(image) < 8:
        return "2.16"
    if minor(image) < 9:
        return "2.16 to 2.19"
    return "2.22 or newer" if image["python"] == "3.15" else "current"


def tag(image):
    names = [f"`{image['version']}`"]
    if image.get("latest") and image["version"] != "latest":
        names.insert(0, "`latest`")
    return ", ".join(names)


def table(images):
    rows = ["| Tag | Python | ansible-core | Upstream support ends | Platforms |", "|---|---|---|---|---|"]
    for i in images:
        rows.append(f"| {tag(i)} | {i['python']} | {core(i)} | {i['eol']} | {', '.join(i['arch'])} |")
    return "\n".join(rows)


def hub_readme(name, d, ns):
    repo = f"{ns}/molecule-systemd-{name}"
    live = [i for i in d["images"] if i["status"] == "supported"]
    old = [i for i in d["images"] if i["status"] != "supported"]
    main = next((i for i in live if i.get("latest")), d["images"][0])
    v = main["version"]
    out = [
        f"# {d['title']} with systemd for Ansible Molecule",
        f"![Docker Pulls](https://img.shields.io/docker/pulls/{repo}?logo=docker&label=pulls)\n"
        f"![Image Size](https://img.shields.io/docker/image-size/{repo}/{v}?logo=docker&label=size)",
        d["intro"],
        "⚠️ **For testing only.** These images run systemd in a privileged container and give the `ansible` "
        "user passwordless sudo. Do not use them in production.",
        f"Source and issues: [{REPO.split('//')[1]}]({REPO})",
        "## Tags",
    ]
    if live:
        out += ["Supported releases, rebuilt and tested every week:", table(live)]
    if any(i["status"] == "frozen" for i in old):
        out += ["### Frozen tags", "These releases are end-of-life. The tags stay available but are "
                "**no longer rebuilt** and get no security fixes.", table(old)]
    elif old:
        out += ["### End-of-life tags", "These releases get no security fixes from the distribution. Use them only "
                "for roles that still have to support them.", table(old)]
    if d["removed"]:
        tags = ", ".join(f"`{t}`" for t in d["removed"])
        out.append(f"Older tags still on Docker Hub ({tags}) are unmaintained and may not work.")
    old_python = any(minor(i) < 9 for i in d["images"])
    new_python = [f"`{i['version']}`" for i in d["images"] if i["python"] == "3.15"]
    if old_python or new_python:
        out.append("## Choosing an ansible-core version")
    if new_python:
        out += [f"{', '.join(new_python)} has Python 3.15, which needs ansible-core 2.22 or newer. That release needs "
                "Python 3.13 or newer on the machine that runs Molecule. On an older Python, `pip` silently "
                "installs an older ansible-core, and every module fails with "
                "`Module result deserialization failed`."]
    if old_python:
        tags = ", ".join(f"`{i['version']}`" for i in d["images"] if minor(i) < 9)
        out += [f"Current ansible-core releases need Python 3.9 or newer on the managed host. For {tags}, install "
                "ansible-core 2.16, which needs Python 3.11 or 3.12 on the machine that runs Molecule:",
                "```bash\npip install molecule 'molecule-plugins[podman]' 'ansible-core==2.16.*'\n```",
                "With a newer release, fact gathering fails with "
                "`Ansible requires Python 3.9 or newer on the target` or a Python syntax error."]
    out += [
        "## Use with Molecule",
        "```bash\npip install molecule 'molecule-plugins[podman]'\n"
        "ansible-galaxy collection install containers.podman community.docker ansible.posix\n```",
        "`molecule/default/molecule.yml`:",
        f"""```yaml
driver:
  name: containers

platforms:
  - name: {name}-{v.replace('.', '-')}
    image: docker.io/{repo}:{v}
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
```""",
        "Set `become: true` in your playbook when a task needs root, then run `molecule test`.",
        "## Run without Molecule",
        f"""```bash
podman run -d --name {name} --privileged docker.io/{repo}:{v}
podman exec {name} systemctl is-system-running
podman exec -it {name} bash
```""",
        "With Docker, also share the host cgroup namespace:",
        f"""```bash
docker run -d --name {name} --privileged --cgroupns=host \\
  -v /sys/fs/cgroup:/sys/fs/cgroup:rw --tmpfs /run --tmpfs /tmp \\
  {repo}:{v}
```""",
        "`degraded` is a normal state here: some kernel mounts cannot start inside a container.",
        "## What is included",
        "- systemd as the default command\n- Python 3 and pip\n- An `ansible` user with passwordless sudo\n"
        "- `bash`, `vim`, `ip`, `ps` and `sysctl`",
    ]
    if d["notes"]:
        out += ["## Notes", "\n".join(f"- {n}" for n in d["notes"])]
    out += ["## License", f"MIT for the build files ([LICENSE]({REPO}/blob/master/LICENSE)). "
            "The packages in the image keep their own licenses."]
    return "\n\n".join(out) + "\n"


def distro_table(data, header, wanted):
    """One row per distribution, with the tags that have the wanted status."""
    ns, rows = data["namespace"], [f"| Distribution | {header} |", "|---|---|"]
    for name, d in data["distros"].items():
        tags = " ".join(tag(i).replace(", ", " ") for i in d["images"] if i["status"] == wanted)
        if tags:
            rows.append(f"| [{d['title']}](https://hub.docker.com/r/{ns}/molecule-systemd-{name}) | {tags} |")
    return "\n".join(rows)


def image_list(data):
    """The image overview between the images markers in README.md."""
    frozen = sum(i["status"] == "frozen" for d in data["distros"].values() for i in d["images"])
    return (distro_table(data, "Tags", "supported")
            + f"\n\n<details>\n<summary><b>{frozen} frozen end-of-life tags</b></summary>\n\n"
            "These stay on Docker Hub, but are no longer rebuilt and get no security fixes.\n\n"
            + distro_table(data, "Frozen tags", "frozen") + "\n\n</details>")


def core_table(data):
    """The images that need a specific ansible-core, between the core markers in README.md."""
    controller = {"2.22 or newer": "3.13 or newer", "2.16 to 2.19": "3.11 or 3.12", "2.16": "3.11 or 3.12"}
    groups = {}
    for name, d in data["distros"].items():
        for i in d["images"]:
            groups.setdefault(core(i), []).append(f"`{name}:{i['version']}`")
    rows = ["| Images | ansible-core | Python on your machine |", "|---|---|---|"]
    rows += [f"| {' '.join(groups[c])} | {c} | {python} |" for c, python in controller.items() if c in groups]
    return "\n".join(rows)


def images(data, distros=(), frozen=False):
    for name, d in data["distros"].items():
        for i in d["images"]:
            if (not distros or name in distros) and (frozen or i["status"] == "supported"):
                yield name, d, i


def matrix(data):
    rows = list(images(data))
    print("build=" + json.dumps([
        {"os": n, "version": i["version"], "arch": a, "runner": RUNNERS[a]} for n, _, i in rows for a in i["arch"]]))
    print("publish=" + json.dumps([
        {"os": n, "version": i["version"], "arches": len(i["arch"]), "latest": i.get("latest", False)}
        for n, _, i in rows]))
    print("distros=" + json.dumps(list(data["distros"])))


def readme(data, check):
    files = {ROOT / f"docs/dockerhub/{n}.md": hub_readme(n, d, data["namespace"]) for n, d in data["distros"].items()}
    main = ROOT / "README.md"
    text = main.read_text()
    for name, block in (("images", image_list(data)), ("core", core_table(data))):
        start, end = f"<!-- {name}:start -->\n", f"\n<!-- {name}:end -->"
        text = text.split(start)[0] + start + block + end + text.split(end)[1]
    files[main] = text
    stale = [p for p, new in files.items() if not p.exists() or p.read_text() != new]
    for path in stale:
        if check:
            print(f"{path.relative_to(ROOT)} is out of date, run: make readme")
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(files[path])
            print(f"updated {path.relative_to(ROOT)}")
    return int(check and bool(stale))


def upstream(data):
    """Report new releases and supported images that reached end-of-life."""
    today, news = datetime.date.today().isoformat(), []
    for name, d in data["distros"].items():
        if name in ("archlinux", "centos"):
            continue
        with urllib.request.urlopen(f"https://endoflife.date/api/{UPSTREAM.get(name, name)}.json", timeout=30) as r:
            cycles = {c["cycle"]: c for c in json.load(r)}
        known = {i["version"] for i in d["images"]}
        newest = max(cycles[v]["releaseDate"] for v in known if v in cycles)
        for v, c in cycles.items():
            if v not in known and newest < c["releaseDate"] <= today and (name != "ubuntu" or c.get("lts")):
                news.append(f"- {d['title']} {v} was released on {c['releaseDate']} and has no image yet")
        for i in d["images"]:
            eol = str(cycles.get(i["version"], {}).get("eol"))
            if i["status"] == "supported" and eol < today:
                news.append(f"- {d['title']} {i['version']} reached end-of-life on {eol} but is still marked supported")
    print("\n".join(news) or "Nothing new.")
    return int(bool(news))


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    s = p.add_subparsers(dest="cmd", required=True)
    a = s.add_parser("list")
    a.add_argument("--all", action="store_true")
    a.add_argument("distros", nargs="*")
    a = s.add_parser("show")
    a.add_argument("os")
    a.add_argument("version")
    s.add_parser("distros")
    s.add_parser("matrix")
    s.add_parser("readme").add_argument("--check", action="store_true")
    s.add_parser("upstream")
    args = p.parse_args()
    data = json.loads((ROOT / "versions.json").read_text())

    if args.cmd == "list":
        unknown = set(args.distros) - set(data["distros"])
        if unknown:
            sys.exit(f"Unknown distribution: {', '.join(sorted(unknown))}")
        for n, _, i in images(data, args.distros, args.all):
            print(n, i["version"])
    elif args.cmd == "show":
        for n, d, i in images(data, [args.os], frozen=True):
            if i["version"] == args.version:
                base = i["base"] if "/" in i["base"] else f"library/{i['base']}"
                print(d["family"], f"docker.io/{base}", str(i.get("latest", False)).lower())
                return 0
        sys.exit(f"{args.os} {args.version} is not in versions.json")
    elif args.cmd == "distros":
        print(*data["distros"])
    elif args.cmd == "matrix":
        matrix(data)
    elif args.cmd == "readme":
        return readme(data, args.check)
    elif args.cmd == "upstream":
        return upstream(data)
    return 0


if __name__ == "__main__":
    sys.exit(main())
